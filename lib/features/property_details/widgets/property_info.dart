// lib/features/property_details/widgets/property_info.dart
import 'package:flutter/material.dart';
import '../../../core/models/property.dart';
import 'property_rating_display.dart';

class PropertyInfo extends StatelessWidget {
  final Property property;
  final VoidCallback? onOwnerPressed;
  final VoidCallback? onAgentPressed;
  final bool showOwnerContact;

  const PropertyInfo({
    super.key, 
    required this.property,
    this.onOwnerPressed,
    this.onAgentPressed,
    this.showOwnerContact = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type and Operation badges
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  property.typeDisplay,
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  property.operationDisplay,
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Title
          Text(
            property.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          
          // Location
          Row(
            children: [
              const Icon(Icons.location_on, size: 20, color: Colors.grey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${property.address}, ${property.city}, ${property.region}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Rating Display
          PropertyRatingDisplay(
            rating: property.starRating > 0 ? property.starRating : 3,
            showLabel: true,
            size: 20,
          ),
          const SizedBox(height: 16),
          
          // Property details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildDetailItem(Icons.bed, '${property.bedrooms ?? 0} Lits'),
              _buildDetailItem(Icons.bathtub, '${property.bathrooms ?? 0} SdB'),
              _buildDetailItem(Icons.square_foot, '${property.surfaceArea?.toStringAsFixed(0) ?? '0'} m²'),
            ],
          ),
          const SizedBox(height: 16),
          
          // Owner Info Card
          if (property.ownerName != null || property.ownerMatricule != null)
            _buildOwnerInfoCard(context),
            
          const SizedBox(height: 16),
          
          // Description
          const Text(
            'Description',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            property.description,
            style: TextStyle(
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerInfoCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informations',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          
          // Owner info
          if (property.ownerName != null) ...[
            Row(
              children: [
                const Icon(Icons.person, size: 18, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    property.ownerName!,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                TextButton(
                  onPressed: onOwnerPressed,
                  child: const Text(
                    'Voir le profil',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
          
          // Owner matricule
          if (property.ownerMatricule != null) ...[
            Row(
              children: [
                const Icon(Icons.badge, size: 18, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Matricule: ${property.ownerMatricule}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ],
          
          // Owner phone (Hidden for clients)
          if (property.ownerPhone != null && showOwnerContact) ...[
            Row(
              children: [
                const Icon(Icons.phone, size: 18, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  property.ownerPhone!,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ],
          
          // Agent info
          if (property.agentName != null) ...[
            const Divider(height: 16),
            Row(
              children: [
                const Icon(Icons.work, size: 18, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Agent: ${property.agentName}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                if (onAgentPressed != null)
                  TextButton(
                    onPressed: onAgentPressed,
                    child: const Text(
                      'Voir le profil',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Colors.blue),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
