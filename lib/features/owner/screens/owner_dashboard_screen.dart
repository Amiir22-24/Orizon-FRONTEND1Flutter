// lib/features/owner/screens/owner_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';

import '../../../core/providers/owner_provider.dart';
import '../../chat/screens/chat_list_screen.dart';
import 'owner_properties_screen.dart';
import 'owner_transactions_screen.dart';
import 'owner_agents_screen.dart';
import 'owner_occupants_screen.dart';
import 'owner_notifications_screen.dart';
import 'owner_chat_list_screen.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  int _selectedIndex = 0;

  final List<String> _titles = [
    'Tableau de Bord',
    'Mes Propriétés',
    'Transactions',
    'Mes Agents',
    'Occupants',
    'Discussions',
    'Notifications',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllData();
    });
  }

  Future<void> _loadAllData() async {
    try {
      final ownerProvider = context.read<OwnerProvider>();
      await Future.wait([
        ownerProvider.fetchDashboard(),
        ownerProvider.fetchOwnerProperties(),
        ownerProvider.fetchOwnerContracts(),
      ]);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur chargement: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ownerProvider = context.watch<OwnerProvider>();
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAllData,
            tooltip: 'Actualiser',
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ChatListScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: _selectedIndex == 0 
          ? _buildDashboardContent(ownerProvider, user)
          : _buildNavContent(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.home_work),
            label: 'Propriétés',
          ),
          NavigationDestination(
            icon: Icon(Icons.payment),
            label: 'Transactions',
          ),
          NavigationDestination(
            icon: Icon(Icons.group),
            label: 'Agents',
          ),
          NavigationDestination(
            icon: Icon(Icons.people),
            label: 'Occupants',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat),
            label: 'Discussions',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
        ],
      ),
    );
  }

  Widget _buildNavContent() {
    switch (_selectedIndex) {
      case 1:
        return const OwnerPropertiesScreen();
      case 2:
        return const OwnerTransactionsScreen();
      case 3:
        return const OwnerAgentsScreen();
      case 4:
        return const OwnerOccupantsScreen();
      case 5:
        return const OwnerChatListScreen();
      case 6:
        return const OwnerNotificationsScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildDashboardContent(
    OwnerProvider ownerProvider,
    dynamic user,
  ) {
    final isLoading = ownerProvider.isLoading;
    if (ownerProvider.errorMessage != null && !isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: \${ownerProvider.errorMessage}'),
            backgroundColor: Colors.orange,
            action: SnackBarAction(
              label: 'Réessayer',
              onPressed: () => ownerProvider.clearError(),
            ),
          ),
        );
      });
    }
    final totalProperties = ownerProvider.myProperties ?? 0;
    final activeContractsCount = ownerProvider.ownerContracts.length;
    final totalRevenueAmount = ownerProvider.totalRevenue ?? 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Card(
            color: const Color(0xFF1E88E5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, color: Colors.white, size: 40),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bienvenue,',
                            style: TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          Text(
                            user != null ? '${user.firstName} ${user.lastName}' : 'Propriétaire',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        icon: Icons.home_work,
                        value: isLoading ? '...' : totalProperties.toString(),
                        label: 'Propriétés',
                      ),
                      _buildStatItem(
                        icon: Icons.people,
                        value: isLoading ? '...' : activeContractsCount.toString(),
                        label: 'Contrats Actifs',
                      ),
                      _buildStatItem(
                        icon: Icons.attach_money,
                        value: isLoading ? '...' : '${NumberFormat('#,##0', 'fr_FR').format(totalRevenueAmount)} XOF',
                        label: 'Revenus Totaux',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Matricule Card (visible only if user has a matricule)
          if (user?.matricule != null && user.matricule!.isNotEmpty)
            Card(
              color: Colors.orange[50],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.orange.withValues(alpha: 0.3 * 255)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.badge,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Votre Matricule',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange[800],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.matricule!,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                          Text(
                            'Conservez ce numéro pour la création de vos biens',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.content_copy, color: Colors.orange),
                      onPressed: () {
                        // Copy to clipboard
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Matricule copié dans le presse-papiers'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      },
                      tooltip: 'Copier',
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Quick Actions
          const Text(
            'Actions Rapides',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  icon: Icons.add_home_work,
                  label: 'Ajouter Propriété',
                  color: Colors.green,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionCard(
                  icon: Icons.receipt_long,
                  label: 'Voir Transactions',
                  color: Colors.blue,
                  onTap: () {
                    setState(() => _selectedIndex = 2);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Transactions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Transactions Récentes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => setState(() => _selectedIndex = 2),
                child: const Text('Voir tout'),
              ),
            ],
          ),
          const SizedBox(height: 12),
  _buildRecentTransactions(ownerProvider),
          const SizedBox(height: 24),

          // Recent Occupants
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Occupants Récents',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => setState(() => _selectedIndex = 4),
                child: const Text('Voir tout'),
              ),
            ],
          ),
          const SizedBox(height: 12),
  _buildRecentOccupants(ownerProvider),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentTransactions(OwnerProvider ownerProvider) {
    final contracts = ownerProvider.ownerContracts
        .where((c) => c.status == 'active')
        .take(3)
        .toList();

    if (contracts.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.receipt_long, size: 40, color: Colors.grey[400]),
                const SizedBox(height: 8),
                Text(
                  'Aucune transaction',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: contracts.map((contract) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green[100],
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.payment, color: Colors.green[700]),
            ),
            title: Text('Paiement - ${contract.contractNumber}'),
            subtitle: Text(
              DateFormat('dd/MM/yyyy').format(contract.startDate),
            ),
            trailing: Text(
              '${contract.amount} XOF',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRecentOccupants(OwnerProvider ownerProvider) {
    final contracts = ownerProvider.ownerContracts
        .where((c) => c.status == 'active')
        .take(3)
        .toList();

    if (contracts.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.people, size: 40, color: Colors.grey[400]),
                const SizedBox(height: 8),
                Text(
                  'Aucun occupant',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: contracts.map((contract) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue[100],
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.person, color: Colors.blue[700]),
            ),
            title: const Text('Occupant'),
            subtitle: Text('Contrat: ${contract.contractNumber}'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Actif',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[800],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
