// lib/features/property/screens/occupancy_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/models/property.dart';
import '../../../core/models/user.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/services/occupancy_service.dart';

class OccupancyScreen extends StatefulWidget {
  final Property property;

  const OccupancyScreen({super.key, required this.property});

  @override
  State<OccupancyScreen> createState() => _OccupancyScreenState();
}

class _OccupancyScreenState extends State<OccupancyScreen> {
  final OccupancyService _occupancyService = OccupancyService();
  final ImagePicker _picker = ImagePicker();

  int? _selectedClientId;
  User? _selectedClient;
  final List<User> _allClients = [];
  List<User> _filteredClients = [];
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = false;
  bool _isLoadingClients = false;
  String? _contractFilePath;

  // Payment info
  String _paymentMethod = 'tmoney';
  final List<String> _paymentMethods = ['tmoney', 'flooz', 'fedapay'];

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    setState(() => _isLoadingClients = true);
    try {
      // In a real app, you'd have an endpoint to get all users/clients
      // For now, we'll use the auth provider to get the current user
      // and allow adding client info manually
      
      // Simulate loading clients - in production, fetch from API
      _allClients.clear();
      _filteredClients.clear();
      
      // Add a placeholder for demo
      final currentUser = context.read<AuthProvider>().user;
      if (currentUser != null) {
        _allClients.add(currentUser);
        _filteredClients.add(currentUser);
      }
      
    } catch (e) {
      debugPrint('Error loading clients: $e');
    } finally {
      setState(() => _isLoadingClients = false);
    }
  }

  void _searchClients(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredClients = List.from(_allClients);
      });
      return;
    }

    setState(() {
      _filteredClients = _allClients.where((client) {
        final name = '${client.firstName ?? ''} ${client.lastName ?? ''}'.toLowerCase();
        final email = client.email.toLowerCase();
        final phone = client.phone?.toLowerCase() ?? '';
        final searchQuery = query.toLowerCase();
        return name.contains(searchQuery) || 
               email.contains(searchQuery) || 
               phone.contains(searchQuery);
      }).toList();
    });
  }

  Future<void> _pickContract() async {
    try {
      final XFile? file = await _picker.pickMedia(
        maxWidth: 1200,
        maxHeight: 1200,
      );
      
      if (file != null) {
        setState(() {
          _contractFilePath = file.path;
        });
      }
    } catch (e) {
      debugPrint('Error picking contract file: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la sélection du fichier: $e')),
      );
    }
  }

  Future<void> _submitOccupancy() async {
    if (_selectedClientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner un client')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Calculate rent amount from property price
      final amount = widget.property.price;

      // Create occupancy contract
      final success = await _occupancyService.markPropertyAsOccupied(
        propertyId: widget.property.id,
        clientId: _selectedClientId!,
        contractUrl: _contractFilePath,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Propriété marquée comme occupée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Navigate back
        Navigator.of(context).pop(true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l\'occupation')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showClientSelectionDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sélectionner le Client',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Rechercher par nom, email, téléphone...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: _searchClients,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoadingClients
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredClients.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.person_off, size: 48, color: Colors.grey),
                              const SizedBox(height: 16),
                              const Text('Aucun client trouvé'),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.add),
                                label: const Text('Ajouter manuellement'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filteredClients.length,
                          itemBuilder: (context, index) {
                            final client = _filteredClients[index];
                            final isSelected = _selectedClientId == client.id;
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isSelected 
                                    ? Theme.of(context).primaryColor 
                                    : Colors.grey[300],
                                child: Text(
                                  '${(client.firstName ?? '').isEmpty ? '?' : client.firstName![0]}${(client.lastName ?? '').isEmpty ? '?' : client.lastName![0]}',
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : Colors.black,
                                  ),
                                ),
                              ),
                              title: Text('${client.firstName ?? ''} ${client.lastName ?? ''}'),
                              subtitle: Text(client.email),
                              trailing: isSelected 
                                  ? const Icon(Icons.check_circle, color: Colors.green)
                                  : null,
                              onTap: () {
                                setState(() {
                                  _selectedClientId = client.id;
                                  _selectedClient = client;
                                });
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Occupation de la Propriété'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Property Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.property.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.property.city}, ${widget.property.region}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.property.formattedPrice,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E88E5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Client Selection
            const Text(
              'Client *',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _showClientSelectionDialog,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _selectedClientId == null ? Colors.red : Colors.grey,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey[50],
                ),
                child: Row(
                  children: [
                    _selectedClient != null
                        ? CircleAvatar(
                            backgroundColor: Theme.of(context).primaryColor,
                            child: Text(
                              '${(_selectedClient!.firstName ?? '').isEmpty ? '?' : _selectedClient!.firstName![0]}${(_selectedClient!.lastName ?? '').isEmpty ? '?' : _selectedClient!.lastName![0]}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          )
                        : const Icon(Icons.person, color: Colors.grey),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _selectedClient != null
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_selectedClient!.firstName ?? ''} ${_selectedClient!.lastName ?? ''}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                if (_selectedClient!.email != null)
                                  Text(
                                    _selectedClient!.email!,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            )
                          : const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sélectionner un client',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  'Ce champ est obligatoire',
                                  style: TextStyle(color: Colors.red, fontSize: 12),
                                ),
                              ],
                            ),
                    ),
                    const Icon(Icons.arrow_drop_down, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Contract Upload
            const Text(
              'Contrat d\'occupation',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  if (_contractFilePath != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Fichier sélectionné',
                              style: TextStyle(color: Colors.green[800]),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() => _contractFilePath = null);
                            },
                            child: const Text('Modifier'),
                          ),
                        ],
                      ),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: _pickContract,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Télécharger le contrat (PDF)'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[200],
                        foregroundColor: Colors.black87,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'Format accepté: PDF, JPG, PNG',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Payment Method
            const Text(
              'Mode de paiement',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _paymentMethod,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              items: _paymentMethods.map((method) {
                String displayName;
                Color iconColor;
                
                switch (method) {
                  case 'tmoney':
                    displayName = 'TMoney';
                    iconColor = Colors.purple;
                    break;
                  case 'flooz':
                    displayName = 'Flooz';
                    iconColor = Colors.orange;
                    break;
                  case 'fedapay':
                    displayName = 'Fedapay';
                    iconColor = Colors.blue;
                    break;
                  default:
                    displayName = method;
                    iconColor = Colors.grey;
                }
                
                return DropdownMenuItem(
                  value: method,
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: iconColor.withValues(alpha: 0.2 * 255),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          method == 'tmoney' ? Icons.phone :
                          method == 'flooz' ? Icons.phone_android :
                          Icons.credit_card,
                          size: 14,
                          color: iconColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(displayName),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) => setState(() => _paymentMethod = value ?? 'tmoney'),
            ),
            const SizedBox(height: 24),

            // Warning
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.amber[800]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Après l\'occupation, la propriété ne sera plus visible pour les autres utilisateurs.',
                      style: TextStyle(color: Colors.amber[900], fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitOccupancy,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Confirmer l\'occupation',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



