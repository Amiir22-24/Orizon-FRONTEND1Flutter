// lib/features/client/screens/client_payment_stripe_screen.dart
//
// Stripe Payment Screen for Client
// Handles card input and payment confirmation

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/payment_provider.dart';
import '../../../core/models/occupancy_contract.dart';
import '../../../core/models/transaction.dart';
import '../../../core/services/transaction_service.dart';

class ClientPaymentStripeScreen extends StatefulWidget {
  final double amount;
  final String paymentType;
  final OccupancyContract contract;

  const ClientPaymentStripeScreen({
    super.key,
    required this.amount,
    required this.paymentType,
    required this.contract,
  });

  @override
  State<ClientPaymentStripeScreen> createState() => _ClientPaymentStripeScreenState();
}

class _ClientPaymentStripeScreenState extends State<ClientPaymentStripeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvcController = TextEditingController();
  final _cardHolderController = TextEditingController();
  
  bool _isProcessing = false;
  String? _errorMessage;

  // Stripe test card numbers
  final List<String> _testCards = [
    '4242 4242 4242 4242',
    '4000 0566 5566 5556',
    '4111 1111 1111 1111',
  ];

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvcController.dispose();
    _cardHolderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = context.watch<PaymentProvider>();
    final authProvider = context.watch<AuthProvider>();
    
    final fee = PaymentProvider.calculateStripeFee(widget.amount);
    final total = PaymentProvider.getTotalWithFee(widget.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paiement Stripe'),
        backgroundColor: const Color(0xFF635BEB),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Payment summary card
            _buildPaymentSummary(total, fee),
            
            const SizedBox(height: 24),
            
            // Card input form
            _buildCardForm(),
            
            const SizedBox(height: 8),
            
            // Test cards info (development only)
            _buildTestCardsInfo(),
            
            const SizedBox(height: 24),
            
            // Pay button
            _buildPayButton(paymentProvider, authProvider),
            
            const SizedBox(height: 16),
            
            // Security note
            _buildSecurityNote(),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSummary(double total, double fee) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Property info
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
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
                        widget.contract.propertyTitle ?? 'Propriété',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.contract.propertyLocation,
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const Divider(height: 24),
            
            // Amount breakdown
            _buildAmountRow('Type de paiement', _getPaymentTypeLabel()),
            _buildAmountRow('Montant', '${widget.amount.toStringAsFixed(0)} XOF'),
            _buildAmountRow('Frais de traitement', '${fee.toStringAsFixed(0)} XOF'),
            
            const Divider(height: 16),
            
            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total à payer',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${total.toStringAsFixed(0)} XOF',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF635BEB),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildCardForm() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Card holder name
              TextFormField(
                controller: _cardHolderController,
                decoration: const InputDecoration(
                  labelText: 'Nom du titulaire',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le nom du titulaire est requis';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // Card number
              TextFormField(
                controller: _cardNumberController,
                decoration: const InputDecoration(
                  labelText: 'Numéro de carte',
                  prefixIcon: Icon(Icons.credit_card),
                  border: OutlineInputBorder(),
                  hintText: '4242 4242 4242 4242',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le numéro de carte est requis';
                  }
                  final cleaned = value.replaceAll(RegExp(r'\s'), '');
                  if (cleaned.length < 13 || cleaned.length > 19) {
                    return 'Numéro de carte invalide';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // Expiry and CVC row
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expiryController,
                      decoration: const InputDecoration(
                        labelText: 'Expiration',
                        prefixIcon: Icon(Icons.calendar_today),
                        border: OutlineInputBorder(),
                        hintText: 'MM/YY',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Requis';
                        }
                        if (!value.contains('/')) {
                          return 'Format: MM/YY';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _cvcController,
                      decoration: const InputDecoration(
                        labelText: 'CVC',
                        prefixIcon: Icon(Icons.lock),
                        border: OutlineInputBorder(),
                        hintText: '123',
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Requis';
                        }
                        if (value.length < 3) {
                          return '3-4 chiffres';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[300]!),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTestCardsInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info, color: Colors.amber[700], size: 18),
              const SizedBox(width: 8),
              Text(
                'Cartes de test (développement)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.amber[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._testCards.map((card) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '• $card',
              style: TextStyle(fontSize: 12, color: Colors.amber[800]),
            ),
          )),
          const SizedBox(height: 4),
          Text(
            'CVC: 123 | Exp: 12/25',
            style: TextStyle(fontSize: 11, color: Colors.amber[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildPayButton(PaymentProvider paymentProvider, authProvider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isProcessing ? null : () => _processPayment(paymentProvider, authProvider),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF635BEB),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isProcessing
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text(
                'Payer maintenant',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildSecurityNote() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.lock, size: 14, color: Colors.grey),
        const SizedBox(width: 4),
        Text(
          'Paiement sécurisé par Stripe',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  String _getPaymentTypeLabel() {
    switch (widget.paymentType) {
      case 'monthly_rent':
        return 'Loyer mensuel';
      case 'security_deposit':
        return 'Caution';
      case 'agency_fees':
        return 'Frais d\'agence';
      default:
        return widget.paymentType;
    }
  }

  Future<void> _processPayment(PaymentProvider paymentProvider, authProvider) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      // Step 1: Create PaymentIntent
      final intentCreated = await paymentProvider.createStripePaymentIntent(
        amount: widget.amount,
        paymentType: widget.paymentType,
        propertyId: widget.contract.propertyId,
        contractId: widget.contract.id,
        description: '${_getPaymentTypeLabel()} - ${widget.contract.propertyTitle}',
      );

      if (!intentCreated) {
        setState(() {
          _isProcessing = false;
          _errorMessage = paymentProvider.errorMessage ?? 'Erreur lors de la création du paiement';
        });
        return;
      }

      // Step 2: Create payment method (simulated for now)
      // In production, this would use Stripe SDK
      final paymentMethodId = 'pm_${DateTime.now().millisecondsSinceEpoch}';

      // Step 3: Confirm payment
      final paymentConfirmed = await paymentProvider.confirmStripePayment(paymentMethodId);

      if (paymentConfirmed && paymentProvider.stripePaymentStatus == 'succeeded') {
        // Payment successful - create transaction record
        final transaction = Transaction(
          id: 0,
          senderId: authProvider.user?.id ?? 0,
          receiverId: widget.contract.ownerId,
          propertyId: widget.contract.propertyId,
          contractId: widget.contract.id,
          transactionType: widget.paymentType,
          amount: widget.amount,
          currency: 'XOF',
          paymentMethod: 'stripe',
          status: 'completed',
          transactionId: paymentProvider.paymentIntentId,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          senderName: '${authProvider.user?.firstName} ${authProvider.user?.lastName}',
          senderType: 'user',
          receiverName: widget.contract.ownerName,
          receiverType: 'owner',
          propertyTitle: widget.contract.propertyTitle,
          propertyAddress: widget.contract.propertyAddress,
        );

        // Save transaction (backend will handle this)
        await TransactionService().createTransaction(transaction);

        if (mounted) {
          // Show success dialog
          _showSuccessDialog();
        }
      } else {
        setState(() {
          _isProcessing = false;
          _errorMessage = paymentProvider.errorMessage ?? 'Le paiement a échoué';
        });
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _errorMessage = 'Erreur: $e';
      });
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.green[100],
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 60,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Paiement réussi!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Votre paiement de ${widget.amount.toStringAsFixed(0)} XOF a été traité avec succès.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            const Text(
              'Un reçu vous a été envoyé par email.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close payment screen
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
              child: const Text('Retour'),
            ),
          ),
        ],
      ),
    );
  }
}
