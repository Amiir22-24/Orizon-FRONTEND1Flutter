// lib/features/property_details/widgets/property_features.dart
import 'package:flutter/material.dart';
import '../../../core/models/property.dart';

class PropertyFeatures extends StatelessWidget {
  final Property property;

  const PropertyFeatures({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    if (property.amenities.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Équipements et services',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: property.amenities.map((amenity) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getAmenityIcon(amenity),
                      size: 16,
                      color: Colors.blue,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _getAmenityLabel(amenity),
                      style: const TextStyle(
                        color: Colors.blue,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          
          // Owner Info
          if (property.ownerName != null) ...[
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Contact du propriétaire',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue,
                child: Text(
                  property.ownerName![0].toUpperCase(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(property.ownerName!),
              subtitle: property.ownerPhone != null
                  ? Text(property.ownerPhone!)
                  : null,
              trailing: IconButton(
                icon: const Icon(Icons.phone, color: Colors.green),
                onPressed: () {
                  // TODO: Launch phone call
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getAmenityIcon(String amenity) {
    switch (amenity.toLowerCase()) {
      case 'wifi':
        return Icons.wifi;
      case 'parking':
        return Icons.local_parking;
      case 'pool':
        return Icons.pool;
      case 'air conditioning':
      case 'ac':
        return Icons.ac_unit;
      case 'furnished':
        return Icons.weekend;
      case 'security':
        return Icons.security;
      case 'garden':
        return Icons.grass;
      case 'gym':
        return Icons.fitness_center;
      case 'balcony':
        return Icons.balcony;
      case 'kitchen':
        return Icons.kitchen;
      default:
        return Icons.check_circle;
    }
  }

  String _getAmenityLabel(String amenity) {
    switch (amenity.toLowerCase()) {
      case 'air conditioning':
        return 'Climatisation';
      case 'ac':
        return 'Climatisation';
      default:
        return amenity;
    }
  }
}



