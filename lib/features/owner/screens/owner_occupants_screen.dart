// lib/features/owner/screens/owner_occupants_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/owner_provider.dart';
import '../../../core/models/property.dart';
import '../../property_details/screens/property_details_screen.dart';

class OwnerOccupantsScreen extends StatefulWidget {
  const OwnerOccupantsScreen({super.key});

  @override
  State<OwnerOccupantsScreen> createState() => _OwnerOccupantsScreenState();
}

class _OwnerOccupantsScreenState extends State<OwnerOccupantsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final ownerProvider = context.read<OwnerProvider>();
    await ownerProvider.fetchOwnerProperties();
  }

  @override
  Widget build(BuildContext context) {
    final ownerProvider = context.watch<OwnerProvider>();
    
    // Get occupied properties
    final occupiedProperties = ownerProvider.ownerProperties.where((p) => p.isOccupied).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Occupants'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildStatChip(icon: Icons.people, label: 'Occupants', value: occupiedProperties.length.toString(), color: Colors.orange),
                const SizedBox(width: 12),
                _buildStatChip(icon: Icons.home, label: 'Occupées', value: occupiedProperties.length.toString(), color: Colors.green),
              ],
            ),
          ),
          Expanded(child: _buildOccupantsList(ownerProvider, occupiedProperties)),
        ],
      ),
    );
  }

  Widget _buildStatChip({required IconData icon, required String label, required String value, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1 * 255), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: 0.3 * 255))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Text('$value ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 14, color: color.withValues(alpha: 0.8 * 255))),
      ]),
    );
  }

  Widget _buildOccupantsList(OwnerProvider ownerProvider, List<Property> properties) {
    if (ownerProvider.isLoading && ownerProvider.ownerProperties.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (properties.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.person_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Aucune propriété occupée', style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 8),
          const Text('Vos occupants apparaîtront ici', style: TextStyle(fontSize: 14, color: Colors.grey)),
        ]),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: properties.length,
        itemBuilder: (context, index) {
          final property = properties[index];
          return OccupantCard(property: property);
        },
      ),
    );
  }
}

class OccupantCard extends StatelessWidget {
  final Property property;

  const OccupantCard({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => PropertyDetailsScreen(property: property)));
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(width: 50, height: 50, decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1 * 255), borderRadius: BorderRadius.circular(25)),
                  child: Center(child: Text(_getInitials(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange)))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(property.occupiedByUserName ?? 'Occupant', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1 * 255), borderRadius: BorderRadius.circular(12)),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.check_circle, size: 12, color: Colors.green),
                      SizedBox(width: 4),
                      Text('Actif', style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                    ]),
                  ),
                ])),
              ]),
              const Divider(height: 16),
              Row(children: [
                const Icon(Icons.home, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(child: Text(property.title, style: const TextStyle(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ]),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.location_on, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text('${property.city}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ]),
              const SizedBox(height: 8),
              Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.08 * 255), borderRadius: BorderRadius.circular(8)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Loyer mensuel', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  Text('${property.price.toStringAsFixed(0)} XOF', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green)),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getInitials() {
    final name = property.occupiedByUserName ?? 'Occupant';
    final parts = name.split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, 2).toUpperCase();
  }
}
