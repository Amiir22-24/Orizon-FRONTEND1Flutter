// lib/features/agent/screens/agent_territories_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/agent_provider.dart';
import '../../../core/models/territory.dart';

class AgentTerritoriesScreen extends StatefulWidget {
  const AgentTerritoriesScreen({super.key});

  @override
  State<AgentTerritoriesScreen> createState() => _AgentTerritoriesScreenState();
}

class _AgentTerritoriesScreenState extends State<AgentTerritoriesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AgentProvider>().fetchTerritories();
    });
  }

  @override
  Widget build(BuildContext context) {
    final agentProvider = context.watch<AgentProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Territoires'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              agentProvider.fetchTerritories();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddTerritoryDialog(context);
        },
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: agentProvider.isLoading && agentProvider.territories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => agentProvider.fetchTerritories(),
              child: agentProvider.territories.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 64,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Aucun territoire',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Aucun territoire ne vous a été assigné',
                            style: TextStyle(color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () {
                              _showAddTerritoryDialog(context);
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Ajouter un territoire'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: agentProvider.territories.length,
                      itemBuilder: (context, index) {
                        final territory = agentProvider.territories[index];
                        return TerritoryCard(
                          territory: territory,
                          onDelete: () => _confirmDelete(territory),
                        );
                      },
                    ),
            ),
    );
  }

  void _showAddTerritoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddTerritoryDialog(),
    );
  }

  void _confirmDelete(Territory territory) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer "${territory.name}" ?\n\nCette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteTerritory(territory.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _deleteTerritory(int territoryId) async {
    final agentProvider = context.read<AgentProvider>();
    final success = await agentProvider.deleteTerritory(territoryId);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Territoire supprimé avec succès')),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            agentProvider.errorMessage ?? 'Erreur lors de la suppression',
          ),
        ),
      );
    }
  }
}

class TerritoryCard extends StatelessWidget {
  final Territory territory;
  final VoidCallback onDelete;

  const TerritoryCard({
    super.key,
    required this.territory,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.purple.withValues(alpha: 0.1 * 255),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.purple,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        territory.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (territory.neighborhood != null &&
                          territory.neighborhood!.isNotEmpty)
                        Text(
                          territory.neighborhood!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.grey),
                  onSelected: (value) {
                    if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text('Supprimer'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_city, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  territory.city,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.map, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  territory.region,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: territory.isActive
                        ? Colors.green.withValues(alpha: 0.1 * 255)
                        : Colors.grey.withValues(alpha: 0.1 * 255),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        territory.isActive
                            ? Icons.check_circle
                            : Icons.cancel,
                        size: 12,
                        color: territory.isActive ? Colors.green : Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        territory.isActive ? 'Actif' : 'Inactif',
                        style: TextStyle(
                          fontSize: 11,
                          color:
                              territory.isActive ? Colors.green : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(Icons.home_work, size: 16, color: Colors.purple),
                    const SizedBox(width: 4),
                    Text(
                      '${territory.propertyCount} propriétés',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.purple,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AddTerritoryDialog extends StatefulWidget {
  const AddTerritoryDialog({super.key});

  @override
  State<AddTerritoryDialog> createState() => _AddTerritoryDialogState();
}

class _AddTerritoryDialogState extends State<AddTerritoryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _neighborhoodController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedRegion;
  bool _isLoading = false;

  final List<String> _regions = [
    'Maritime',
    'Plateaux',
    'Centrale',
    'Kara',
    'Savanes',
  ];

  final Map<String, List<String>> _citiesByRegion = {
    'Maritime': ['Lomé', 'Aného', 'Tabligbo', 'Vogan', 'Notsè', 'Kpalimé'],
    'Plateaux': ['Atakpamé', 'Kpalimé', 'Badou', 'Notsè', 'Aképé'],
    'Centrale': ['Sokodé', 'Bassar', 'Tchamba', 'Sotouboua'],
    'Kara': ['Kara', 'Niamtougou', 'Bouna'],
    'Savanes': ['Dapaong', 'Cinkassé', 'Mandouri', 'Kouma-Konda'],
  };

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _neighborhoodController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final availableCities = _selectedRegion != null
        ? _citiesByRegion[_selectedRegion!] ?? []
        : [];

    return AlertDialog(
      title: const Text('Ajouter un Territoire'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Nom du territoire
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du territoire *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.label),
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              const SizedBox(height: 16),

              // Région
              DropdownButtonFormField<String>(
                value: _selectedRegion,
                decoration: const InputDecoration(
                  labelText: 'Région *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.map),
                ),
                items: _regions.map((region) {
                  return DropdownMenuItem(
                    value: region,
                    child: Text(region),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRegion = value;
                    _cityController.clear();
                  });
                },
                validator: (value) =>
                    value == null ? 'Sélectionnez une région' : null,
              ),
              const SizedBox(height: 16),

              // Ville
              DropdownButtonFormField<String>(
                value: _cityController.text.isEmpty ? null : _cityController.text,
                decoration: const InputDecoration(
                  labelText: 'Ville *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_city),
                ),
                items: availableCities.map((city) {
                  return DropdownMenuItem<String>(
                    value: city,
                    child: Text(city),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _cityController.text = value ?? '';
                  });
                },
                validator: (value) =>
                    value == null || value.isEmpty ? 'Sélectionnez une ville' : null,
              ),
              const SizedBox(height: 16),

              // Quartier
              TextFormField(
                controller: _neighborhoodController,
                decoration: const InputDecoration(
                  labelText: 'Quartier (optionnel)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.home_work),
                ),
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description (optionnel)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submitForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Ajouter'),
        ),
      ],
    );
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final data = {
      'name': _nameController.text,
      'city': _cityController.text,
      'region': _selectedRegion,
      if (_neighborhoodController.text.isNotEmpty)
        'neighborhood': _neighborhoodController.text,
      if (_descriptionController.text.isNotEmpty)
        'description': _descriptionController.text,
      'is_active': true,
    };

    final agentProvider = context.read<AgentProvider>();
    final success = await agentProvider.addTerritory(data);

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Territoire ajouté avec succès')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              agentProvider.errorMessage ?? 'Erreur lors de l\'ajout',
            ),
          ),
        );
      }
    }
  }
}



