import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/owner_provider.dart';
import '../../../core/providers/occupancy_request_provider.dart';
import '../../../core/models/property.dart';

// VERIFIE CES IMPORTS selon ton projet :
// import '../../widgets/pending_request_card.dart'; 
// import '../../widgets/contract_card.dart';

class OwnerOccupantsScreen extends StatefulWidget {
  const OwnerOccupantsScreen({super.key});

  @override
  State<OwnerOccupantsScreen> createState() => _OwnerOccupantsScreenState();
}

class _OwnerOccupantsScreenState extends State<OwnerOccupantsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAllData());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    if (!mounted) return;
    final authProvider = context.read<AuthProvider>();
    final ownerProvider = context.read<OwnerProvider>();
    final requestProvider = context.read<OccupancyRequestProvider>();
    await Future.wait([
      ownerProvider.fetchOwnerProperties(),
      requestProvider.fetchPendingRequests(
        ownerId: authProvider.user?.id ?? 0,
      ),
      requestProvider.fetchOwnerContracts(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final ownerProvider = context.watch<OwnerProvider>();
    final requestProvider = context.watch<OccupancyRequestProvider>();
    final occupiedProperties = ownerProvider.ownerProperties.where((p) => p.isOccupied).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Occupants & Demandes'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.pending_actions), text: 'Demandes'),
            Tab(icon: Icon(Icons.people), text: 'Occupants'),
            Tab(icon: Icon(Icons.description), text: 'Contrats'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPendingRequests(requestProvider),
          _buildActiveOccupants(ownerProvider, occupiedProperties),
          _buildContracts(requestProvider),
        ],
      ),
    );
  }

  // MÉTHODES DE BUILD (Maintenant bien à l'intérieur de la classe)
  Widget _buildPendingRequests(OccupancyRequestProvider provider) {
    if (provider.isLoading) return const Center(child: CircularProgressIndicator());
    final pending = provider.pendingRequests; 

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView.builder(
        itemCount: pending.length,
        itemBuilder: (context, index) {
          // Si PendingRequestCard n'est pas trouvé, crée un widget temporaire ici
          return ListTile(title: Text("Demande #${pending[index].id}"));
        },
      ),
    );
  }

  Widget _buildActiveOccupants(OwnerProvider provider, List<Property> properties) {
    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView.builder(
        itemCount: properties.length,
        itemBuilder: (context, index) => OccupantCard(property: properties[index]),
      ),
    );
  }

  Widget _buildContracts(OccupancyRequestProvider provider) {
    final contracts = provider.ownerContracts;
    return ListView.builder(
      itemCount: contracts.length,
      itemBuilder: (context, index) => ListTile(title: Text("Contrat ${contracts[index].id}")),
    );
  }
}

// Widget OccupantCard déplacé en dehors car c'est un Stateless à part
class OccupantCard extends StatelessWidget {
  final Property property;
  const OccupantCard({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(property.title[0])),
        title: Text(property.title),
        subtitle: Text(property.city ?? ''),
      ),
    );
  }
}