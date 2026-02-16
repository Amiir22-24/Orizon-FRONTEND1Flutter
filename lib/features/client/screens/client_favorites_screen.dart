// lib/features/client/screens/client_favorites_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/property.dart';
import '../../property_details/screens/property_details_screen.dart';
import '../../chat/screens/chat_detail_screen.dart';
import 'client_owner_profile_screen.dart';

class ClientFavoritesScreen extends StatefulWidget {
  const ClientFavoritesScreen({super.key});

  @override
  State<ClientFavoritesScreen> createState() => _ClientFavoritesScreenState();
}

class _ClientFavoritesScreenState extends State<ClientFavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PropertyProvider>().fetchFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    final propertyProvider = context.watch<PropertyProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Favoris'),
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
        actions: [
          if (propertyProvider.favorites.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => propertyProvider.fetchFavorites(),
              tooltip: 'Actualiser',
            ),
        ],
      ),
      body: propertyProvider.isLoading && propertyProvider.favorites.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : propertyProvider.favorites.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: () async => propertyProvider.fetchFavorites(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: propertyProvider.favorites.length,
                    itemBuilder: (context, index) {
                      final property = propertyProvider.favorites[index];
                      return _buildFavoriteCard(
                        property,
                        propertyProvider,
                        authProvider,
                      );
                    },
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
            Icons.favorite_border,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucun favori',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Ajoutez des propriétés à vos favoris en appuyant sur le cœur sur une propriété',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.search),
            label: const Text('Voir les propriétés'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteCard(
    Property property,
    PropertyProvider propertyProvider,
    AuthProvider authProvider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image avec overlay
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: CachedNetworkImage(
                  imageUrl: property.mainPhotoUrl,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 200,
                    color: Colors.grey[300],
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 200,
                    color: Colors.grey[300],
                    child: const Icon(Icons.broken_image, size: 48),
                  ),
                ),
              ),
              // Badge disponibilité
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: property.isOccupied
                        ? Colors.orange[800]
                        : Colors.green[700],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        property.isOccupied
                            ? Icons.close
                            : Icons.check_circle,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        property.isOccupied ? 'Occupée' : 'Disponible',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bouton supprimer favori
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9 * 255),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2 * 255),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    onPressed: () async {
                      await propertyProvider.removeFromFavorites(property.id);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${property.title} retiré des favoris'),
                            action: SnackBarAction(
                              label: 'Annuler',
                              onPressed: () async {
                                await propertyProvider.addToFavorites(property.id);
                              },
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          // Contenu
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre
                Text(
                  property.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                // Localisation
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${property.city}, ${property.region}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Prix
                Text(
                  property.formattedPrice,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E88E5),
                  ),
                ),
                const SizedBox(height: 16),
                // Structures/équipements
                if (property.amenities.isNotEmpty)
                  SizedBox(
                    height: 32,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: property.amenities.take(5).length,
                      itemBuilder: (context, index) {
                        final amenity = property.amenities.elementAt(index);
                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_getAmenityIcon(amenity), size: 14, color: Colors.grey[700]),
                              const SizedBox(width: 4),
                              Text(
                                amenity,
                                style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                // Boutons d'action
                Row(
                  children: [
                    // Bouton discuter
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _startChatWithAgent(property, authProvider),
                        icon: const Icon(Icons.chat, size: 18),
                        label: const Text('Discuter'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7E57C2),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Bouton propriétaire
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _viewOwnerProfile(property),
                        icon: const Icon(Icons.person, size: 18),
                        label: const Text('Propriétaire'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1E88E5),
                          side: const BorderSide(color: Color(0xFF1E88E5)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                // Owner matricule
                if (property.ownerMatricule != null && property.ownerMatricule!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.badge, size: 12, color: Colors.orange),
                          const SizedBox(width: 4),
                          Text(
                            'Prop: ${property.ownerMatricule}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Navigate to owner profile screen
  void _viewOwnerProfile(Property property) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClientOwnerProfileScreen(property: property),
      ),
    );
  }

  void _viewProperty(Property property) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PropertyDetailsScreen(property: property),
      ),
    );
  }

  Future<void> _startChatWithAgent(
    Property property,
    AuthProvider authProvider,
  ) async {
    final chatProvider = context.read<ChatProvider>();

    try {
      // Créer ou récupérer une conversation avec l'agent
      final conversation = await chatProvider.startConversation(
        propertyId: property.id,
        clientId: authProvider.user?.id,
        initialMessage: 'Bonjour, je suis intéressé(e) par cette propriété: ${property.title}',
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailScreen(
              conversation: conversation,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  IconData _getAmenityIcon(String amenity) {
    switch (amenity.toLowerCase()) {
      case 'wifi':
        return Icons.wifi;
      case 'parking':
        return Icons.local_parking;
      case 'climatisation':
        return Icons.ac_unit;
      case 'piscine':
        return Icons.pool;
      case 'cuisine':
        return Icons.kitchen;
      case 'machine à laver':
        return Icons.local_laundry_service;
      case 'télévision':
        return Icons.tv;
      case 'sécurité':
        return Icons.security;
      case 'balcon':
        return Icons.balcony;
      case 'terrasse':
        return Icons.deck; // Icône valide pour terrasse
      case 'jardin':
        return Icons.yard;
      case 'meublé':
        return Icons.weekend;
      default:
        return Icons.check_circle;
    }
  }
}

