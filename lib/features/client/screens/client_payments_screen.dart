// lib/features/client/screens/client_payments_screen.dart
//
// Client Payments Screen with Stripe Integration
// Shows occupied properties and payment types (Loyer, Caution, Frais d'agence)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/payment_provider.dart';
import '../../../core/models/occupancy_contract.dart';
import '../../../core/models/payment_type.dart';
import 'client_payment_stripe_screen.dart';

class ClientPaymentsScreen extends StatefulWidget {
  const ClientPaymentsScreen({super.key});

  @override
  State<ClientPaymentsScreen> createState() => _ClientPaymentsScreenState();
}

class _ClientPaymentsScreenState extends State<ClientPaymentsScreen> {
  int _selectedPropertyIndex = -1;
  String _selectedPaymentType = 'monthly_rent';
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOccupiedProperties();
    });
  }

  Future<void> _loadOccupiedProperties() async {
    final authProvider = context.read<AuthProvider>();
    final paymentProvider = context.read<PaymentProvider>();
    
    if (authProvider.user?.id != null) {
      await paymentProvider.fetchOccupiedProperties(clientId: authProvider.user!.id);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final paymentProvider = context.watch<PaymentProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Paiements'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOccupiedProperties,
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Row
          _buildStatsRow(paymentProvider),
          
          // Content
          Expanded(
            child: paymentProvider.isLoading && paymentProvider.occupiedProperties.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : paymentProvider.occupiedProperties.isEmpty
                    ? _buildEmptyState()
                    : _buildPropertiesList(paymentProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(PaymentProvider paymentProvider) {
    final occupiedCount = paymentProvider.occupiedProperties.length;
    final activeCount = paymentProvider.occupiedProperties.where((p) => p.isActive).length;

    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF1E88E5).withValues(alpha: 0.1 * 255),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem(
            icon: Icons.home,
            value: occupiedCount.toString(),
            label: 'Propriétés',
            color: Colors.blue,
          ),
          _buildStatItem(
            icon: Icons.check_circle,
            value: activeCount.toString(),
            label: 'Actives',
            color: Colors.green,
          ),
          _buildStatItem(
            icon: Icons.payment,
            value: '${paymentProvider.userTransactions.length}',
            label: 'Paiements',
            color: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.home_work,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucune propriété occupée',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            'Vous n\'avez pas encore de propriétés occupées',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPropertiesList(PaymentProvider paymentProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section: Propriétés occupées
          const Text(
            'Sélectionnez une propriété',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          
          ...paymentProvider.occupiedProperties.asMap().entries.map((entry) {
            final index = entry.key;
            final contract = entry.value;
            final isSelected = _selectedPropertyIndex == index;
            
            return PropertyPaymentCard(
              contract: contract,
              isSelected: isSelected,
              onTap: () => _selectProperty(index, contract),
            );
          }),
          
          const SizedBox(height: 24),
          
          // Section: Type de paiement (only if property selected)
          if (_selectedPropertyIndex >= 0)
            _buildPaymentTypeSection(paymentProvider),
          
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  void _selectProperty(int index, OccupancyContract contract) {
    setState(() {
      _selectedPropertyIndex = index;
      _selectedPaymentType = 'monthly_rent';
      // Set default amount based on contract
      _amountController.text = contract.amount.toStringAsFixed(0);
    });
  }

  Widget _buildPaymentTypeSection(PaymentProvider paymentProvider) {
    final contract = paymentProvider.occupiedProperties[_selectedPropertyIndex];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Type de paiement',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        // Payment type options
        _buildPaymentTypeOption(
          type: 'monthly_rent',
          title: 'Loyer mensuel',
          description: 'Paiement du loyer pour ce mois',
          icon: Icons.calendar_today,
          color: Colors.blue,
          contract: contract,
        ),
        const SizedBox(height: 8),
        _buildPaymentTypeOption(
          type: 'security_deposit',
          title: 'Caution',
          description: 'Dépôt de garantie (équivalent au loyer)',
          icon: Icons.savings,
          color: Colors.green,
          contract: contract,
        ),
        const SizedBox(height: 8),
        _buildPaymentTypeOption(
          type: 'agency_fees',
          title: 'Frais d\'agence',
          description: 'Commission de l\'agence (10% du loyer)',
          icon: Icons.account_balance,
          color: Colors.orange,
          contract: contract,
        ),
        
        const SizedBox(height: 24),
        
        // Amount input
        _buildAmountInput(contract),
        
        const SizedBox(height: 24),
        
        // Stripe payment button
        _buildStripePaymentButton(paymentProvider, contract),
        
        const SizedBox(height: 16),
        
        // Other payment methods
        _buildOtherPaymentMethods(contract),
      ],
    );
  }

  Widget _buildPaymentTypeOption({
    required String type,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required OccupancyContract contract,
  }) {
    final isSelected = _selectedPaymentType == type;
    final amount = _getAmountForType(type, contract);
    
    return Card(
      color: isSelected ? color.withValues(alpha: 0.1 * 255) : Colors.white,
      borderOnForeground: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? color : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedPaymentType = type;
            _amountController.text = amount.toStringAsFixed(0);
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? color : Colors.black87,
                      ),
                    ),
                    Text(
                      description,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Text(
                '${amount.toStringAsFixed(0)} XOF',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(width: 8),
              if (isSelected)
                Icon(Icons.check_circle, color: color),
            ],
          ),
        ),
      ),
    );
  }

  double _getAmountForType(String type, OccupancyContract contract) {
    switch (type) {
      case 'monthly_rent':
        return contract.amount;
      case 'security_deposit':
        return contract.amount;
      case 'agency_fees':
        return contract.amount * 0.10; // 10% of rent
      default:
        return contract.amount;
    }
  }

  Widget _buildAmountInput(OccupancyContract contract) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Montant',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.attach_money),
            suffixIcon: const Text('XOF', style: TextStyle(fontSize: 16)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            hintText: 'Entrez le montant',
          ),
          onChanged: (value) {
            setState(() {});
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Minimum: ${(contract.amount * 0.10).toStringAsFixed(0)} XOF',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildStripePaymentButton(PaymentProvider paymentProvider, OccupancyContract contract) {
    final amount = double.tryParse(_amountController.text) ?? 0;
    final isValid = amount > 0;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isValid ? () => _initiateStripePayment(paymentProvider, contract) : null,
        icon: const Icon(Icons.payment, color: Colors.white),
        label: const Text('Payer avec Stripe'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF635BEB), // Stripe purple
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildOtherPaymentMethods(OccupancyContract contract) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Autres méthodes de paiement',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        
        Row(
          children: [
            Expanded(
              child: _buildPaymentMethodButton(
                name: 'T-Money',
                operator: 'tmoney',
                icon: '📱',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPaymentMethodButton(
                name: 'Flooz',
                operator: 'flooz',
                icon: '📲',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPaymentMethodButton({
    required String name,
    required String operator,
    required String icon,
  }) {
    return OutlinedButton.icon(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Redirection vers $name...'),
            backgroundColor: const Color(0xFF1E88E5),
          ),
        );
      },
      icon: Text(icon, style: const TextStyle(fontSize: 20)),
      label: Text(name),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _initiateStripePayment(PaymentProvider paymentProvider, OccupancyContract contract) {
    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) return;

    // Navigate to Stripe payment screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClientPaymentStripeScreen(
          amount: amount,
          paymentType: _selectedPaymentType,
          contract: contract,
        ),
      ),
    );
  }
}

class PropertyPaymentCard extends StatelessWidget {
  final OccupancyContract contract;
  final bool isSelected;
  final VoidCallback onTap;

  const PropertyPaymentCard({
    super.key,
    required this.contract,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isSelected ? const Color(0xFF1E88E5).withValues(alpha: 0.1 * 255) : Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? const Color(0xFF1E88E5) : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.home, color: Colors.grey),
                  ),
                  const SizedBox(width: 16),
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
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                contract.propertyLocation,
                                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle, color: Color(0xFF1E88E5)),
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
                          contract.formattedAmount,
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
                          'Statut',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: contract.isActive ? Colors.green[100] : Colors.grey[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            contract.isActive ? 'Actif' : contract.status,
                            style: TextStyle(
                              fontSize: 12,
                              color: contract.isActive ? Colors.green[700] : Colors.grey[700],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
