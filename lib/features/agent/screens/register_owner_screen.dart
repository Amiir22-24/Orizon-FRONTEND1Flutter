// lib/features/agent/screens/register_owner_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/agent_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/user.dart';

class RegisterOwnerScreen extends StatefulWidget {
  const RegisterOwnerScreen({super.key});

  @override
  State<RegisterOwnerScreen> createState() => _RegisterOwnerScreenState();
}

class _RegisterOwnerScreenState extends State<RegisterOwnerScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _regionController = TextEditingController();

  bool _isLoading = false;
  bool _isCheckingExisting = false;
  User? _existingOwner;
  String? _checkError;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _regionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enregistrer un Propriétaire'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Enregistrez les coordonnées d\'un propriétaire. '
                        'Si le propriétaire existe déjà, il sera automatiquement retrouvé.',
                        style: TextStyle(color: Colors.blue[800], fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Check existing owner section
              _buildCheckExistingSection(),
              
              const SizedBox(height: 24),
              
              // Existing owner found indicator
              if (_existingOwner != null)
                _buildExistingOwnerCard(),
              
              // Form fields
              _buildFormFields(),
              
              const SizedBox(height: 32),
              
              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          _existingOwner != null 
                              ? 'Associer à ce propriétaire existant'
                              : 'Enregistrer le propriétaire',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckExistingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Vérifier si le propriétaire existe',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Numéro de téléphone',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _isCheckingExisting ? null : _checkExistingOwner,
              icon: const Icon(Icons.search, size: 18),
              label: const Text('Vérifier'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        if (_isCheckingExisting)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(),
          ),
        if (_checkError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _checkError!,
              style: TextStyle(color: Colors.red[700], fontSize: 13),
            ),
          ),
      ],
    );
  }

  Widget _buildExistingOwnerCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green[700]),
              const SizedBox(width: 8),
              Text(
                'Propriétaire existant trouvé!',
                style: TextStyle(
                  color: Colors.green[800],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${_existingOwner!.firstName} ${_existingOwner!.lastName}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(_existingOwner!.email, style: TextStyle(color: Colors.grey[600])),
          if (_existingOwner!.phone != null)
            Text(_existingOwner!.phone!, style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 8),
          Text(
            'La propriété sera automatiquement attribuée à ce propriétaire.',
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildFormFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Coordonnées du propriétaire',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 16),
        
        // Nom
        TextFormField(
          controller: _firstNameController,
          decoration: const InputDecoration(
            labelText: 'Nom *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person),
          ),
          validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
        ),
        
        const SizedBox(height: 16),
        
        // Prénom
        TextFormField(
          controller: _lastNameController,
          decoration: const InputDecoration(
            labelText: 'Prénom *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person_outline),
          ),
          validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
        ),
        
        const SizedBox(height: 16),
        
        // Téléphone
        TextFormField(
          controller: _phoneController,
          decoration: const InputDecoration(
            labelText: 'Numéro de téléphone *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.phone),
          ),
          keyboardType: TextInputType.phone,
          validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
        ),
        
        const SizedBox(height: 16),
        
        // Email
        TextFormField(
          controller: _emailController,
          decoration: const InputDecoration(
            labelText: 'Email',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.email),
          ),
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) return null;
            final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
            if (!regex.hasMatch(value)) return 'Email invalide';
            return null;
          },
        ),
        
        const SizedBox(height: 16),
        
        // Adresse
        TextFormField(
          controller: _addressController,
          decoration: const InputDecoration(
            labelText: 'Adresse *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.location_on),
          ),
          validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
        ),
        
        const SizedBox(height: 16),
        
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'Ville',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _regionController,
                decoration: const InputDecoration(
                  labelText: 'Région',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _checkExistingOwner() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      setState(() => _checkError = 'Veuillez entrer un numéro de téléphone');
      return;
    }

    setState(() {
      _isCheckingExisting = true;
      _checkError = null;
      _existingOwner = null;
    });

    try {
      final agentProvider = context.read<AgentProvider>();
      final existing = await agentProvider.checkExistingOwner(phone: phone);
      
      if (mounted) {
        setState(() {
          _isCheckingExisting = false;
          if (existing != null) {
            _existingOwner = existing;
            // Auto-fill form with existing data
            _firstNameController.text = existing.firstName ?? '';
            _lastNameController.text = existing.lastName ?? '';
            _emailController.text = existing.email;
            _addressController.text = existing.address ?? '';
            _cityController.text = existing.city ?? '';
            _regionController.text = existing.region ?? '';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCheckingExisting = false;
          _checkError = 'Erreur lors de la vérification';
        });
      }
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final agentProvider = context.read<AgentProvider>();
      final authProvider = context.read<AuthProvider>();
      final agentId = authProvider.user?.agentProfile?.id;

      if (agentId == null) {
        throw Exception('Impossible de récupérer l\'ID de l\'agent');
      }

      final ownerData = <String, dynamic>{
        'first_name': _firstNameController.text.trim(),
        'last_name': _lastNameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'address': _addressController.text.trim(),
        'city': _cityController.text.trim(),
        'region': _regionController.text.trim(),
        'agent_id': agentId,
        'existing_owner_id': _existingOwner?.id,
      };

      if (_existingOwner != null) {
        // Si propriétaire existant, juste retourner
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Propriété attribuée à ${_existingOwner!.firstName} ${_existingOwner!.lastName}'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, _existingOwner);
        }
        return;
      }

      // Nouveau propriétaire - obtenir le matricule généré
      final newOwner = await agentProvider.registerOwner(ownerData);

      if (newOwner != null && mounted) {
        // Afficher le matricule généré
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Propriétaire Enregistré!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 48),
                const SizedBox(height: 16),
                Text(
                  '${newOwner.firstName} ${newOwner.lastName}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (newOwner.matricule != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1 * 255),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.badge, color: Colors.orange),
                        const SizedBox(width: 8),
                        Text(
                          'Matricule: ${newOwner.matricule}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                const Text(
                  'Ce matricule sera affiché sur le profil du propriétaire et permettra de le retrouver lors de la création de propriétés.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context, newOwner);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                ),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        throw Exception(agentProvider.errorMessage ?? 'Erreur lors de l\'enregistrement');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}

