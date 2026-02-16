// lib/features/owner/screens/owner_agents_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/owner_provider.dart';
import '../../../core/models/agent_profile.dart';
import '../../../core/models/property.dart';
import '../../property_details/screens/property_details_screen.dart';

class OwnerAgentsScreen extends StatefulWidget {
  const OwnerAgentsScreen({super.key});

  @override
  State<OwnerAgentsScreen> createState() => _OwnerAgentsScreenState();
}

class _OwnerAgentsScreenState extends State<OwnerAgentsScreen> {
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
    final agents = _getUniqueAgents(ownerProvider.ownerProperties);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Agents'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildStatChip(
                  icon: Icons.people,
                  label: 'Agents',
                  value: agents.length.toString(),
                  color: Colors.blue,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  icon: Icons.home_work,
                  label: 'Propriétés',
                  value: ownerProvider.ownerProperties.length.toString(),
                  color: Colors.green,
                ),
              ],
            ),
          ),
          Expanded(
            child: _buildAgentsList(ownerProvider, agents),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1 * 255),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3 * 255)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Text('$value ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 14, color: color.withValues(alpha: 0.8 * 255))),
        ],
      ),
    );
  }

  List<AgentProfile> _getUniqueAgents(List<Property> properties) {
    final uniqueAgents = <AgentProfile>{};
    for (final property in properties) {
      if (property.agentId != null) {
        uniqueAgents.add(AgentProfile(
          id: property.agentId!,
          registrationNumber: 'AGT-${property.agentId}',
          validationStatus: 'validated',
          commissionRate: 75.0,
          territories: [],
        ));
      }
    }
    return uniqueAgents.toList();
  }

  Widget _buildAgentsList(OwnerProvider ownerProvider, List<AgentProfile> agents) {
    if (ownerProvider.isLoading && ownerProvider.ownerProperties.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (agents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Aucun agent n\'a créé de propriété pour vous', 
              style: TextStyle(fontSize: 16, color: Colors.grey), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Text('Vos propriétés apparaîtront ici', 
              style: TextStyle(fontSize: 14, color: Colors.grey), textAlign: TextAlign.center),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: agents.length,
        itemBuilder: (context, index) {
          final agent = agents[index];
          final agentProperties = ownerProvider.ownerProperties
              .where((p) => p.agentId == agent.id)
              .toList();
          
          return AgentCard(
            agent: agent,
            propertiesCount: agentProperties.length,
            properties: agentProperties,
          );
        },
      ),
    );
  }
}

class AgentCard extends StatelessWidget {
  final AgentProfile agent;
  final int propertiesCount;
  final List<Property> properties;

  const AgentCard({
    super.key,
    required this.agent,
    required this.propertiesCount,
    required this.properties,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _showAgentDetails(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1 * 255),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: Text(
                    _getInitials(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Agent ${agent.registrationNumber}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1 * 255),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.home_work, size: 14, color: Colors.green),
                          const SizedBox(width: 4),
                          Text('$propertiesCount propriétés', style: const TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  String _getInitials() {
    return 'A${agent.id}';
  }

  void _showAgentDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(margin: const EdgeInsets.symmetric(vertical: 12), width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            Container(padding: const EdgeInsets.all(16), child: Row(children: [
              Container(width: 70, height: 70, decoration: BoxDecoration(color: Theme.of(context).primaryColor.withValues(alpha: 0.1 * 255), borderRadius: BorderRadius.circular(35)),
                child: Center(child: Text(_getInitials(), style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)))),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Agent ${agent.registrationNumber}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('ID: ${agent.id}', style: const TextStyle(fontSize: 13, color: Colors.grey)),
              ])),
            ])),
            const Divider(),
            Padding(padding: const EdgeInsets.all(16), child: Row(children: [
              const Icon(Icons.home_work, color: Colors.green),
              const SizedBox(width: 8),
              Text('${properties.length} propriété(s) créée(s) pour vous', style: const TextStyle(fontWeight: FontWeight.bold)),
            ])),
            ...properties.map((property) => ListTile(
              leading: Container(width: 50, height: 50, decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.grey[200]),
                child: property.mainPhotoUrl.isNotEmpty
                    ? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(property.mainPhotoUrl, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.home, color: Colors.grey)))
                    : const Icon(Icons.home, color: Colors.grey)),
              title: Text(property.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${property.city} - ${property.price.toStringAsFixed(0)} XOF', style: const TextStyle(fontSize: 12)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => PropertyDetailsScreen(property: property)));
              },
            )),
            const SizedBox(height: 24),
          ]),
        ),
      ),
    );
  }
}
