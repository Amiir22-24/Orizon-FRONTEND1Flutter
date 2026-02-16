// lib/features/admin/screens/admin_contracts_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/occupancy_contract.dart';
import 'admin_contract_detail_screen.dart';

class AdminContractsScreen extends StatefulWidget {
  const AdminContractsScreen({super.key});

  @override
  State<AdminContractsScreen> createState() => _AdminContractsScreenState();
}

class _AdminContractsScreenState extends State<AdminContractsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Mock data for demonstration (will be replaced with actual API data)
  List<OccupancyContract> _allContracts = [];
  List<OccupancyContract> _pendingContracts = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadContracts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadContracts() async {
    setState(() => _isLoading = true);
    
    // Simulate API call - replace with actual service call
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock data
    _allContracts = [
      OccupancyContract(
        id: 1,
        propertyId: 1,
        clientId: 101,
        ownerId: 201,
        agentId: 301,
        startDate: DateTime.now().subtract(const Duration(days: 30)),
        endDate: DateTime.now().add(const Duration(days: 335)),
        contractUrl: 'https://example.com/contract1.pdf',
        status: 'active',
        amount: 150000,
        paymentMethod: 'tmoney',
        createdAt: DateTime.now().subtract(const Duration(days: 35)),
        clientName: 'Jean Dupont',
        clientPhone: '+228 90 00 00 00',
        ownerName: 'Marie Kouma',
        propertyTitle: 'Appartement T3 - Lomé',
      ),
      OccupancyContract(
        id: 2,
        propertyId: 2,
        clientId: 102,
        ownerId: 202,
        startDate: DateTime.now().add(const Duration(days: 7)),
        contractUrl: null,
        status: 'pending',
        amount: 200000,
        paymentMethod: 'flooz',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        clientName: 'Pierre Agoro',
        clientPhone: '+228 91 11 11 11',
        ownerName: 'Jean-Baptiste Mensah',
        propertyTitle: 'Maison individuelle - Kara',
      ),
      OccupancyContract(
        id: 3,
        propertyId: 3,
        clientId: 103,
        ownerId: 203,
        startDate: DateTime.now().subtract(const Duration(days: 90)),
        endDate: DateTime.now().add(const Duration(days: 275)),
        contractUrl: 'https://example.com/contract3.pdf',
        status: 'active',
        amount: 300000,
        paymentMethod: 'bank',
        createdAt: DateTime.now().subtract(const Duration(days: 95)),
        clientName: 'Aminata Sam',
        ownerName: 'Koffi Attiogbé',
        propertyTitle: 'Villa - Sokodé',
      ),
      OccupancyContract(
        id: 4,
        propertyId: 4,
        clientId: 104,
        ownerId: 204,
        agentId: 302,
        startDate: DateTime.now().subtract(const Duration(days: 180)),
        endDate: DateTime.now().add(const Duration(days: 185)),
        contractUrl: 'https://example.com/contract4.pdf',
        status: 'expired',
        amount: 100000,
        paymentMethod: 'tmoney',
        createdAt: DateTime.now().subtract(const Duration(days: 185)),
        clientName: ' Kodjo Agbéti',
        ownerName: 'Assétou Diallo',
        propertyTitle: 'Studio - Agoé',
      ),
    ];

    _pendingContracts = _allContracts.where((c) => c.isPending).toList();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contrats d\'Occupation'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadContracts,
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
                    hintText: 'Rechercher un contrat...',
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
                  Tab(text: 'Tous'),
                  Tab(text: 'En attente'),
                  Tab(text: 'Actifs'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildContractList(_allContracts, 'all'),
                _buildContractList(_pendingContracts, 'pending'),
                _buildContractList(
                  _allContracts.where((c) => c.isActive).toList(),
                  'active',
                ),
              ],
            ),
    );
  }

  Widget _buildContractList(List<OccupancyContract> contracts, String filterType) {
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      contracts = contracts.where((contract) {
        return contract.id.toString().contains(_searchQuery) ||
            contract.clientName?.toLowerCase().contains(_searchQuery) == true ||
            contract.ownerName?.toLowerCase().contains(_searchQuery) == true ||
            contract.propertyTitle?.toLowerCase().contains(_searchQuery) == true;
      }).toList();
    }

    if (contracts.isEmpty) {
      return _buildEmptyState(filterType);
    }

    return RefreshIndicator(
      onRefresh: () async => _loadContracts(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: contracts.length,
        itemBuilder: (context, index) {
          final contract = contracts[index];
          return _ContractCard(
            contract: contract,
            onTap: () => _navigateToDetail(contract),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(String filterType) {
    String message;
    IconData icon;

    switch (filterType) {
      case 'pending':
        message = 'Aucun contrat en attente de vérification';
        icon = Icons.pending_actions;
        break;
      case 'active':
        message = 'Aucun contrat actif';
        icon = Icons.check_circle_outline;
        break;
      default:
        message = 'Aucun contrat trouvé';
        icon = Icons.description;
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

  void _navigateToDetail(OccupancyContract contract) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminContractDetailScreen(contract: contract),
      ),
    );
  }
}

class _ContractCard extends StatelessWidget {
  final OccupancyContract contract;
  final VoidCallback onTap;

  const _ContractCard({required this.contract, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(contract.status);
    final isUrgent = contract.isPending;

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
                          _getStatusLabel(contract.status),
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
                    '#${contract.id}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Property title
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E88E5).withValues(alpha: 0.1 * 255),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.home, color: Color(0xFF1E88E5), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contract.propertyTitle ?? 'Propriété',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Contrat d\'occupation',
                          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Amount
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contract.formattedAmount,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4CAF50),
                        ),
                      ),
                      Text(
                        _getPaymentMethodLabel(contract.paymentMethod),
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.purple.withValues(alpha: 0.1 * 255),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          contract.contractUrl != null ? Icons.description : Icons.pending,
                          size: 16,
                          color: Colors.purple,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          contract.contractUrl != null ? 'Contrat uploadé' : 'En attente',
                          style: const TextStyle(
                            color: Colors.purple,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              // Client and Owner info
              Row(
                children: [
                  Expanded(
                    child: _buildUserMiniInfo(
                      label: 'Locataire',
                      name: contract.clientName ?? 'N/A',
                      icon: Icons.person,
                      color: Colors.blue,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.grey[300],
                  ),
                  Expanded(
                    child: _buildUserMiniInfo(
                      label: 'Propriétaire',
                      name: contract.ownerName ?? 'N/A',
                      icon: Icons.account_balance,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              // Dates
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'Du ${_formatDate(contract.startDate)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  if (contract.endDate != null) ...[
                    const Text(' au ', style: TextStyle(color: Colors.grey)),
                    Text(
                      _formatDate(contract.endDate!),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserMiniInfo({
    required String label,
    required String name,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1 * 255),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                ),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'active':
        return Colors.green;
      case 'expired':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'En attente';
      case 'active':
        return 'Actif';
      case 'expired':
        return 'Expiré';
      case 'cancelled':
        return 'Annulé';
      default:
        return status;
    }
  }

  String _getPaymentMethodLabel(String method) {
    switch (method) {
      case 'tmoney':
        return 'T-Money';
      case 'flooz':
        return 'Flooz';
      case 'bank':
        return 'Virement bancaire';
      case 'cash':
        return 'Espèces';
      default:
        return method;
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}



