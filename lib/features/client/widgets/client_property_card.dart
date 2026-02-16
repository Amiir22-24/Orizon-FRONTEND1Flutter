// lib/features/client/widgets/client_property_card.dart
//
// Property card widget for client section
// Features:
// - Property image
// - Title, location, price
// - Favorite heart icon
// - Chat with agent button
// - View owner profile button
// - Amenities chips
// - Star rating

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/models/property.dart';

class ClientPropertyCard extends StatelessWidget {
  final Property property;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onChat;
  final VoidCallback onViewOwner;
  final VoidCallback onTap;

  const ClientPropertyCard({
    super.key,
    required this.property,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onChat,
    required this.onViewOwner,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section
            _buildImageSection(),
            
            // Content section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and price
                  _buildTitleAndPrice(),
                  const SizedBox(height: 8),
                  
                  // Location
                  _buildLocation(),
                  const SizedBox(height: 12),
                  
                  // Amenities
                  if (property.amenities.isNotEmpty)
                    _buildAmenities(),
                  
                  const SizedBox(height: 16),
                  
                  // Action buttons
                  _buildActionButtons(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Stack(
      children: [
        // Property image
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: CachedNetworkImage(
            imageUrl: property.mainPhotoUrl,
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              height: 180,
              color: Colors.grey[300],
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              height: 180,
              color: Colors.grey[300],
              child: const Icon(Icons.broken_image, size: 48),
            ),
          ),
        ),
        
        // Favorite button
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
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : Colors.grey[600],
              ),
              onPressed: onFavoriteToggle,
            ),
          ),
        ),
        
        // Property type badge
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1E88E5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              property.typeDisplay,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        
        // Star rating
        Positioned(
          bottom: 12,
          left: 12,
          child: _buildStarRating(),
        ),
      ],
    );
  }

  Widget _buildTitleAndPrice() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            property.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildLocation() {
    return Row(
      children: [
        const Icon(Icons.location_on, size: 14, color: Colors.grey),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            '${property.city}, ${property.region}',
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildAmenities() {
    return SizedBox(
      height: 28,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: property.amenities.take(4).length,
        itemBuilder: (context, index) {
          final amenity = property.amenities.elementAt(index);
          return Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_getAmenityIcon(amenity), size: 12, color: Colors.grey[700]),
                const SizedBox(width: 4),
                Text(
                  amenity,
                  style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStarRating() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.amber,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (index) {
          return Icon(
            index < property.starRating ? Icons.star : Icons.star_border,
            size: 12,
            color: Colors.white,
          );
        }),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // First row: Action buttons
        Row(
          children: [
            // Chat with agent button
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onChat,
                icon: const Icon(Icons.chat, size: 18),
                label: const Text('Discuter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7E57C2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // View owner profile button
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onViewOwner,
                icon: const Icon(Icons.person, size: 18),
                label: const Text('Propriétaire'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1E88E5),
                  side: const BorderSide(color: Color(0xFF1E88E5)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Second row: Owner matricule and price
        Row(
          children: [
            // Owner matricule
            if (property.ownerMatricule != null && property.ownerMatricule!.isNotEmpty)
              Container(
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
            const Spacer(),
            // Price
            Text(
              property.formattedPrice,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ],
    );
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
        return Icons.deck;
      case 'jardin':
        return Icons.yard;
      case 'meublé':
        return Icons.weekend;
      default:
        return Icons.check_circle;
    }
  }
}

