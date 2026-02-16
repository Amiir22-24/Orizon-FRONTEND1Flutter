// lib/features/admin/screens/admin_reports_screen.dart
import 'package:flutter/material.dart';
import 'admin_user_report_screen.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapports de Sécurité'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {},
            tooltip: 'Actualiser',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight + 60),
          child: Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Rechercher un utilisateur...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                ),
              ),
              // Tabs
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                isScrollable: isMobile,
                tabs: const [
                  Tab(text: 'Utilisateurs'),
                  Tab(text: 'Agents'),
                  Tab(text: 'Propriétaires'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: _isGenerating
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Génération du rapport en cours...',
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                ],
              ),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _buildUserReports(context),
                _buildAgentReports(context),
                _buildOwnerReports(context),
              ],
            ),
    );
  }

  Widget _buildUserReports(BuildContext context) {
    // Mock users list
    final users = [
      {'id': 101, 'name': 'Jean Dupont', 'email': 'jean@example.com', 'phone': '+228 90 00 00 00'},
      {'id': 102, 'name': 'Marie Kouma', 'email': 'marie@example.com', 'phone': '+228 91 11 11 11'},
      {'id': 103, 'name': 'Pierre Agoro', 'email': 'pierre@example.com', 'phone': '+228 92 22 22 22'},
      {'id': 104, 'name': 'Aminata Sam', 'email': 'aminata@example.com', 'phone': '+228 93 33 33 33'},
      {'id': 105, 'name': 'Kodjo Agbéti', 'email': 'kodjo@example.com', 'phone': '+228 94 44 44 44'},
    ];

    // Filter by search
    final filteredUsers = users.where((user) {
      final name = user['name'].toString().toLowerCase();
      final email = user['email'].toString().toLowerCase();
      return name.contains(_searchQuery) || email.contains(_searchQuery);
    }).toList();

    return _buildReportList(
      users: filteredUsers,
      type: 'user',
      onGenerate: (id) => _generateReport(context, 'user', id),
    );
  }

  Widget _buildAgentReports(BuildContext context) {
    // Mock agents list
    final agents = [
      {'id': 201, 'name': 'Agent Marie', 'email': 'agent.marie@orizon.com', 'territory': 'Lomé'},
      {'id': 202, 'name': 'Agent Jean', 'email': 'agent.jean@orizon.com', 'territory': 'Kara'},
      {'id': 203, 'name': 'Agent Pierre', 'email': 'agent.pierre@orizon.com', 'territory': 'Sokodé'},
    ];

    // Filter by search
    final filteredAgents = agents.where((agent) {
      final name = agent['name'].toString().toLowerCase();
      final email = agent['email'].toString().toLowerCase();
      return name.contains(_searchQuery) || email.contains(_searchQuery);
    }).toList();

    return _buildReportList(
      users: filteredAgents,
      type: 'agent',
      onGenerate: (id) => _generateReport(context, 'agent', id),
    );
  }

  Widget _buildOwnerReports(BuildContext context) {
    // Mock owners list
    final owners = [
      {'id': 301, 'name': 'Proprio Kouma', 'email': 'kouma@owner.com', 'properties': 5},
      {'id': 302, 'name': 'Proprio Mensah', 'email': 'mensah@owner.com', 'properties': 3},
      {'id': 303, 'name': 'Proprio Diallo', 'email': 'diallo@owner.com', 'properties': 8},
    ];

    // Filter by search
    final filteredOwners = owners.where((owner) {
      final name = owner['name'].toString().toLowerCase();
      final email = owner['email'].toString().toLowerCase();
      return name.contains(_searchQuery) || email.contains(_searchQuery);
    }).toList();

    return _buildReportList(
      users: filteredOwners,
      type: 'owner',
      onGenerate: (id) => _generateReport(context, 'owner', id),
    );
  }

  Widget _buildReportList({
    required List<Map<String, dynamic>> users,
    required String type,
    required Function(int id) onGenerate,
  }) {
    if (users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun ${_getTypeLabel(type)} trouvé',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return _ReportItemCard(
          user: user,
          type: type,
          onTap: () => _viewReport(context, user, type),
          onGenerate: () => onGenerate(user['id']),
        );
      },
    );
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'user':
        return 'utilisateur';
      case 'agent':
        return 'agent';
      case 'owner':
        return 'propriétaire';
      default:
        return type;
    }
  }

  String _getTypeTitle(String type) {
    switch (type) {
      case 'user':
        return 'Utilisateur';
      case 'agent':
        return 'Agent';
      case 'owner':
        return 'Propriétaire';
      default:
        return type;
    }
  }

  Future<void> _generateReport(BuildContext context, String type, int id) async {
    setState(() => _isGenerating = true);

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Rapport ${_getTypeTitle(type)} généré avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la génération: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  void _viewReport(BuildContext context, Map<String, dynamic> user, String type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminUserReportScreen(
          userId: user['id'],
          userName: user['name'],
          userType: type,
        ),
      ),
    );
  }
}

class _ReportItemCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final String type;
  final VoidCallback onTap;
  final VoidCallback onGenerate;

  const _ReportItemCard({
    required this.user,
    required this.type,
    required this.onTap,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    final typeColor = _getTypeColor(type);
    final typeIcon = _getTypeIcon(type);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.1 * 255),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(typeIcon, color: typeColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name'] ?? 'N/A',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user['email'] ?? '',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                      if (user['phone'] != null)
                        Text(
                          user['phone'],
                          style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                        ),
                      if (user['territory'] != null)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.purple.withValues(alpha: 0.1 * 255),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            user['territory'],
                            style: const TextStyle(
                              color: Colors.purple,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      if (user['properties'] != null)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1 * 255),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${user['properties']} propriétés',
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.visibility, size: 18),
                    label: const Text('Voir rapport'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: typeColor,
                      side: BorderSide(color: typeColor),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onGenerate,
                    icon: const Icon(Icons.picture_as_pdf, size: 18),
                    label: const Text('Générer PDF'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: typeColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'user':
        return Colors.blue;
      case 'agent':
        return Colors.purple;
      case 'owner':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'user':
        return Icons.person;
      case 'agent':
        return Icons.business_center;
      case 'owner':
        return Icons.account_balance;
      default:
        return Icons.person;
    }
  }
}



