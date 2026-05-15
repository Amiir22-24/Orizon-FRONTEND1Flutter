// lib/features/profile/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/subscription_provider.dart';
import '../../../core/providers/owner_provider.dart';
import '../../../core/providers/agent_provider.dart';
import '../../../core/providers/admin_provider.dart';
import '../../auth/screens/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final subscriptionProvider = context.watch<SubscriptionProvider>();

    // Fetch subscriptions when user is logged in
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (user != null && subscriptionProvider.subscriptions.isEmpty && !subscriptionProvider.isLoading) {
        subscriptionProvider.fetchSubscriptions();
      }
      // Fetch owner properties if user is owner
      final ownerProvider = context.read<OwnerProvider>();
      if (user != null && user.role == 'owner' && ownerProvider.ownerProperties.isEmpty && !ownerProvider.isLoading) {
        ownerProvider.fetchOwnerProperties();
      }
      // Fetch agent properties if user is agent
      final agentProvider = context.read<AgentProvider>();
      if (user != null && user.role == 'agent' && agentProvider.agentProperties.isEmpty && !agentProvider.isLoading) {
        agentProvider.fetchAgentProperties();
      }
      // Fetch admin data if user is admin
      final adminProvider = context.read<AdminProvider>();
      if (user != null && user.role == 'admin' && adminProvider.pendingValidations.isEmpty && !adminProvider.isLoading) {
        adminProvider.fetchPendingValidations();
      }
    });

    if (user == null) {
      // Not logged in
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Connectez-vous',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Accédez à votre compte pour plus de fonctionnalités',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(),
                  ),
                );
              },
              child: const Text('Se connecter'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              // TODO: Navigate to settings
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),
            
            // Profile header
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.blue,
                    child: Text(
                      user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        fontSize: 32,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.fullName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Matricule display for owners and agents
                  if (user.matricule != null && user.matricule!.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1 * 255),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.withValues(alpha: 0.3 * 255)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.badge, size: 20, color: Colors.orange),
                          const SizedBox(width: 8),
                          Text(
                            'Matricule: ${user.matricule}',
                            style: const TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  if (user.phone != null && user.phone!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.phone, size: 16, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                            user.phone!,
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1 * 255),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      user.role?.toUpperCase() ?? 'CLIENT',
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Subscriptions section (Hidden for agents)
            if (user.role != 'agent') Consumer<SubscriptionProvider>(
              builder: (context, subscriptionProvider, _) {
                if (subscriptionProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (subscriptionProvider.subscriptions.isEmpty) {
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Icon(Icons.subscriptions_outlined, size: 48, color: Colors.grey),
                          const SizedBox(height: 8),
                          const Text('Aucun abonnement actif'),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () {
                              // TODO: Navigate to subscription plans
                            },
                            child: const Text('Voir les plans'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Mes abonnements',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...subscriptionProvider.subscriptions.map((subscription) => Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        title: Text(subscription.name),
                        subtitle: Text('${subscription.price}€ - ${subscription.status}'),
                        trailing: Text(subscription.duration),
                      ),
                    )),
                  ],
                );
              },
            ),
            
            const SizedBox(height: 16),
            
            // Owner properties section
            if (user.role == 'owner') Consumer<OwnerProvider>(
              builder: (context, ownerProvider, _) {
                if (ownerProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (ownerProvider.ownerProperties.isEmpty) {
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Icon(Icons.home_work_outlined, size: 48, color: Colors.grey),
                          const SizedBox(height: 8),
                          const Text('Aucun bien enregistré'),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/property/create');
                            },
                            child: const Text('Ajouter un bien'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Mes biens',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...ownerProvider.ownerProperties.take(3).map((property) => Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: const Icon(Icons.home),
                        title: Text(property.title),
                        subtitle: Text('${property.formattedPrice} - ${property.status}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          // TODO: Navigate to property details
                        },
                      ),
                    )),
if (ownerProvider.ownerProperties.length > 3)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/owner/properties');
                          },
                          child: const Text('Voir tous mes biens'),
                        ),
                      ),
                  ],
                );
              },
            ),
            
            const SizedBox(height: 16),
            
            // Agent properties section (Hidden for simplified view)
            if (user.role == 'agent' && false) Consumer<AgentProvider>(
              builder: (context, agentProvider, _) {
                if (agentProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (agentProvider.agentProperties.isEmpty) {
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Icon(Icons.business_center_outlined, size: 48, color: Colors.grey),
                          const SizedBox(height: 8),
                          const Text('Aucun bien géré'),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/property/create');
                            },
                            child: const Text('Ajouter un bien'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Biens gérés',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...agentProvider.agentProperties.take(3).map((property) => Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: const Icon(Icons.business_center),
                        title: Text(property.title),
                        subtitle: Text('${property.formattedPrice} - ${property.status}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          // TODO: Navigate to property details
                        },
                      ),
                    )),
if (agentProvider.agentProperties.length > 3)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/agent/properties');
                          },
                          child: const Text('Voir tous les biens gérés'),
                        ),
                      ),
                  ],
                );
              },
            ),
            
            const SizedBox(height: 16),
            
            // Admin validations section
            if (user.role == 'admin') Consumer<AdminProvider>(
              builder: (context, adminProvider, _) {
                if (adminProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                final totalPending = adminProvider.pendingAgents.length;
                
                if (totalPending == 0) {
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Icon(Icons.admin_panel_settings_outlined, size: 48, color: Colors.grey),
                          const SizedBox(height: 8),
                          const Text('Aucune validation en attente'),
                        ],
                      ),
                    ),
                  );
                }
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Validations en attente',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.person_add),
                                const SizedBox(width: 8),
                                Text('${adminProvider.pendingAgents.length} agents en attente'),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                // TODO: Navigate to admin panel
                              },
                              child: const Text('Voir le panneau admin'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),            
            const SizedBox(height: 16),
            
            // Quick actions for all users
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Actions rapides',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (user.role == 'agent' || user.role == 'owner')
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.add_home_work),
                        title: const Text('Ajouter un bien'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(context, '/property/create'),
                      ),
                    ),
                  if (user.role == 'admin')
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.admin_panel_settings),
                        title: const Text('Panneau d\'administration'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(context, '/admin/dashboard'),
                      ),
                    ),
                ],
              ),
            ),            
            const SizedBox(height: 16),
            
            // Menu items
            _buildMenuItem(
              icon: Icons.favorite_outline,
              title: 'Mes favoris',
              onTap: () {
                final user = context.read<AuthProvider>().user;
                if (user != null) {
                  // For clients, we can go to client favorites or general favorites.
                  // Since client/favorites uses ClientFavoritesScreen, we can navigate there.
                  Navigator.pushNamed(context, '/client/favorites');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Veuillez vous connecter')),
                  );
                }
              },
            ),
_buildMenuItem(
              icon: Icons.home_work_outlined,
              title: 'Mes biens',
              onTap: () {
                final user = context.read<AuthProvider>().user;
                if (user != null) {
                  if (user.role == 'owner') {
                    Navigator.pushNamed(context, '/owner/properties');
                  } else if (user.role == 'agent') {
                    Navigator.pushNamed(context, '/agent/properties');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Fonctionnalité non disponible pour votre rôle')),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Veuillez vous connecter')),
                  );
                }
              },
            ),
            _buildMenuItem(
              icon: Icons.history,
              title: 'Historique',
              onTap: () {
                // Navigate to history
              },
            ),
            const Divider(),
            _buildMenuItem(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              onTap: () {
                // Navigate to notifications
              },
            ),
            _buildMenuItem(
              icon: Icons.help_outline,
              title: 'Aide et support',
              onTap: () {
                // Navigate to help
              },
            ),
            _buildMenuItem(
              icon: Icons.info_outline,
              title: 'À propos',
              onTap: () {
                // Navigate to about
              },
            ),
            const Divider(),
            _buildMenuItem(
              icon: Icons.logout,
              title: 'Déconnexion',
              onTap: () async {
                await authProvider.logout();
                if (context.mounted) {
                  // Navigate to login
                }
              },
              isDestructive: true,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : null,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : null,
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}



