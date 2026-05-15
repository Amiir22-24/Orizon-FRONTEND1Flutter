import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/admin_provider.dart';
import '../../../core/models/user.dart';
import 'admin_user_detail_screen.dart';
import 'admin_create_user_screen.dart';

class AdminUsersScreen extends StatefulWidget {
  final int initialIndex;
  
  const AdminUsersScreen({super.key, this.initialIndex = 0});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: widget.initialIndex);
    _tabController.addListener(() {
      setState(() {
        // Update state on tab change
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUsers();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadUsers() {
    final adminProvider = context.read<AdminProvider>();
    adminProvider.fetchAllUsers();
  }

  @override
  Widget build(BuildContext context) {
return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Gestion des Utilisateurs'),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AdminCreateUserScreen(userType: 'agent'))),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Créer Agent'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),

        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Tous'),
            Tab(text: 'Utilisateurs'),
            Tab(text: 'Agents'),
            Tab(text: 'Propriétaires'),
          ],
        ),
      ),

      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Rechercher par nom, email ou téléphone...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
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
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildUserList(context, filterType: 'all'),
                _buildUserList(context, filterType: 'simple'),
                _buildUserList(context, filterType: 'agent'),
                _buildUserList(context, filterType: 'owner'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserList(BuildContext context, {required String filterType}) {
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, _) {
        if (adminProvider.isUsersLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (adminProvider.errorMessage != null && adminProvider.errorMessage!.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 60),
                const SizedBox(height: 16),
                Text(
                  'Erreur : ${adminProvider.errorMessage}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => adminProvider.fetchAllUsers(),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }

        final users = _getFilteredUsers(adminProvider, filterType);

        if (users.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  _getEmptyMessage(filterType),
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _loadUsers(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return _UserCard(
                user: user,
                onAction: (action) => _handleUserAction(user, action),
                onTap: () => _navigateToUserDetail(user),
              );
            },
          ),
        );
      },
    );
  }

  List<User> _getFilteredUsers(AdminProvider provider, String filterType) {
    var users = <User>[];
    
    switch (filterType) {
      case 'agent':
        users = provider.allAgents;
        break;
      case 'owner':
        users = provider.allOwners;
        break;
      case 'simple':
        // Filtrer pour ne garder que les clients simples
        users = provider.allUsers.where((u) => !u.isAgent && !u.isOwner && !u.isAdmin).toList();
        break;
      case 'all':
      default:
        // Combiner tous les utilisateurs validés
        users = [...provider.allUsers, ...provider.allAgents, ...provider.allOwners];
        break;
    }
    
    // Appliquer la recherche si une requête est active
    if (_searchQuery.isNotEmpty) {
      users = users.where((user) {
        final matchesName = user.fullName.toLowerCase().contains(_searchQuery);
        final matchesEmail = user.email.toLowerCase().contains(_searchQuery);
        final matchesPhone = (user.phone ?? '').toLowerCase().contains(_searchQuery);
        return matchesName || matchesEmail || matchesPhone;
      }).toList();
    }
    
    return users;
  }

  String _getEmptyMessage(String filterType) {
    switch (filterType) {
      case 'agent':
        return 'Aucun agent trouvé';
      case 'owner':
        return 'Aucun propriétaire trouvé';
      case 'simple':
        return 'Aucun utilisateur simple trouvé';
      default:
        return 'Aucun utilisateur trouvé';
    }
  }

  void _handleUserAction(User user, String action) {
    final adminProvider = context.read<AdminProvider>();

    switch (action) {
      case 'validate':
        if (user.isAgent) {
          adminProvider.validateAgent(user.id);
        } else if (user.isOwner) {
          adminProvider.validateOwner(user.id);
        }
        break;
      case 'reject':
        _showRejectDialog(user);
        break;
      case 'ban':
        adminProvider.updateUserStatus(user.id, 'banned');
        break;
      case 'activate':
        adminProvider.updateUserStatus(user.id, 'active');
        break;
    }
  }

  void _showRejectDialog(User user) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Rejeter ${user.isAgent ? "l'agent" : user.isOwner ? "le propriétaire" : "l\'utilisateur"}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Êtes-vous sûr de vouloir rejeter ${user.fullName} ?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Motif du rejet (optionnel)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final adminProvider = context.read<AdminProvider>();
              if (user.isAgent) {
                adminProvider.rejectAgent(user.id, notes: reasonController.text);
              } else if (user.isOwner) {
                adminProvider.rejectOwner(user.id, notes: reasonController.text);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Rejeter'),
          ),
        ],
      ),
    );
  }

  void _navigateToUserDetail(User user) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminUserDetailScreen(user: user),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final User user;
  final void Function(String action) onAction;
  final VoidCallback? onTap;

  const _UserCard({required this.user, required this.onAction, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Theme.of(context).primaryColor,
                  backgroundImage: user.avatar != null
                      ? NetworkImage(user.avatar!)
                      : null,
                  child: user.avatar == null
                      ? Text(
                          user.fullName.isNotEmpty
                              ? user.fullName[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      if (user.phone != null)
                        Text(
                          user.phone!,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatusBadge(status: user.status),
                const Spacer(),
                if (user.isAdmin)
                  const Chip(
                    label: Text('Admin'),
                    backgroundColor: Colors.purple,
                    labelStyle: TextStyle(color: Colors.white),
                  ),
                if (user.isAgent)
                  const Chip(
                    label: Text('Agent'),
                    backgroundColor: Colors.blue,
                    labelStyle: TextStyle(color: Colors.white),
                  ),
                if (user.isOwner)
                  const Chip(
                    label: Text('Propriétaire'),
                    backgroundColor: Colors.green,
                    labelStyle: TextStyle(color: Colors.white),
                  ),
                if (!user.isAdmin && !user.isAgent && !user.isOwner)
                  const Chip(
                    label: Text('Utilisateur'),
                    backgroundColor: Colors.orange,
                    labelStyle: TextStyle(color: Colors.white),
                  ),
              ],
            ),
            if (user.validatedAt != null) ...[
              const SizedBox(height: 8),
              Text(
                'Validé le: ${_formatDate(user.validatedAt!)}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
            if (user.validationNotes != null && user.validationNotes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Notes: ${user.validationNotes}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
            const SizedBox(height: 12),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    // Les utilisateurs simples n'ont pas de validation, seulement actif/inactif
    if (!user.isAgent && !user.isOwner) {
      if (user.isBanned || user.status == 'inactive') {
        return ElevatedButton(
          onPressed: () => onAction('activate'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
          child: const Text('Réactiver'),
        );
      }
      return Row(
        children: [
          TextButton(
            onPressed: () => onAction('ban'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Bannir'),
          ),
        ],
      );
    }

    if (user.isPending) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () => onAction('validate'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Valider'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              onPressed: () => onAction('reject'),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                foregroundColor: Colors.red,
              ),
              child: const Text('Rejeter'),
            ),
          ),
        ],
      );
    }

    if (user.isBanned) {
      return ElevatedButton(
        onPressed: () => onAction('activate'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        child: const Text('Réactiver'),
      );
    }

    return Row(
      children: [
        TextButton(
          onPressed: () => onAction('ban'),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Bannir'),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _StatusBadge extends StatelessWidget {
  final String? status;

  const _StatusBadge({this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;

    switch (status) {
      case 'active':
        color = Colors.green;
        text = 'Actif';
        break;
      case 'pending':
        color = Colors.orange;
        text = 'En attente';
        break;
      case 'banned':
        color = Colors.red;
        text = 'Banni';
        break;
      case 'inactive':
        color = Colors.grey;
        text = 'Inactif';
        break;
      default:
        color = Colors.grey;
        text = status ?? 'Inconnu';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1 * 255),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}



