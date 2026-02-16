// lib/features/admin/screens/admin_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/admin_provider.dart';
import '../../../core/providers/auth_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchDashboard();
      context.read<AdminProvider>().fetchPendingValidations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(context),
      drawer: isMobile ? _buildDrawer(context) : null,
      body: Consumer<AdminProvider>(
        builder: (context, adminProvider, _) {
          if (adminProvider.errorMessage != null && adminProvider.errorMessage!.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(adminProvider.errorMessage!),
                  backgroundColor: Colors.red,
                  action: SnackBarAction(
                    label: 'Fermer',
                    onPressed: () => adminProvider.clearError(),
                  ),
                ),
              );
            });
          }

          if (adminProvider.isLoading && adminProvider.dashboard.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final dashboard = adminProvider.dashboard;

          return RefreshIndicator(
            onRefresh: () async {
              await adminProvider.fetchDashboard();
              await adminProvider.fetchPendingValidations();
            },
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 16 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header avec métriques principales
                  _buildMainMetricsHeader(context, dashboard, isMobile),

                  const SizedBox(height: 32),

                  // Section Validations et Actions (Agents & Propriétaires auto-validés)
                  _buildValidationsAndActionsSection(adminProvider, isMobile, isTablet),

                  const SizedBox(height: 32),

                  // Section Gestion Rapide
                  _buildQuickManagementSection(isMobile, isTablet),

                  const SizedBox(height: 32),

                  // Section Gestion des Utilisateurs
                  _buildUsersManagementSection(adminProvider, isMobile, isTablet),

                  const SizedBox(height: 32),

                  // Section Création et Outils
                  _buildCreationToolsSection(context, isMobile),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButton(context),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2 * 255),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.admin_panel_settings,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Administration',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
      backgroundColor: const Color(0xFF1E88E5),
      foregroundColor: Colors.white,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () => Navigator.pushNamed(context, '/notifications'),
          tooltip: 'Notifications',
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => _showSettingsDialog(context),
          tooltip: 'Paramètres',
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            switch (value) {
              case 'profile':
                // Navigate to profile
                break;
              case 'logout':
                context.read<AuthProvider>().logout();
                Navigator.pushReplacementNamed(context, '/login');
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'profile',
              child: Row(
                children: [
                  Icon(Icons.person_outline, size: 18),
                  SizedBox(width: 8),
                  Text('Profil'),
                ],
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, size: 18),
                  SizedBox(width: 8),
                  Text('Déconnexion'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFF1E88E5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.admin_panel_settings,
                      color: Color(0xFF1E88E5),
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Administrateur',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Plateforme Orizon Immo',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8 * 255),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerItem(
                    icon: Icons.dashboard,
                    title: 'Tableau de Bord',
                    isSelected: true,
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildDrawerItem(
                    icon: Icons.people,
                    title: 'Utilisateurs',
                    onTap: () => Navigator.pushNamed(context, '/admin/users'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.business,
                    title: 'Agents',
                    onTap: () => Navigator.pushNamed(context, '/admin/agents'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.account_balance,
                    title: 'Propriétaires',
                    onTap: () => Navigator.pushNamed(context, '/admin/owners'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.home_work,
                    title: 'Propriétés',
                    onTap: () => Navigator.pushNamed(context, '/admin/all-properties'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.chat,
                    title: 'Conversations',
                    onTap: () => Navigator.pushNamed(context, '/chat/list'),
                  ),
                  const Divider(),
                  _buildDrawerItem(
                    icon: Icons.analytics,
                    title: 'Rapports',
                    onTap: () => Navigator.pushNamed(context, '/admin/reports'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.swap_horiz,
                    title: 'Transactions',
                    onTap: () => Navigator.pushNamed(context, '/admin/transactions'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? const Color(0xFF1E88E5) : Colors.grey[600],
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? const Color(0xFF1E88E5) : Colors.grey[800],
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: const Color(0xFF1E88E5).withValues(alpha: 0.1 * 255),
      onTap: onTap,
    );
  }

  Widget _buildMainMetricsHeader(BuildContext context, Map<String, dynamic> dashboard, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E88E5), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E88E5).withValues(alpha: 0.3 * 255),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2 * 255),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.admin_panel_settings,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bienvenue, Administrateur',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Gérez efficacement votre plateforme immobilière',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9 * 255),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Métriques principales
          Row(
            children: [
              _buildMainMetric(
                icon: Icons.people,
                value: dashboard['total_users']?.toString() ?? '0',
                label: 'Utilisateurs',
                color: Colors.white,
              ),
              const SizedBox(width: 24),
              _buildMainMetric(
                icon: Icons.home_work,
                value: dashboard['total_properties']?.toString() ?? '0',
                label: 'Propriétés',
                color: Colors.white,
              ),
              if (!isMobile) ...[
                const SizedBox(width: 24),
                _buildMainMetric(
                  icon: Icons.business,
                  value: dashboard['total_agents']?.toString() ?? '0',
                  label: 'Agents',
                  color: Colors.white,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainMetric({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2 * 255),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: color.withValues(alpha: 0.8 * 255),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidationsAndActionsSection(AdminProvider adminProvider, bool isMobile, bool isTablet) {
    // APRÈS: Validation automatique des propriétés
    // Les propriétés n'ont plus besoin de validation Admin - elles sont auto-approuvées
    // On garde uniquement les validations pour Agents et Propriétaires

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'Validations & Actions',
          icon: Icons.pending_actions,
          subtitle: 'Gérez les demandes en attente (Agents & Propriétaires)',
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: isMobile ? 1 : 2,  // Changed from 3 to 2
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: isMobile ? 1.8 : 1.4,
          children: [
            _buildValidationActionCard(
              title: 'Agents en Attente',
              count: adminProvider.pendingAgents.length,
              icon: Icons.business,
              color: const Color(0xFFFF9800),
              route: '/admin/agents',
              description: 'Valider les nouveaux agents',
            ),
            _buildValidationActionCard(
              title: 'Propriétaires en Attente',
              count: adminProvider.pendingOwners.length,
              icon: Icons.account_balance,
              color: const Color(0xFF9C27B0),
              route: '/admin/owners',
              description: 'Approuver les propriétaires',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildValidationActionCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required String route,
    required String description,
  }) {
    final hasPending = count > 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05 * 255),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: hasPending ? color.withValues(alpha: 0.3 * 255) : Colors.grey.shade200,
          width: hasPending ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const Spacer(),
              if (hasPending)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, route),
              style: ElevatedButton.styleFrom(
                backgroundColor: hasPending ? color : Colors.grey[300],
                foregroundColor: hasPending ? Colors.white : Colors.grey[600],
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(hasPending ? 'Voir ($count)' : 'Aucun en attente'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickManagementSection(bool isMobile, bool isTablet) {
    final crossAxisCount = isMobile ? 2 : (isTablet ? 3 : 4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'Gestion Rapide',
          icon: Icons.settings_suggest,
          subtitle: 'Accès rapide aux fonctionnalités principales',
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
          children: [
            _buildManagementCard(
              title: 'Utilisateurs',
              subtitle: 'Gérer tous les comptes',
              icon: Icons.people,
              color: const Color(0xFF2196F3),
              route: '/admin/users',
            ),
            _buildManagementCard(
              title: 'Propriétés',
              subtitle: 'Voir toutes les propriétés',
              icon: Icons.home_work,
              color: const Color(0xFF4CAF50),
              route: '/admin/all-properties',
            ),
            _buildManagementCard(
              title: 'Contrats',
              subtitle: 'Gérer les contrats d\'occupation',
              icon: Icons.description,
              color: const Color(0xFF795548),
              route: '/admin/contracts',
            ),
            _buildManagementCard(
              title: 'Conversations',
              subtitle: 'Surveiller les discussions',
              icon: Icons.chat,
              color: const Color(0xFF9C27B0),
              route: '/chat/list',
            ),
            _buildManagementCard(
              title: 'Transactions',
              subtitle: 'Suivre toutes les transactions',
              icon: Icons.swap_horiz,
              color: const Color(0xFFFF9800),
              route: '/admin/transactions',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildManagementCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05 * 255),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1 * 255),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A202C),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersManagementSection(AdminProvider adminProvider, bool isMobile, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'Gestion des Utilisateurs',
          icon: Icons.people,
          subtitle: 'Gérer tous les utilisateurs de la plateforme',
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: isMobile ? 1 : (isTablet ? 2 : 3),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: isMobile ? 2.5 : 2.2,
          children: [
            _buildUserManagementCard(
              title: 'Tous les Utilisateurs',
              subtitle: 'Voir et gérer tous les comptes',
              icon: Icons.group,
              color: const Color(0xFF2196F3),
              route: '/admin/users',
              count: adminProvider.allUsers.length + adminProvider.allSimpleUsers.length,
            ),
            _buildUserManagementCard(
              title: 'Agents',
              subtitle: 'Gérer les agents validés',
              icon: Icons.business,
              color: const Color(0xFFFF9800),
              route: '/admin/agents',
              count: adminProvider.allAgents.length,
            ),
            _buildUserManagementCard(
              title: 'Propriétaires',
              subtitle: 'Administrer les propriétaires',
              icon: Icons.account_balance,
              color: const Color(0xFF9C27B0),
              route: '/admin/owners',
              count: adminProvider.allOwners.length,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUserManagementCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String route,
    required int count,
  }) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05 * 255),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1 * 255),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1 * 255),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Voir détails',
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward,
                  color: color,
                  size: 14,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreationToolsSection(BuildContext context, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'Outils de Création',
          icon: Icons.build,
          subtitle: 'Créer et gérer le contenu de la plateforme',
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4CAF50).withValues(alpha: 0.3 * 255),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25 * 255),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.add_home_work,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Créer une Nouvelle Propriété',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ajoutez une propriété à votre plateforme. Les étoiles seront automatiquement calculées.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9 * 255),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, '/property/create'),
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text('Créer une Propriété'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF4CAF50),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2 * 255),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF1E88E5).withValues(alpha: 0.1 * 255),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF1E88E5), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingActionButton(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => Navigator.pushNamed(context, '/property/create'),
      backgroundColor: const Color(0xFF4CAF50),
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text('Nouvelle Propriété'),
      elevation: 6,
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Paramètres'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notifications'),
              onTap: () {
                Navigator.pop(context);
                // Navigate to notifications settings
              },
            ),
            ListTile(
              leading: const Icon(Icons.security),
              title: const Text('Sécurité'),
              onTap: () {
                Navigator.pop(context);
                // Navigate to security settings
              },
            ),
            ListTile(
              leading: const Icon(Icons.palette),
              title: const Text('Thème'),
              onTap: () {
                Navigator.pop(context);
                // Navigate to theme settings
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}

