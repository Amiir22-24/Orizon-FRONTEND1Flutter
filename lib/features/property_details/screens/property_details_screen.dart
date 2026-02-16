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

  // Get effective property (with fallback to empty property if null)
  Property get _effectiveProperty => widget.property ?? Property(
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContractProvider>().fetchContracts();
    });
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
                PropertyInfo(property: property),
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
                      ownerName ?? 'Non spécifié',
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
              // View Profile Button
              ElevatedButton.icon(
                onPressed: () {
                  // Show owner info in dialog
                  _showOwnerInfoDialog(context, ownerName, property.ownerMatricule);
                },
                icon: const Icon(Icons.visibility, size: 16),
                label: const Text('Voir le profil'),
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
    
    return Row(
      children: [
        // Consulter button - opens chat with creator
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isLoadingChat ? null : () => _startChatWithCreator(context),
            icon: _isLoadingChat
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.chat, color: Colors.white),
            label: const Text('Consulter'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // WhatsApp button
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _openWhatsApp(context),
            icon: const Icon(Icons.chat_bubble, color: Colors.white),
            label: const Text('WhatsApp'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  void _openWhatsApp(BuildContext context) async {
    final property = _effectiveProperty;
    const phoneNumber = '22897289645';
    final message = 'Bonjour, je suis intéressé par cette propriété: ${property.title}';
    final Uri whatsappUri = Uri.parse(
      'https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}'
    );

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Impossible d\'ouvrir WhatsApp'),
              backgroundColor: Colors.red,
            ),
          );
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

  Future<void> _showContractUploadDialog(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    XFile? pickedFile;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Télécharger le contrat'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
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
                    pickedFile = await picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (pickedFile != null) {
                      setState(() {});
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
            );
          },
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
  void _showOwnerInfoDialog(BuildContext context, String? ownerName, String? ownerMatricule) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.person, color: Colors.blue),
            const SizedBox(width: 8),
            const Text('Profil du Propriétaire'),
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
                ownerName != null && ownerName.isNotEmpty
                    ? '${ownerName.split(' ')[0][0]}${ownerName.split(' ').length > 1 ? ownerName.split(' ')[1][0] : ''}'
                    : '?',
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
              ownerName ?? 'Non spécifié',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            // Matricule
            if (ownerMatricule != null && ownerMatricule.isNotEmpty)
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



