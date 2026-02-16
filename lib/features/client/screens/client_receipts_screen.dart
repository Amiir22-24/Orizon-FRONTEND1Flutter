import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/payment_provider.dart';
import '../../../core/models/receipt.dart';
import '../../../core/models/transaction.dart';

class ClientReceiptsScreen extends StatefulWidget {
  const ClientReceiptsScreen({super.key});

  @override
  State<ClientReceiptsScreen> createState() => _ClientReceiptsScreenState();
}

class _ClientReceiptsScreenState extends State<ClientReceiptsScreen> {
  List<Receipt> _receipts = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReceipts();
    });
  }

  Future<void> _loadReceipts() async {
    setState(() => _isLoading = true);
    
    try {
      final paymentProvider = context.read<PaymentProvider>();
      await paymentProvider.fetchReceipts();
      setState(() => _receipts = paymentProvider.receipts);
    } catch (e) {
      // Handle error
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = context.watch<PaymentProvider>();
    final totalAmount = _receipts.fold<double>(
      0, 
      (sum, r) => sum + r.amount
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Reçus'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReceipts,
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E88E5), Color(0xFF42A5F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1E88E5).withValues(alpha: 0.3 * 255),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2 * 255),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.receipt_long,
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
                        'Total des paiements',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${totalAmount.toStringAsFixed(0)} XOF',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_receipts.length} reçu(s)',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8 * 255),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Filter chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Tous', 0, Colors.blue),
                  const SizedBox(width: 8),
                  _buildFilterChip('Ce mois', 1, Colors.green),
                  const SizedBox(width: 8),
                  _buildFilterChip('Ce trimestre', 2, Colors.orange),
                ],
              ),
            ),
          ),

          // Receipts list
          Expanded(
            child: _buildReceiptsList(paymentProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int filterId, Color color) {
    return FilterChip(
      label: Text(label),
      selected: false,
      onSelected: (selected) {
        // Apply filter
      },
      selectedColor: color,
      checkmarkColor: Colors.white,
    );
  }

  Widget _buildReceiptsList(PaymentProvider paymentProvider) {
    if (_isLoading && _receipts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_receipts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucun reçu',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Vos reçus apparaîtront ici après chaque transaction',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Sort by date (newest first)
    final sortedReceipts = [..._receipts]
      ..sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

    // Group by date
    final groupedReceipts = <String, List<Receipt>>{};
    for (final receipt in sortedReceipts) {
      final dateKey = DateFormat('yyyy-MM-dd').format(receipt.paymentDate);
      if (!groupedReceipts.containsKey(dateKey)) {
        groupedReceipts[dateKey] = [];
      }
      groupedReceipts[dateKey]!.add(receipt);
    }

    return RefreshIndicator(
      onRefresh: _loadReceipts,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: groupedReceipts.length,
        itemBuilder: (context, index) {
          final date = groupedReceipts.keys.elementAt(index);
          final receipts = groupedReceipts[date]!;
          
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              ...receipts.map((receipt) => ReceiptCard(
                receipt: receipt,
                onDownload: () => _downloadReceipt(receipt),
                onShare: () => _shareReceipt(receipt),
                onView: () => _viewReceiptDetails(receipt),
              )),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      
      if (DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(now)) {
        return 'Aujourd\'hui';
      }
      
      final yesterday = now.subtract(const Duration(days: 1));
      if (DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(yesterday)) {
        return 'Hier';
      }
      
      return DateFormat('EEEE d MMMM yyyy', 'fr').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  void _downloadReceipt(Receipt receipt) async {
    if (receipt.pdfUrl != null && receipt.pdfUrl!.isNotEmpty) {
      try {
        await launchUrl(Uri.parse(receipt.pdfUrl!));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du téléchargement: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reçu non disponible pour le téléchargement')),
      );
    }
  }

  void _shareReceipt(Receipt receipt) {
    // Share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Partage du reçu ${receipt.receiptNumber}...')),
    );
  }

  void _viewReceiptDetails(Receipt receipt) {
    showDialog(
      context: context,
      builder: (context) => ReceiptDetailsDialog(receipt: receipt),
    );
  }
}

class ReceiptCard extends StatelessWidget {
  final Receipt receipt;
  final VoidCallback onDownload;
  final VoidCallback onShare;
  final VoidCallback onView;

  const ReceiptCard({
    super.key,
    required this.receipt,
    required this.onDownload,
    required this.onShare,
    required this.onView,
  });

  Color _getPaymentMethodColor() {
    switch (receipt.paymentMethod.toLowerCase()) {
      case 'tmoney': return Colors.purple;
      case 'flooz': return Colors.red;
      case 'card': return Colors.blue;
      default: return Colors.grey;
    }
  }

  String _getPaymentMethodLabel() {
    switch (receipt.paymentMethod.toLowerCase()) {
      case 'tmoney': return 'TMoney';
      case 'flooz': return 'Flooz';
      case 'card': return 'Carte Bancaire';
      default: return receipt.paymentMethod;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getPaymentMethodColor();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onView,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1 * 255),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.withValues(alpha: 0.3 * 255)),
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                receipt.receiptNumber,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.1 * 255),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _getPaymentMethodLabel(),
                                style: TextStyle(
                                  color: color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          receipt.propertyTitle ?? 'Propriété',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.05 * 255),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Montant payé',
                          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                        ),
                        Text(
                          '${receipt.amount.toStringAsFixed(0)} XOF',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Date',
                          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                        ),
                        Text(
                          DateFormat('dd/MM/yyyy', 'fr').format(receipt.paymentDate),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onDownload,
                      icon: const Icon(Icons.download, size: 18),
                      label: const Text('PDF'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue,
                        side: const BorderSide(color: Colors.blue),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onShare,
                      icon: const Icon(Icons.share, size: 18),
                      label: const Text('Partager'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.purple,
                        side: const BorderSide(color: Colors.purple),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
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

class ReceiptDetailsDialog extends StatelessWidget {
  final Receipt receipt;

  const ReceiptDetailsDialog({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.receipt_long, color: Colors.green),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Reçu ${receipt.receiptNumber}',
              style: const TextStyle(fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailSection('INFORMATIONS DU REÇU', [
                _buildDetailRow('Numéro de reçu:', receipt.receiptNumber),
                _buildDetailRow('Date:', DateFormat('dd/MM/yyyy HH:mm', 'fr').format(receipt.paymentDate)),
                _buildDetailRow('Statut:', receipt.status == 'completed' ? 'Validé' : receipt.status),
              ]),
              const SizedBox(height: 16),
              _buildDetailSection('TRANSACTION', [
                _buildDetailRow('Montant:', '${receipt.amount.toStringAsFixed(0)} XOF'),
                _buildDetailRow('Méthode:', receipt.paymentMethod),
                _buildDetailRow('Référence:', receipt.transactionId.toString()),
              ]),
              const SizedBox(height: 16),
              _buildDetailSection('PROPRIÉTÉ', [
                _buildDetailRow('Titre:', receipt.propertyTitle ?? 'N/A'),
                _buildDetailRow('Localisation:', receipt.propertyLocation ?? 'N/A'),
              ]),
              const SizedBox(height: 16),
              _buildDetailSection('PROPRIÉTAIRE', [
                _buildDetailRow('Nom:', receipt.ownerName ?? 'N/A'),
                _buildDetailRow('Téléphone:', receipt.ownerPhone ?? 'N/A'),
              ]),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
            if (receipt.pdfUrl != null) {
              launchUrl(Uri.parse(receipt.pdfUrl!));
            }
          },
          icon: const Icon(Icons.download),
          label: const Text('Télécharger PDF'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.05 * 255),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

