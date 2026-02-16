// lib/features/admin/screens/admin_transactions_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/admin_provider.dart';
import '../../../core/models/transaction.dart';
import 'admin_transaction_detail_screen.dart';

class AdminTransactionsScreen extends StatefulWidget {
  const AdminTransactionsScreen({super.key});

  @override
  State<AdminTransactionsScreen> createState() => _AdminTransactionsScreenState();
}

class _AdminTransactionsScreenState extends State<AdminTransactionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTransactions();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadTransactions() {
    final adminProvider = context.read<AdminProvider>();
    adminProvider.fetchAllTransactions();
    adminProvider.fetchPendingTransactions();
    adminProvider.fetchTransactionStats();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTransactions,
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
                    hintText: 'Rechercher une transaction...',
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
                  Tab(text: 'Toutes'),
                  Tab(text: 'En attente'),
                  Tab(text: 'Terminées'),
                  Tab(text: 'Utilisateur→Proprio'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Consumer<AdminProvider>(
        builder: (context, adminProvider, _) {
          // Error banner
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

          if (adminProvider.isLoading && adminProvider.allTransactions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildTransactionList(adminProvider, filterType: 'all'),
              _buildTransactionList(adminProvider, filterType: 'pending'),
              _buildTransactionList(adminProvider, filterType: 'completed'),
              _buildUserToOwnerList(adminProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTransactionList(AdminProvider adminProvider, {required String filterType}) {
    List<Transaction> transactions;

    switch (filterType) {
      case 'pending':
        transactions = adminProvider.pendingTransactions;
        break;
      case 'completed':
        transactions = adminProvider.allTransactions.where((tx) => tx.isCompleted).toList();
        break;
      case 'all':
      default:
        transactions = adminProvider.allTransactions;
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      transactions = transactions.where((tx) {
        return tx.id.toString().contains(_searchQuery) ||
            tx.senderName?.toLowerCase().contains(_searchQuery) == true ||
            tx.receiverName?.toLowerCase().contains(_searchQuery) == true ||
            tx.propertyTitle?.toLowerCase().contains(_searchQuery) == true ||
            tx.transactionId?.toLowerCase().contains(_searchQuery) == true;
      }).toList();
    }

    if (transactions.isEmpty) {
      return _buildEmptyState(filterType);
    }

    return RefreshIndicator(
      onRefresh: () async => _loadTransactions(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final transaction = transactions[index];
          return _TransactionCard(
            transaction: transaction,
            onTap: () => _navigateToDetail(transaction),
            onVerify: transaction.isPending ? () => _verifyTransaction(transaction) : null,
            onReject: transaction.isPending ? () => _rejectTransaction(transaction) : null,
          );
        },
      ),
    );
  }

  Widget _buildUserToOwnerList(AdminProvider adminProvider) {
    return FutureBuilder<List<Transaction>>(
      future: Future.value(adminProvider.pendingTransactions.where((tx) => tx.isUserToOwner).toList()),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final transactions = snapshot.data ?? [];

        if (transactions.isEmpty) {
          return _buildEmptyState('user_to_owner');
        }

        return RefreshIndicator(
          onRefresh: () async => _loadTransactions(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              return _TransactionCard(
                transaction: transaction,
                onTap: () => _navigateToDetail(transaction),
                onVerify: transaction.isPending ? () => _verifyTransaction(transaction) : null,
                onReject: transaction.isPending ? () => _rejectTransaction(transaction) : null,
                isUrgent: true,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String filterType) {
    String message;
    IconData icon;

    switch (filterType) {
      case 'pending':
        message = 'Aucune transaction en attente';
        icon = Icons.hourglass_empty;
        break;
      case 'completed':
        message = 'Aucune transaction terminée';
        icon = Icons.check_circle_outline;
        break;
      case 'user_to_owner':
        message = 'Aucune transaction utilisateur → propriétaire';
        icon = Icons.account_balance;
        break;
      default:
        message = 'Aucune transaction trouvée';
        icon = Icons.receipt_long;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _navigateToDetail(Transaction transaction) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminTransactionDetailScreen(transaction: transaction),
      ),
    );
  }

  void _verifyTransaction(Transaction transaction) async {
    final adminProvider = context.read<AdminProvider>();
    final success = await adminProvider.verifyTransaction(transaction.id);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success
              ? 'Transaction #${transaction.id} vérifiée avec succès'
              : 'Erreur lors de la vérification'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  void _rejectTransaction(Transaction transaction) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rejeter la transaction'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Êtes-vous sûr de vouloir rejeter cette transaction?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Motif du rejet',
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
              if (reasonController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Veuillez fournir un motif de rejet')),
                );
                return;
              }
              _confirmReject(transaction.id, reasonController.text);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  void _confirmReject(int transactionId, String reason) async {
    final adminProvider = context.read<AdminProvider>();
    final success = await adminProvider.rejectTransaction(transactionId, reason: reason);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success
              ? 'Transaction rejetée avec succès'
              : 'Erreur lors du rejet'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}

class _TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback onTap;
  final VoidCallback? onVerify;
  final VoidCallback? onReject;
  final bool isUrgent;

  const _TransactionCard({
    required this.transaction,
    required this.onTap,
    this.onVerify,
    this.onReject,
    this.isUrgent = false,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(transaction.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isUrgent ? 4 : 2,
      borderOnForeground: isUrgent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isUrgent
            ? BorderSide(color: Colors.orange.shade300, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.1 * 255),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: statusColor),
                        ),
                        child: Text(
                          transaction.statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (isUrgent)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.1 * 255),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.orange),
                          ),
                          child: const Text(
                            'Vérification requise',
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    '#${transaction.id}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Amount and type
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.formattedAmount,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A202C),
                        ),
                      ),
                      Text(
                        transaction.transactionTypeLabel,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E88E5).withValues(alpha: 0.1 * 255),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getTransactionIcon(transaction.transactionType),
                      color: const Color(0xFF1E88E5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // User info
              _buildUserInfoRow(
                icon: Icons.arrow_upward,
                label: 'De',
                name: transaction.senderName ?? 'N/A',
                subtitle: transaction.senderType?.toUpperCase() ?? '',
                color: Colors.red,
              ),
              const SizedBox(height: 8),
              _buildUserInfoRow(
                icon: Icons.arrow_downward,
                label: 'À',
                name: transaction.receiverName ?? 'N/A',
                subtitle: transaction.receiverType?.toUpperCase() ?? '',
                color: Colors.green,
              ),
              if (transaction.propertyTitle != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.home, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        transaction.propertyTitle!,
                        style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              // Date and payment method
              Row(
                children: [
                  Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    transaction.formattedDate,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.payment, size: 14, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    transaction.paymentMethodLabel,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
              // Action buttons for pending transactions
              if (transaction.isPending && (onVerify != null || onReject != null)) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onVerify,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Vérifier'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onReject,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          foregroundColor: Colors.red,
                        ),
                        child: const Text('Rejeter'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfoRow({
    required IconData icon,
    required String label,
    required String name,
    required String subtitle,
    required Color color,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ),
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  IconData _getTransactionIcon(String type) {
    switch (type) {
      case 'rent':
        return Icons.home;
      case 'deposit':
        return Icons.savings;
      case 'commission':
        return Icons.attach_money;
      case 'refund':
        return Icons.money_off;
      case 'subscription':
        return Icons.card_membership;
      default:
        return Icons.receipt;
    }
  }
}



