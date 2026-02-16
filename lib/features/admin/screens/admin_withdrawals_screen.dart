import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../core/services/admin_service.dart';

class AdminWithdrawalsScreen extends StatefulWidget {
  const AdminWithdrawalsScreen({super.key});

  @override
  State<AdminWithdrawalsScreen> createState() => _AdminWithdrawalsScreenState();
}

class _AdminWithdrawalsScreenState extends State<AdminWithdrawalsScreen> {
  final AdminService _adminService = AdminService();
  
  List<Map<String, dynamic>> _withdrawals = [];
  List<Map<String, dynamic>> _filteredWithdrawals = [];
  bool _isLoading = true;
  String _filterStatus = 'all';
  String _searchQuery = '';
  String? _errorMessage;
  
  final List<String> _statusOptions = ['all', 'pending', 'approved', 'rejected'];
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _rejectReasonController = TextEditingController();

  void _clearError() {
    setState(() => _errorMessage = null);
  }

  @override
  void initState() {
    super.initState();
    _loadWithdrawals();
  }

  Future<void> _loadWithdrawals() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final withdrawals = await _adminService.getWithdrawals();
      setState(() {
        _withdrawals = withdrawals;
        _filteredWithdrawals = withdrawals;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = _extractErrorMessage(e);
      });
    }
  }

  String _extractErrorMessage(dynamic error) {
    String message = 'Une erreur est survenue';
    if (error is String) {
      message = error;
    } else if (error is Exception) {
      message = error.toString().replaceFirst('Exception: ', '');
    }
    if (message.contains('401') || message.contains('non autorisé')) {
      message = 'Session expirée. Veuillez vous reconnecter.';
    } else if (message.contains('404') || message.contains('introuvable')) {
      message = 'Service indisponible. Réessayez plus tard.';
    } else if (message.contains('500') || message.contains('erreur serveur')) {
      message = 'Erreur serveur. Veuillez réessayer plus tard.';
    }
    return message;
  }

  void _filterWithdrawals() {
    setState(() {
      _filteredWithdrawals = _withdrawals.where((withdrawal) {
        final matchesStatus = _filterStatus == 'all' || 
            withdrawal['status'] == _filterStatus;
        final matchesSearch = _searchQuery.isEmpty || 
            withdrawal['user_name']?.toLowerCase().contains(_searchQuery.toLowerCase()) == true ||
            withdrawal['id'].toString().contains(_searchQuery);
        return matchesStatus && matchesSearch;
      }).toList();
    });
  }

  Future<void> _approveWithdrawal(Map<String, dynamic> withdrawal) async {
    try {
      final result = await _adminService.approveWithdrawal(withdrawal['id']);
      if (result['success'] == true) {
        _showSnackBar('Retrait approuvé avec succès');
        _loadWithdrawals();
      } else {
        _showSnackBar(result['message'] ?? 'Erreur lors de l\'approbation', isError: true);
      }
    } catch (e) {
      _showSnackBar('Erreur: ${e.toString()}', isError: true);
    }
  }

  void _showRejectDialog(Map<String, dynamic> withdrawal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rejeter le retrait'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Êtes-vous sûr de vouloir rejeter le retrait de ${_formatCurrency(withdrawal['amount'])}?'),
            const SizedBox(height: 16),
            TextField(
              controller: _rejectReasonController,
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
            onPressed: () async {
              Navigator.pop(context);
              await _rejectWithdrawal(withdrawal);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Rejeter'),
          ),
        ],
      ),
    );
  }

  Future<void> _rejectWithdrawal(Map<String, dynamic> withdrawal) async {
    try {
      final result = await _adminService.rejectWithdrawal(
        withdrawal['id'],
        reason: _rejectReasonController.text.isEmpty ? null : _rejectReasonController.text,
      );
      if (result['success'] == true) {
        _showSnackBar('Retrait rejeté');
        _rejectReasonController.clear();
        _loadWithdrawals();
      } else {
        _showSnackBar(result['message'] ?? 'Erreur lors du rejet', isError: true);
      }
    } catch (e) {
      _showSnackBar('Erreur: ${e.toString()}', isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  String _formatCurrency(double? amount) {
    if (amount == null) return '0 XOF';
    final formatter = NumberFormat.currency(locale: 'fr_FR', symbol: 'XOF');
    return formatter.format(amount);
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Retraits'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadWithdrawals,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: Column(
        children: [
          // Error Banner
          if (_errorMessage != null) _buildErrorBanner(),
          
          // Stats Cards
          _buildStatsCards(),
          
          // Filters
          _buildFilters(),
          
          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredWithdrawals.isEmpty
                    ? _buildEmptyState()
                    : _buildWithdrawalsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.red[50],
        border: Border.all(color: Colors.red[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage ?? 'Une erreur est survenue',
              style: TextStyle(color: Colors.red[700], fontSize: 14),
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, color: Colors.red[700], size: 20),
            onPressed: _clearError,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    final pendingCount = _withdrawals.where((w) => w['status'] == 'pending').length;
    final approvedCount = _withdrawals.where((w) => w['status'] == 'approved').length;
    final rejectedCount = _withdrawals.where((w) => w['status'] == 'rejected').length;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'En attente',
              pendingCount.toString(),
              Icons.hourglass_empty,
              Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Approuvés',
              approvedCount.toString(),
              Icons.check_circle,
              Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Rejetés',
              rejectedCount.toString(),
              Icons.cancel,
              Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Rechercher par utilisateur ou ID',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _filterWithdrawals();
                });
              },
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _statusOptions.map((status) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        status == 'all' ? 'Tous' : status.characters.first.toUpperCase() + status.substring(1),
                      ),
                      selected: _filterStatus == status,
                      onSelected: (selected) {
                        setState(() {
                          _filterStatus = status;
                          _filterWithdrawals();
                        });
                      },
                      selectedColor: Colors.blue[100],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_balance_wallet,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun retrait',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            _filterStatus == 'all' 
                ? 'Aucun retrait disponible pour le moment'
                : 'Aucun retrait avec le statut "${_statusOptions.firstWhere((s) => s == _filterStatus)}"',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawalsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredWithdrawals.length,
      itemBuilder: (context, index) {
        final withdrawal = _filteredWithdrawals[index];
        return _buildWithdrawalCard(withdrawal);
      },
    );
  }

  Widget _buildWithdrawalCard(Map<String, dynamic> withdrawal) {
    final DateTime? createdAt = withdrawal['created_at'] != null
        ? DateTime.tryParse(withdrawal['created_at'])
        : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '#${withdrawal['id']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        withdrawal['user_name'] ?? 'Utilisateur inconnu',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(
                    withdrawal['status']?.toUpperCase() ?? 'INCONNU',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: _getStatusColor(withdrawal['status'] ?? '').withValues(alpha: 0.2 * 255),
                  labelStyle: TextStyle(
                    color: _getStatusColor(withdrawal['status'] ?? ''),
                  ),
                ),
              ],
            ),
            const Divider(),
            Row(
              children: [
                const Icon(Icons.attach_money, size: 20, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  _formatCurrency(withdrawal['amount']),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.credit_card, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  withdrawal['payment_method'] ?? 'Méthode non spécifiée',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.account_balance, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    withdrawal['bank_account'] ?? 'Compte non spécifié',
                    style: TextStyle(color: Colors.grey[600]),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (createdAt != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('dd/MM/yyyy à HH:mm').format(createdAt),
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
            if (withdrawal['status'] == 'pending') ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showRejectDialog(withdrawal),
                      icon: const Icon(Icons.close, color: Colors.red),
                      label: const Text('Rejeter', style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _approveWithdrawal(withdrawal),
                      icon: const Icon(Icons.check),
                      label: const Text('Approuver'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (withdrawal['status'] == 'rejected' && withdrawal['reject_reason'] != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info, color: Colors.red, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Motif: ${withdrawal['reject_reason']}',
                        style: TextStyle(color: Colors.red[700], fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _rejectReasonController.dispose();
    super.dispose();
  }
}



