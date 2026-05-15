// lib/features/property_details/screens/property_details_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/models/property.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/providers/favorite_provider.dart';
import '../../../core/providers/contract_provider.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/occupancy_request_provider.dart';
import '../../../core/services/chat_service.dart';
import '../../../core/services/property_service.dart';
import '../widgets/property_gallery.dart';
import '../widgets/property_info.dart';
import '../widgets/property_features.dart';
import '../widgets/property_rating_display.dart';
import '../../chat/screens/chat_detail_screen.dart';
import '../../profile/screens/profile_screen.dart';

class PropertyDetailsScreen extends StatefulWidget {
  final Property? property;
  final bool showOccupiedButton;

  const PropertyDetailsScreen({
    super.key,
    this.property,
    this.showOccupiedButton = false,
  });

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  final PropertyService _propertyService = PropertyService();
  bool _isLoadingChat = false;
  Property? _currentProperty;
  bool _isLoadingDetails = false;
  bool _isSubmittingRequest = false;

  // Get effective property (with fallback to empty property if null)
  Property get _effectiveProperty => _currentProperty ?? widget.property ?? Property(
    id: 0,
    title: '',
    description: '',
    catalogType: 'residential',
    propertyType: 'apartment',
    operationType: 'rent',
    price: 0,
    currency: 'XOF',
    condition: 'good',
    address: '',
    city: '',
    region: '',
    latitude: 0,
    longitude: 0,
    bedrooms: 0,
    bathrooms: 0,
    surfaceArea: 0,
    floors: 0,
    starRating: 0,
    mainPhotoUrl: '',
    photos: [],
    amenities: [],
    ownerId: 0,
  );

  @override
  void initState() {
    super.initState();
    _currentProperty = widget.property;
    
    // Si l'objet property est incomplet (ex: venant d'une recherche), on récupère les détails complets
    if (_currentProperty != null && (_currentProperty!.ownerId == 0 || _currentProperty!.description.isEmpty)) {
      _fetchFullDetails();
    }
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContractProvider>().fetchContracts();
    });
  }

  Future<void> _fetchFullDetails() async {
    if (_isLoadingDetails) return;
    setState(() => _isLoadingDetails = true);
    final propertyId = _effectiveProperty.id;
    debugPrint('[DEBUG] Fetching full details for property $propertyId...');
    
    try {
      final fullProperty = await _propertyService.getPropertyById(propertyId);
      if (fullProperty != null && mounted) {
        debugPrint('[DEBUG] Details loaded! OwnerID: ${fullProperty.ownerId}, AgentID: ${fullProperty.agentId}');
        setState(() {
          _currentProperty = fullProperty;
          _isLoadingDetails = false;
        });
      } else {
        debugPrint('[DEBUG] Fetch returned null for property $propertyId');
        setState(() => _isLoadingDetails = false);
      }
    } catch (e) {
      debugPrint('[DEBUG] Error fetching details: $e');
      if (mounted) {
        setState(() => _isLoadingDetails = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final property = _effectiveProperty;
    final isOccupied = property.isOccupied;
    final authProvider = context.watch<AuthProvider>();
    final isAdmin = authProvider.user?.isAdmin == true;
    final isOwner = authProvider.user?.isOwner == true && 
                   authProvider.user?.id == property.ownerId;
    final isAgent = authProvider.user?.isAgent == true &&
                   authProvider.user?.id == property.agentId;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Images
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: PropertyGallery(property: property),
            ),
            actions: [
              if (!isOccupied)
                Consumer<FavoriteProvider>(
                  builder: (context, favorites, _) {
                    final isFavorite = favorites.isFavorite(property.id);
                    return IconButton(
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_outline,
                        color: isFavorite ? Colors.red : Colors.white,
                      ),
                      onPressed: () async {
                        if (isFavorite) {
                          await context
                              .read<PropertyProvider>()
                              .removeFromFavorites(property.id);
                          favorites.removeFavorite(property.id);
                        } else {
                          await context
                              .read<PropertyProvider>()
                              .addToFavorites(property.id);
                          favorites.addFavorite(property.id);
                        }
                      },
                    );
                  },
                ),
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () {
                  // TODO: Implement share
                },
              ),
            ],
          ),

          // Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PropertyInfo(
                  property: property,
                  showOwnerContact: !(!isAdmin && !isOwner && !isAgent),
                ),
                const Divider(),
                PropertyFeatures(property: property),
                const Divider(),
                // Affichage des étoiles
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber[700], size: 24),
                          const SizedBox(width: 8),
                          Text(
                            'Note de la Propriété',
                            style: TextStyle(
                              color: Colors.amber[800],
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      PropertyRatingDisplay(
                        rating: property.calculatedRating,
                        showLabel: true,
                      ),
                    ],
                  ),
                ),
                const Divider(),
                
                // Owner Profile Section
                _buildOwnerSection(),
                
                // Occupied info
                _buildOccupiedInfo(isOccupied),
                
                // Contracts section
                _buildContractsSection(),
                
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1 * 255),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Price display
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          property.formattedPrice,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E88E5),
                          ),
                        ),
                        Text(
                          property.pricePeriod == 'monthly'
                              ? '/mois'
                              : property.pricePeriod == 'daily'
                                  ? '/jour'
                                  : '',
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Action buttons
              _buildActionButtons(isOccupied, isAdmin, isOwner, isAgent),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOccupiedInfo(bool isOccupied) {
    if (!isOccupied) return const SizedBox.shrink();
    
    final property = _effectiveProperty;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3 * 255)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock, color: Colors.red[700]),
              const SizedBox(width: 8),
              Text(
                'Propriété Occupée',
                style: TextStyle(
                  color: Colors.red[700],
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (property.occupiedByUserName != null)
            Text(
              'Occupée par: ${property.occupiedByUserName}',
              style: TextStyle(color: Colors.red[600]),
            ),
          if (property.occupiedAt != null)
            Text(
              'Date: ${property.occupiedAt!.day}/${property.occupiedAt!.month}/${property.occupiedAt!.year}',
              style: TextStyle(color: Colors.red[600]),
            ),
          if (property.contractUrl != null)
            TextButton.icon(
              onPressed: () => _viewContract(property.contractUrl!),
              icon: Icon(Icons.description, color: Colors.red[700]),
              label: Text(
                'Voir le contrat',
                style: TextStyle(color: Colors.red[700]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContractsSection() {
    final property = _effectiveProperty;
    return Consumer<ContractProvider>(
      builder: (context, contractProvider, _) {
        final propertyContracts = contractProvider.contracts
            .where((c) => c.propertyId == property.id)
            .toList();
        
        if (propertyContracts.isEmpty) {
          return const SizedBox.shrink();
        }
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Contrats',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...propertyContracts.map((contract) => Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                title: Text('Contrat ${contract.contractNumber}'),
                subtitle: Text('${contract.contractType} - ${contract.status}'),
                trailing: Text('${contract.amount}€'),
              ),
            )),
          ],
        );
      },
    );
  }

  /// Build the owner profile section
  Widget _buildOwnerSection() {
    final property = _effectiveProperty;
    final ownerId = property.ownerId;
    final ownerName = property.ownerName;

    // Don't show if no owner info
    if (ownerId == 0 && (ownerName == null || ownerName.isEmpty)) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person, color: Colors.blue[700]),
              const SizedBox(width: 8),
              Text(
                'Propriétaire',
                style: TextStyle(
                  color: Colors.blue[700],
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.blue[200],
                child: Text(
                  ownerName != null && ownerName.isNotEmpty
                      ? '${ownerName.split(' ')[0][0]}${ownerName.split(' ').length > 1 ? ownerName.split(' ')[1][0] : ''}'
                      : '?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.ownerFirstName != null && property.ownerLastName != null
                          ? '${property.ownerFirstName} ${property.ownerLastName}'
                          : (property.ownerName ?? 'Non spécifié'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Matricule: ${property.ownerMatricule ?? 'Non disponible'}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              // Call Owner Button
              if (property.ownerPhone != null && property.ownerPhone!.isNotEmpty)
                IconButton(
                  onPressed: () => launchUrl(Uri.parse('tel:${property.ownerPhone}')),
                  icon: const Icon(Icons.phone, color: Colors.green),
                  tooltip: 'Appeler le propriétaire',
                ),
              // View Profile Button
              ElevatedButton.icon(
                onPressed: () {
                  // Show owner info in dialog
                  _showOwnerInfoDialog(
                    context, 
                    property.ownerFirstName, 
                    property.ownerLastName, 
                    property.ownerName, 
                    property.ownerMatricule, 
                    property.ownerPhone
                  );
                },
                icon: const Icon(Icons.visibility, size: 16),
                label: const Text('Profil'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isOccupied, bool isAdmin, bool isOwner, bool isAgent) {
    if (isOccupied) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock, color: Colors.red[700]),
            const SizedBox(width: 8),
            Text(
              'Cette propriété est occupée',
              style: TextStyle(
                color: Colors.red[700],
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }
    
    if (widget.showOccupiedButton && (isAdmin || isOwner || isAgent)) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _showOccupiedConfirmationDialog(context),
              icon: const Icon(Icons.home_work, color: Colors.white),
              label: const Text('Marquer comme Occupé'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      );
    }
    
    final isClient = !isAdmin && !isOwner && !isAgent;
    
    return Row(
      children: [
        // Consulter button - opens chat with creator OR trigger occupancy request for client
        Expanded(
          child: ElevatedButton.icon(
            onPressed: (_isLoadingChat || _isLoadingDetails) ? null : () {
              if (isClient) {
                // Si on n'a toujours pas d'ID propriétaire, on retente un fetch avant
                if (_effectiveProperty.ownerId == 0) {
                  _fetchFullDetails().then((_) {
                    if (_effectiveProperty.ownerId != 0) {
                      _showClientOccupancyDialog(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Impossible de récupérer les infos du propriétaire. Veuillez réessayer.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  });
                } else {
                  _showClientOccupancyDialog(context);
                }
              } else {
                _startChatWithCreator(context);
              }
            },
            icon: (_isLoadingChat || _isLoadingDetails)
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.chat, color: Colors.white),
            label: Text(_isLoadingDetails ? 'Chargement...' : (isClient ? 'Occuper la propriété' : 'Consulter')),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }


  Future<void> _startChatWithCreator(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final property = _effectiveProperty;
    
    setState(() => _isLoadingChat = true);

    try {
      // Create or get conversation with creator
      final conversation = await chatProvider.getOrCreateConversation(
        propertyId: property.id,
        agentId: property.agentId,
        clientId: authProvider.user?.id,
      );

      if (mounted) {
        setState(() => _isLoadingChat = false);
        
        // Navigate to chat detail
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailScreen(conversation: conversation),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingChat = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du démarrage du chat: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showOccupiedConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Marquer comme Occupé'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Êtes-vous sûr de vouloir marquer cette propriété comme occupée ?\n\n'
              'Vous devrez télécharger le contrat d\'occupation.',
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(context);
                await _showContractUploadDialog(context);
              },
              icon: const Icon(Icons.upload_file),
              label: const Text('Télécharger le contrat'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  Future<void> _showClientOccupancyDialog(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    XFile? pickedFile;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Demande d\'occupation'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Veuillez télécharger le contrat signé pour finaliser l\'occupation de cette propriété.',
                ),
                const SizedBox(height: 16),
                if (pickedFile != null)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.green),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Fichier: ${pickedFile!.name}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () async {
                    final XFile? file = await picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (file != null) {
                      setState(() {
                        pickedFile = file;
                      });
                    }
                  },
                  icon: const Icon(Icons.file_upload),
                  label: const Text('Choisir un contrat'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              if (_isSubmittingRequest)
                const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator())),
              if (!_isSubmittingRequest)
                ElevatedButton(
                  onPressed: pickedFile == null
                      ? null
                      : () async {
                          // Keep dialog open during submission for better feedback
                          setState(() => _isSubmittingRequest = true);
                          final success = await _processClientOccupancyRequest(context, pickedFile);
                          if (mounted) {
                            setState(() => _isSubmittingRequest = false);
                            if (success) {
                              Navigator.pop(context); // Close dialog on success
                              _showSuccessDialog(context);
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E88E5),
                  ),
                  child: const Text('Envoyer la demande', style: TextStyle(color: Colors.white)),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<bool> _processClientOccupancyRequest(BuildContext context, XFile? contractFile) async {
    final authProvider = context.read<AuthProvider>();
    final requestProvider = context.read<OccupancyRequestProvider>();
    final property = _effectiveProperty;

    try {
      final success = await requestProvider.createOccupancyRequest({
        'property_id': property.id,
        'client_id': authProvider.user?.id ?? 0,
        'agent_id': property.agentId,
        'owner_id': property.ownerId,
        'message': 'Demande d\'occupation soumise par le client.',
        'contract_file': contractFile,
      });

      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(requestProvider.errorMessage ?? 'Erreur lors de la soumission.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return success;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false;
    }
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Félicitations !'),
          ],
        ),
        content: const Text(
          'Votre demande d\'occupation a été envoyée avec succès.\n\n'
          'Un agent va examiner votre dossier et vous contactera prochainement.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Parfait', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _showContractUploadDialog(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    XFile? pickedFile;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Télécharger le contrat'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (pickedFile != null)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.green),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Contrat sélectionné: ${pickedFile!.name}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () async {
                    final XFile? file = await picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (file != null) {
                      setState(() {
                        pickedFile = file;
                      });
                    }
                  },
                  icon: const Icon(Icons.file_upload),
                  label: const Text('Choisir un fichier'),
                ),
                if (pickedFile == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Formats acceptés: PDF, JPG, PNG',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: pickedFile == null
                    ? null
                    : () async {
                        Navigator.pop(context);
                        await _processOccupation(context, pickedFile!.path);
                      },
                child: const Text('Confirmer'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _processOccupation(BuildContext context, String contractPath) async {
    final authProvider = context.read<AuthProvider>();
    final property = _effectiveProperty;

    try {
      // Upload contract using PropertyService directly
      final uploadSuccess = await _propertyService.uploadOccupationContract(
        propertyId: property.id,
        filePath: contractPath,
      );

      if (uploadSuccess && mounted) {
        // Mark property as occupied using PropertyService directly
        final success = await _propertyService.markPropertyAsOccupied(
          propertyId: property.id,
          userId: authProvider.user?.id ?? 0,
        );

        if (mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Propriété marquée comme occupée avec succès!'),
                backgroundColor: Colors.green,
              ),
            );
            // Refresh property data by reloading
            await _propertyService.getPropertyById(property.id);
            if (mounted) {
              // Force rebuild
              setState(() {});
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Erreur lors de la mise à jour'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _viewContract(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Show owner information in a dialog
  void _showOwnerInfoDialog(
    BuildContext context, 
    String? firstName, 
    String? lastName, 
    String? fallbackName,
    String? ownerMatricule, 
    String? ownerPhone
  ) {
    final String displayName = (firstName != null && lastName != null)
        ? '$firstName $lastName'
        : (fallbackName ?? 'Non spécifié');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.person, color: Colors.blue),
            SizedBox(width: 8),
            Text('Profil du Propriétaire'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blue[200],
              child: Text(
                displayName.isNotEmpty ? displayName[0] : '?',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Name
            Text(
              displayName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            // Matricule
            if (ownerMatricule != null && ownerMatricule.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.badge, size: 16, color: Colors.orange),
                    const SizedBox(width: 8),
                    Text(
                      'Matricule: $ownerMatricule',
                      style: const TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Phone
            if (ownerPhone != null && ownerPhone.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.phone, size: 16, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      ownerPhone,
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            const Text(
              'Pour contacter le propriétaire, utilisez le bouton "Consulter" en bas de la page.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}



