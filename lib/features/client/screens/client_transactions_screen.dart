// lib/features/client/screens/client_transactions_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/payment_provider.dart';
import '../../../core/models/transaction.dart';
import '../../../core/models/receipt.dart';
import '../../property_details/screens/property_details_screen.dart';

class ClientTransactionsScreen extends StatefulWidget {
  const ClientTransactionsScreen({super.key});

  @override
  State<ClientTransactionsScreen> createState() => _ClientTransactionsScreenState();
}

class _ClientTransactionsScreenState extends State<ClientTransactionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
    super.dispose();
  }

  Future<void> _loadTransactions() async {
    final authProvider = context.read<AuthProvider>();
    final paymentProvider = context.read<PaymentProvider>();
    
    if (authProvider.user?.id != null) {
      await paymentProvider.fetchUserTransactions(authProvider.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = context.watch<PaymentProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Transactions'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTransactions,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight + 50),
          child: Column(
            children: [
              // Stats Row
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatChip(
                      icon: Icons.receipt_long,
                      label: 'Total',
                      value: paymentProvider.userTransactions.length.toString(),
                      color: Colors.white.withValues(alpha: 0.2 * 255),
                    ),
                    _buildStatChip(
                      icon: Icons.check_circle,
                      label: 'Payé',
                      value: paymentProvider.userTransactions
                          .where((t) => t.isCompleted)
                          .length
                          .toString(),
                      color: Colors.green[100]!,
                      textColor: Colors.green[800]!,
                    ),
                    _buildStatChip(
                      icon: Icons.pending,
                      label: 'En attente',
                      value: paymentProvider.userTransactions
                          .where((t) => t.isPending)
                          .length
                          .toString(),
                      color: Colors.orange[100]!,
                      textColor: Colors.orange[800]!,
                    ),
                  ],
                ),
              ),
              // Tabs
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: const [
                  Tab(text: 'Historique', icon: Icon(Icons.history)),
                  Tab(text: 'Nouveau Paiement', icon: Icon(Icons.payment)),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Historique des transactions
          _buildTransactionHistory(paymentProvider),
          // Nouveau paiement
          _buildNewPayment(authProvider),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    Color? textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor ?? Colors.white),
          const SizedBox(width: 4),
          Text(
            '$value ',
            style: TextStyle(
              color: textColor ?? Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: textColor ?? Colors.white,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionHistory(PaymentProvider paymentProvider) {
    if (paymentProvider.isLoading && paymentProvider.userTransactions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (paymentProvider.userTransactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.receipt_long, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Aucune transaction',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () {
                _tabController.animateTo(1);
              },
              icon: const Icon(Icons.add),
              label: const Text('Faire un paiement'),
            ),
          ],
        ),
      );
    }

    // Grouper par date
    final groupedTransactions = <String, List<Transaction>>{};
    for (final transaction in paymentProvider.userTransactions) {
      final dateKey = transaction.createdAt != null
          ? DateFormat('yyyy-MM-dd').format(transaction.createdAt!)
          : 'N/A';
      if (!groupedTransactions.containsKey(dateKey)) {
        groupedTransactions[dateKey] = [];
      }
      groupedTransactions[dateKey]!.add(transaction);
    }

    return RefreshIndicator(
      onRefresh: _loadTransactions,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: groupedTransactions.length,
        itemBuilder: (context, index) {
          final date = groupedTransactions.keys.elementAt(index);
          final transactions = groupedTransactions[date]!;
          
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Header
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _formatDate(date),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ),
              // Transactions for this date
              ...transactions.map((transaction) => TransactionTile(
                transaction: transaction,
                onTap: () => _viewTransactionDetails(transaction),
                onReceipt: () => _generateReceipt(transaction),
              )),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNewPayment(AuthProvider authProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info Card
          Card(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.1 * 255),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 8),
                      const Text(
                        'Effectuer un paiement',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sélectionnez une propriété occupée pour effectuer votre paiement de loyer.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Propriétés occupées (à implémenter avec le provider approprié)
          const Text(
            'Propriétés occupées',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          _buildOccupiedPropertyCard(
            title: 'Appartement T3 Cocody',
            address: 'Cocody, Abidjan',
            rentAmount: 250000,
            dueDate: '25/01/2025',
          ),
          const SizedBox(height: 12),
          _buildOccupiedPropertyCard(
            title: 'Studio Plateau',
            address: 'Plateau, Abidjan',
            rentAmount: 150000,
            dueDate: '01/02/2025',
          ),
          
          const SizedBox(height: 24),
          
          // Methods de paiement
          const Text(
            'Méthode de paiement',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildPaymentMethodCard(
            icon: '📱',
            name: 'T-Money',
            description: 'Paiement mobile via T-Money',
            onTap: () => _initiatePayment('tmoney'),
          ),
          const SizedBox(height: 12),
          _buildPaymentMethodCard(
            icon: '📲',
            name: 'Flooz',
            description: 'Paiement mobile via Flooz',
            onTap: () => _initiatePayment('flooz'),
          ),
        ],
      ),
    );
  }

  Widget _buildOccupiedPropertyCard({
    required String title,
    required String address,
    required double rentAmount,
    required String dueDate,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.home, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(address, style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Loyer mensuel',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        '${rentAmount.toStringAsFixed(0)} XOF',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Échéance',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        dueDate,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.payment),
                label: const Text('Payer maintenant'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodCard({
    required String icon,
    required String name,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(icon, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      description,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  void _viewTransactionDetails(Transaction transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Détails de la transaction'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Type:', transaction.transactionTypeLabel),
            _buildDetailRow('Montant:', transaction.formattedAmount),
            _buildDetailRow('Méthode:', transaction.paymentMethodLabel),
            _buildDetailRow('Statut:', transaction.statusLabel),
            _buildDetailRow('Date:', transaction.formattedDate),
            if (transaction.propertyTitle != null)
              _buildDetailRow('Propriété:', transaction.propertyTitle!),
            if (transaction.transactionId != null)
              _buildDetailRow('ID Transaction:', transaction.transactionId!),
          ],
        ),
        actions: [
          if (transaction.isCompleted)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _generateReceipt(transaction);
              },
              icon: const Icon(Icons.receipt),
              label: const Text('Reçu PDF'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _generateReceipt(Transaction transaction) {
    final authProvider = context.read<AuthProvider>();
    
    final receipt = Receipt.fromTransaction(
      transaction,
      clientId: authProvider.user?.id ?? 0,
      clientName: authProvider.user?.firstName != null 
          ? '${authProvider.user!.firstName} ${authProvider.user!.lastName}'.trim()
          : 'Client',
      clientPhone: authProvider.user?.phone ?? 'N/A',
      ownerId: transaction.receiverId,
      ownerName: transaction.receiverName ?? 'Propriétaire',
      ownerPhone: transaction.receiverPhone ?? 'N/A',
    );

    // Show receipt preview
    showDialog(
      context: context,
      builder: (context) => ReceiptPreviewDialog(receipt: receipt),
    );
  }

  void _initiatePayment(String method) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Redirection vers $method...'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('EEEE d MMMM yyyy', 'fr').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}

class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback onTap;
  final VoidCallback onReceipt;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.onTap,
    required this.onReceipt,
  });

  @override
  Widget build(BuildContext context) {
    final color = transaction.isCompleted
        ? Colors.green
        : transaction.isFailed
            ? Colors.red
            : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1 * 255),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      transaction.isCompleted ? Icons.check_circle : Icons.pending,
                      color: color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.transactionTypeLabel,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (transaction.propertyTitle != null)
                          Text(
                            transaction.propertyTitle!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        transaction.formattedAmount,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        transaction.paymentMethodLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1 * 255),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      transaction.statusLabel,
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (transaction.isCompleted)
                    TextButton.icon(
                      onPressed: onReceipt,
                      icon: const Icon(Icons.receipt, size: 16),
                      label: const Text('Reçu'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReceiptPreviewDialog extends StatelessWidget {
  final Receipt receipt;

  const ReceiptPreviewDialog({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 400,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.receipt, color: Colors.white),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Reçu de paiement',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Receipt Number
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'N° ${receipt.receiptNumber}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSection('INFORMATIONS CLIENT'),
                    _buildInfoRow('Nom:', receipt.clientName),
                    _buildInfoRow('Téléphone:', receipt.clientPhone),
                    const SizedBox(height: 16),
                    _buildSection('PROPRIÉTÉ'),
                    _buildInfoRow('Titre:', receipt.propertyTitle),
                    _buildInfoRow('Adresse:', receipt.propertyAddress),
                    const SizedBox(height: 16),
                    _buildSection('DÉTAILS DU PAIEMENT'),
                    _buildInfoRow('Type:', receipt.transactionType),
                    _buildInfoRow('Méthode:', '${receipt.paymentMethodIcon} ${receipt.paymentMethod}'),
                    _buildInfoRow('Montant:', receipt.formattedAmount),
                    _buildInfoRow('Date:', receipt.formattedPaymentDate),
                    const SizedBox(height: 16),
                    _buildSection('PROPRIÉTAIRE'),
                    _buildInfoRow('Nom:', receipt.ownerName),
                    _buildInfoRow('Téléphone:', receipt.ownerPhone),
                    const SizedBox(height: 24),
                    // Footer
                    Center(
                      child: Text(
                        'Reçu généré le ${receipt.formattedGeneratedAt}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        'ORIZON IMMOBILIER',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Actions
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Partager le reçu
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Fonctionnalité de partage à implémenter')),
                        );
                      },
                      icon: const Icon(Icons.share),
                      label: const Text('Partager'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Télécharger PDF
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Téléchargement du PDF...')),
                        );
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.download),
                      label: const Text('PDF'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

