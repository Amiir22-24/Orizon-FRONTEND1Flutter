// lib/features/admin/screens/admin_user_report_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AdminUserReportScreen extends StatefulWidget {
  final int? userId;
  final String userName;
  final String userType; // 'user', 'agent', 'owner'

  const AdminUserReportScreen({
    super.key,
    this.userId,
    required this.userName,
    required this.userType,
  });

  @override
  State<AdminUserReportScreen> createState() => _AdminUserReportScreenState();
}

class _AdminUserReportScreenState extends State<AdminUserReportScreen> {
  bool _isLoading = false;
  bool _isExporting = false;

  // Mock data for demonstration
  final Map<String, dynamic> _userData = {
    'id': 101,
    'name': 'Jean Dupont',
    'email': 'jean.dupont@email.com',
    'phone': '+228 90 00 00 00',
    'createdAt': '2024-01-15',
    'status': 'active',
    'lastLogin': '2024-11-28',
    'verifiedAt': '2024-01-16',
  };

  final Map<String, dynamic> _securityData = {
    'twoFactorEnabled': true,
    'loginAttempts': 5,
    'failedLoginAttempts': 0,
    'accountAge': '10 mois',
    'suspiciousActivity': false,
    'ipAddresses': ['196.XXX.XXX.XXX', '196.XXX.XXX.XXX'],
    'devices': ['Samsung Galaxy S21', 'iPhone 13'],
  };

  final List<Map<String, dynamic>> _transactions = [
    {'id': 1, 'type': 'Loyer', 'amount': 150000, 'status': 'completed', 'date': '2024-11-01'},
    {'id': 2, 'type': 'Dépôt', 'amount': 300000, 'status': 'completed', 'date': '2024-10-01'},
    {'id': 3, 'type': 'Loyer', 'amount': 150000, 'status': 'pending', 'date': '2024-12-01'},
  ];

  final List<Map<String, dynamic>> _contracts = [
    {'id': 1, 'property': 'Appartement T3 - Lomé', 'status': 'active', 'startDate': '2024-10-01'},
    {'id': 2, 'property': 'Studio - Agoé', 'status': 'expired', 'startDate': '2024-01-01'},
  ];

  @override
  Widget build(BuildContext context) {
    final typeColor = _getTypeColor(widget.userType);

    return Scaffold(
      appBar: AppBar(
        title: Text('Rapport - ${widget.userName}'),
        backgroundColor: typeColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _exportPdf,
            tooltip: 'Exporter PDF',
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareReport,
            tooltip: 'Partager',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Info Card
                  _buildUserInfoCard(),
                  const SizedBox(height: 16),

                  // Security Report Card
                  _buildSecurityCard(),
                  const SizedBox(height: 16),

                  // Financial Summary Card
                  _buildFinancialCard(),
                  const SizedBox(height: 16),

                  // Transactions History
                  _buildTransactionsCard(),
                  const SizedBox(height: 16),

                  // Contracts History
                  _buildContractsCard(),
                  const SizedBox(height: 24),

                  // Export Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _exportPdf,
                      icon: _isExporting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.picture_as_pdf),
                      label: Text(_isExporting ? 'Exportation...' : 'Exporter le rapport PDF'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: typeColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildUserInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05 * 255),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: _getTypeColor(widget.userType).withValues(alpha: 0.1 * 255),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    widget.userName.isNotEmpty ? widget.userName[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: _getTypeColor(widget.userType),
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.userName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1 * 255),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.green),
                      ),
                      child: const Text(
                        'Compte Vérifié',
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.email, 'Email', _userData['email']),
          _buildInfoRow(Icons.phone, 'Téléphone', _userData['phone']),
          _buildInfoRow(Icons.calendar_today, 'Membre depuis', _formatDate(_userData['createdAt'])),
          _buildInfoRow(Icons.access_time, 'Dernière connexion', _formatDate(_userData['lastLogin'])),
        ],
      ),
    );
  }

  Widget _buildSecurityCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.3 * 255),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.security, color: Colors.white, size: 24),
              SizedBox(width: 12),
              Text(
                'Rapport de Sécurité',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Security metrics
          Row(
            children: [
              _buildSecurityMetric(
                icon: Icons.verified_user,
                label: '2FA',
                value: _securityData['twoFactorEnabled'] ? 'Actif' : 'Inactif',
                color: Colors.white,
              ),
              const SizedBox(width: 16),
              _buildSecurityMetric(
                icon: Icons.login,
                label: 'Connexions',
                value: '${_securityData['loginAttempts']}',
                color: Colors.white,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildSecurityMetric(
                icon: Icons.warning,
                label: 'Alertes',
                value: _securityData['suspiciousActivity'] ? 'Oui' : 'Aucune',
                color: _securityData['suspiciousActivity'] ? Colors.orange : Colors.white,
              ),
              const SizedBox(width: 16),
              _buildSecurityMetric(
                icon: Icons.timer,
                label: 'Âge du compte',
                value: _securityData['accountAge'],
                color: Colors.white,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Devices
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15 * 255),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.devices, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Appareils utilisés',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...(_securityData['devices'] as List).map((device) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 24, bottom: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.smartphone, color: Colors.white70, size: 14),
                        const SizedBox(width: 8),
                        Text(
                          device,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityMetric({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15 * 255),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialCard() {
    final totalAmount = _transactions
        .where((t) => t['status'] == 'completed')
        .fold<int>(0, (sum, t) => sum + (t['amount'] as int));
    final pendingAmount = _transactions
        .where((t) => t['status'] == 'pending')
        .fold<int>(0, (sum, t) => sum + (t['amount'] as int));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05 * 255),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50).withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.attach_money, color: Color(0xFF4CAF50), size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'Résumé Financier',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildFinancialMetric(
                label: 'Transactions réussies',
                value: '${_transactions.where((t) => t['status'] == 'completed').length}',
                color: Colors.green,
              ),
              const SizedBox(width: 12),
              _buildFinancialMetric(
                label: 'En attente',
                value: '${_transactions.where((t) => t['status'] == 'pending').length}',
                color: Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildFinancialMetric(
                label: 'Total payé',
                value: '${(totalAmount / 1000).toStringAsFixed(0)}k XOF',
                color: Colors.blue,
              ),
              const SizedBox(width: 12),
              _buildFinancialMetric(
                label: 'En attente',
                value: '${(pendingAmount / 1000).toStringAsFixed(0)}k XOF',
                color: Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialMetric({
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1 * 255),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3 * 255)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05 * 255),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.receipt, color: Colors.blue, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'Historique des Transactions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._transactions.map((tx) {
            final statusColor = tx['status'] == 'completed' ? Colors.green : Colors.orange;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1 * 255),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      tx['type'] == 'Loyer' ? Icons.home : Icons.savings,
                      color: statusColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx['type'],
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _formatDate(tx['date']),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${(tx['amount'] / 1000).toStringAsFixed(0)}k XOF',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.1 * 255),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          tx['status'] == 'completed' ? 'Terminé' : 'En attente',
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildContractsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05 * 255),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.description, color: Colors.purple, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'Historique des Contrats',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._contracts.map((contract) {
            final statusColor = contract['status'] == 'active' ? Colors.green : Colors.grey;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1 * 255),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.home,
                      color: statusColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contract['property'],
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Depuis le ${_formatDate(contract['startDate'])}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1 * 255),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      contract['status'] == 'active' ? 'Actif' : 'Expiré',
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 12),
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[700], fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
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

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  void _exportPdf() async {
    setState(() => _isExporting = true);

    // Simulate PDF generation
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() => _isExporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rapport exporté avec succès!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _shareReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fonctionnalité de partage à implémenter'),
      ),
    );
  }
}



