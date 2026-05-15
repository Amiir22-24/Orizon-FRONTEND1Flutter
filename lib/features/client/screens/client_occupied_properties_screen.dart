// lib/features/client/screens/client_occupied_properties_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/contract_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/property_provider.dart';
import '../../property_details/screens/property_details_screen.dart';
import '../widgets/client_property_card.dart';
import '../../../core/models/property.dart';

class ClientOccupiedPropertiesScreen extends StatefulWidget {
  const ClientOccupiedPropertiesScreen({super.key});

  @override
  State<ClientOccupiedPropertiesScreen> createState() => _ClientOccupiedPropertiesScreenState();
}

class _ClientOccupiedPropertiesScreenState extends State<ClientOccupiedPropertiesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadContracts();
    });
  }

  Future<void> _loadContracts() async {
    await context.read<ContractProvider>().fetchContracts(status: 'active');
  }

  @override
  Widget build(BuildContext context) {
    final contractProvider = context.watch<ContractProvider>();
    final authProvider = context.watch<AuthProvider>();
    
    // Filter properties for the current client
    final activeContracts = contractProvider.contracts.where(
      (c) => c.tenantBuyerId == authProvider.user?.id && c.status == 'active'
    ).toList();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadContracts,
        child: activeContracts.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: activeContracts.length,
                itemBuilder: (context, index) {
                  final contract = activeContracts[index];
                  final propertyProvider = context.read<PropertyProvider>();

                  return FutureBuilder<Property?>(
                    future: propertyProvider.getPropertyById(contract.propertyId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Card(
                          margin: EdgeInsets.only(bottom: 16),
                          child: SizedBox(
                            height: 120,
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        );
                      }

                      Property? property = snapshot.data;
                      
                      // Fallback placeholder if property fetch fails
                      property ??= Property(
                        id: contract.propertyId,
                        title: 'Propriété occupée #${contract.contractNumber}',
                        city: 'N/A',
                        region: 'N/A',
                        description: '',
                        catalogType: 'residential',
                        propertyType: 'apartment',
                        operationType: 'rent',
                        price: contract.amount,
                        currency: 'FCFA',
                        condition: 'good',
                        address: 'N/A',
                        latitude: 0.0,
                        longitude: 0.0,
                        starRating: 0,
                        mainPhotoUrl: '',
                        photos: [],
                        amenities: [],
                        ownerId: 0,
                        ownerMatricule: null,
                        isAvailable: false,
                        status: 'occupied',
                      );

                      return ClientPropertyCard(
                        property: property,
                        isFavorite: false,
                        onFavoriteToggle: () {}, 
                        onChat: () => Navigator.pushNamed(
                          context, 
                          '/client/occupancy/detail',
                          arguments: {'contract': contract},
                        ),
                        onViewOwner: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Propriétaire non disponible pour propriétés occupées')),
                          );
                        },
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PropertyDetailsScreen(property: property!),
                          ),
                        ),
                      );
                    },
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
          Icon(Icons.home_work_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'Aucune propriété occupée',
            style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Vos propriétés validées apparaîtront ici.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
