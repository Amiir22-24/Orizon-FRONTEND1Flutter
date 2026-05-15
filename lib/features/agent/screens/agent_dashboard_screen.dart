import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/agent_provider.dart';
import '../../../core/providers/auth_provider.dart';
import 'agent_properties_screen.dart';
import '../../property/screens/create_property_screen.dart';
import '../../property/screens/create_property_with_owner_screen.dart';
import 'agent_discussions_screen.dart';
import 'agent_profile_screen.dart';
import 'agent_occupancy_requests_screen.dart';

class AgentDashboardScreen extends StatefulWidget {
  const AgentDashboardScreen({super.key});

  @override
  State<AgentDashboardScreen> createState() => _AgentDashboardScreenState();
}

class _AgentDashboardScreenState extends State<AgentDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllData();
    });
  }

  Future<void> _loadAllData() async {
    final agentProvider = context.read<AgentProvider>();
    await agentProvider.fetchDashboard();
    await agentProvider.fetchAgentProperties();
  }

  @override
  Widget build(BuildContext context) {
    final agentProvider = context.watch<AgentProvider>();
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de Bord Agent'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAllData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreatePropertyWithOwnerScreen(),
            ),
          ).then((_) {
            context.read<AgentProvider>().fetchAgentProperties();
          });
        },
        icon: const Icon(Icons.add),
        label: const Text('Ajouter Propriete'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: agentProvider.isLoading && agentProvider.dashboard.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAllData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.waving_hand, color: Colors.amber),
                                const SizedBox(width: 8),
                                Text(
                                  'Bonjour, ${user?.firstName ?? user?.email ?? "Agent"}',
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text('Voici un apercu de votre activite', style: TextStyle(color: Colors.grey)),
                            if (user?.agentProfile?.registrationNumber != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.blue, width: 1),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.badge, color: Colors.blue, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text('Votre Matricule Agent:', style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    user!.agentProfile?.registrationNumber ?? 'Non défini',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blue,
                                    ),
                                  ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.copy, color: Colors.blue),
                                      onPressed: () {
                                        // Copy to clipboard
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildStatCard(icon: Icons.home_work, title: 'Total', value: agentProvider.totalProperties.toString(), color: Colors.blue)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildStatCard(icon: Icons.check_circle, title: 'Disponibles', value: agentProvider.availableProperties.toString(), color: Colors.green)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildStatCard(icon: Icons.home, title: 'Occupees', value: agentProvider.occupiedProperties.toString(), color: Colors.orange)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildStatCard(icon: Icons.pending_actions, title: 'En Attente', value: agentProvider.rejectedProperties.toString(), color: Colors.purple)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('Actions Rapides', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.list, color: Colors.blue),
                            title: const Text('Mes Proprietes'),
                            subtitle: const Text('Gerer mes proprietes'),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AgentPropertiesScreen())),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.add_circle, color: Colors.green),
                            title: const Text('Ajouter une Propriete'),
                            subtitle: const Text('Creer une nouvelle annonce'),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreatePropertyWithOwnerScreen())),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.approval, color: Colors.orange),
                            title: const Text('Validations Occupation'),
                            subtitle: const Text('Valider les demandes occupation'),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AgentOccupancyRequestsScreen())),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.chat, color: Color(0xFF075E54)),
                            title: const Text('Messages'),
                            subtitle: const Text('Conversations avec clients'),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AgentDiscussionsScreen())),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.person, color: Colors.indigo),
                            title: const Text('Mon Profil'),
                            subtitle: const Text('Gérer commission et infos'),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AgentProfileScreen())),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard({required IconData icon, required String title, required String value, required Color color}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
