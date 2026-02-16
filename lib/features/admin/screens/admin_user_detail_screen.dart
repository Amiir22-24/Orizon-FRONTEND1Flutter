// lib/features/admin/screens/admin_user_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/providers/activity_provider.dart';
import '../../../core/models/user.dart';
import '../../../core/models/property.dart';
import '../../../core/models/transaction.dart';
import '../../../core/models/conversation.dart';
import '../../chat/screens/chat_detail_screen.dart';
import '../../property_details/screens/property_details_screen.dart';

class AdminUserDetailScreen extends StatefulWidget {
  final User user;
  
  const AdminUserDetailScreen({super.key, required this.user});

  @override
  State<AdminUserDetailScreen> createState() => _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState extends State<AdminUserDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoadingReport = false;
  Map<String, dynamic>? _userDetail;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadUserDetail();
  }

  void _loadUserDetail() {
    final activityProvider = context.read<ActivityProvider>();
    activityProvider.getUserDetail(widget.user.id).then((detail) {
      if (mounted) {
        setState(() => _userDetail = detail);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Utilisateur'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _generateReport,
            tooltip: 'Générer rapport PDF',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUserDetail,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Profil'),
            Tab(text: 'Propriétés'),
            Tab(text: 'Transactions'),
            Tab(text: 'Conversations'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProfileTab(),
          _buildPropertiesTab(),
          _buildTransactionsTab(),
          _buildConversationsTab(),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    final user = widget.user;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: _getUserTypeColor(),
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
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.fullName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildUserTypeBadge(),
                  const SizedBox(height: 16),
                  if (user.matricule != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.amber[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.amber),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.badge, size: 16, color: Colors.amber),
                          const SizedBox(width: 8),
                          Text(
                            'Matricule: ${user.matricule}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // User Info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informations',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoTile(
                    icon: Icons.email,
                    label: 'Email',
                    value: user.email,
                  ),
                  if (user.phone != null)
                    _buildInfoTile(
                      icon: Icons.phone,
                      label: 'Téléphone',
                      value: user.phone!,
                    ),
                  if (user.address != null)
                    _buildInfoTile(
                      icon: Icons.location_on,
                      label: 'Adresse',
                      value: user.address!,
                    ),
                  if (user.city != null)
                    _buildInfoTile(
                      icon: Icons.location_city,
                      label: 'Ville',
                      value: user.city!,
                    ),
                  _buildInfoTile(
                    icon: Icons.calendar_today,
                    label: 'Inscrit le',
                    value: DateFormat('dd/MM/yyyy', 'fr_FR').format(user.createdAt),
                  ),
                  if (user.validatedAt != null)
                    _buildInfoTile(
                      icon: Icons.check_circle,
                      label: 'Validé le',
                      value: DateFormat('dd/MM/yyyy', 'fr_FR').format(user.validatedAt!),
                    ),
                  _buildInfoTile(
                    icon: Icons.info,
                    label: 'Statut',
                    value: _getStatusLabel(user.status),
                  ),
                ],
              ),
            ),
          ),
          
          // Agent/Owner specific info
          if (user.isAgent && user.agentProfile != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Profil Agent',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoTile(
                      icon: Icons.badge,
                      label: 'Numéro d\'enregistrement',
                      value: user.agentProfile!.registrationNumber,
                    ),
                    _buildInfoTile(
                      icon: Icons.location_on,
                      label: 'Zones',
                      value: user.agentProfile!.territories.join(', '),
                    ),
                    _buildInfoTile(
                      icon: Icons.percent,
                      label: 'Taux de commission',
                      value: '${user.agentProfile!.commissionRate}%',
                    ),
                    _buildInfoTile(
                      icon: Icons.approval,
                      label: 'Statut de validation',
                      value: user.agentProfile!.validationStatus == 'validated' 
                          ? 'Validé' 
                          : user.agentProfile!.validationStatus,
                    ),
                  ],
                ),
              ),
            ),
          ],
          
          if (user.isOwner && user.ownerProfile != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Profil Propriétaire',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoTile(
                      icon: Icons.business,
                      label: 'Type',
                      value: user.ownerProfile!.ownerType == 'company' ? 'Entreprise' : 'Particulier',
                    ),
                    _buildInfoTile(
                      icon: Icons.approval,
                      label: 'Statut de validation',
                      value: user.ownerProfile!.validationStatus == 'validated' 
                          ? 'Validé' 
                          : user.ownerProfile!.validationStatus,
                    ),
                  ],
                ),
              ),
            ),
          ],
          
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildPropertiesTab() {
    final properties = _userDetail?['properties'] as List? ?? [];
    
    if (properties.isEmpty) {
      return _buildEmptyTab('Aucune propriété');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: properties.length,
      itemBuilder: (context, index) {
        final property = Property.fromJson(properties[index]);
        return _buildPropertyCard(property);
      },
    );
  }

  Widget _buildTransactionsTab() {
    final transactions = _userDetail?['transactions'] as List? ?? [];
    
    if (transactions.isEmpty) {
      return _buildEmptyTab('Aucune transaction');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final tx = Transaction.fromJson(transactions[index]);
        return _buildTransactionCard(tx);
      },
    );
  }

  Widget _buildConversationsTab() {
    final conversations = _userDetail?['conversations'] as List? ?? [];
    
    if (conversations.isEmpty) {
      return _buildEmptyTab('Aucune conversation');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: conversations.length,
      itemBuilder: (context, index) {
        final conv = Conversation.fromJson(conversations[index]);
        return _buildConversationCard(conv);
      },
    );
  }

  Widget _buildEmptyTab(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
                Text(
                  value,
                  style: const TextStyle(fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserTypeBadge() {
    Color color;
    String label;
    
    if (widget.user.isAdmin) {
      color = Colors.purple;
      label = 'Administrateur';
    } else if (widget.user.isAgent) {
      color = Colors.blue;
      label = 'Agent';
    } else if (widget.user.isOwner) {
      color = Colors.green;
      label = 'Propriétaire';
    } else {
      color = Colors.orange;
      label = 'Client';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getUserTypeColor() {
    if (widget.user.isAdmin) return Colors.purple;
    if (widget.user.isAgent) return Colors.blue;
    if (widget.user.isOwner) return Colors.green;
    return Colors.orange;
  }

  String _getStatusLabel(String? status) {
    switch (status) {
      case 'active':
        return 'Actif';
      case 'pending':
        return 'En attente';
      case 'banned':
        return 'Banni';
      case 'inactive':
        return 'Inactif';
      default:
        return status ?? 'Inconnu';
    }
  }

  Widget _buildPropertyCard(Property property) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PropertyDetailsScreen(property: property),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: property.mainPhotoUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(property.mainPhotoUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                  color: Colors.grey[300],
                ),
                child: property.mainPhotoUrl.isEmpty
                    ? const Icon(Icons.home, color: Colors.grey)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${property.city}, ${property.region}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${property.price.toStringAsFixed(0)} XOF',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                property.isOccupied ? Icons.check_circle : Icons.circle_outlined,
                color: property.isOccupied ? Colors.green : Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(Transaction tx) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: tx.isCompleted ? Colors.green[100] : Colors.orange[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                tx.isCompleted ? Icons.check : Icons.hourglass_empty,
                color: tx.isCompleted ? Colors.green : Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.transactionTypeLabel,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    tx.propertyTitle ?? '',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  Text(
                    tx.formattedDate,
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            Text(
              tx.formattedAmount,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversationCard(Conversation conv) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatDetailScreen(conversation: conv),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue[100],
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.chat, color: Colors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conv.property?.title ?? 'Propriété',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      conv.lastMessage ?? 'Pas de message',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (conv.lastMessageAt != null)
                      Text(
                        DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(conv.lastMessageAt!),
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      ),
                  ],
                ),
              ),
              if (conv.hasUnread)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${conv.unreadCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _generateReport() async {
    setState(() => _isLoadingReport = true);
    
    try {
      final activityProvider = context.read<ActivityProvider>();
      final result = await activityProvider.generateUserReport(widget.user.id);
      
      if (mounted) {
        if (result['success'] == true) {
          final reportUrl = result['report_url'];
          if (reportUrl != null && reportUrl is String && reportUrl.isNotEmpty) {
            // Open PDF URL
            try {
              await launchUrl(Uri.parse(reportUrl));
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Impossible d\'ouvrir le PDF: $e')),
              );
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Rapport généré avec succès!')),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Erreur lors de la génération du rapport'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingReport = false);
      }
    }
  }
}

