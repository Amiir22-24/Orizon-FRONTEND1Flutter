import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/agent_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/agent_profile.dart';

class AgentProfileScreen extends StatefulWidget {
  const AgentProfileScreen({super.key});

  @override
  State<AgentProfileScreen> createState() => _AgentProfileScreenState();
}

class _AgentProfileScreenState extends State<AgentProfileScreen> {
  final _commissionController = TextEditingController();
  double _commissionRate = 10.0; // Default 10.00
  final _phoneController = TextEditingController();
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = context.read<AuthProvider>().user;
    if (user?.agentProfile != null) {
      final profile = user!.agentProfile!;
      setState(() {
        _commissionRate = profile.commissionRate;
        _commissionController.text = profile.commissionRate.toStringAsFixed(2);
        _phoneController.text = user.phone ?? '';
      });
    }
  }

  Future<void> _updateProfile() async {
    setState(() => _isUpdating = true);
    try {
      final agentProvider = context.read<AgentProvider>();
      final result = await agentProvider.updateProfile({
        'commission_rate': double.parse(_commissionController.text),
        if (_phoneController.text.isNotEmpty) 'phone': _phoneController.text,
      });
      
      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour avec succès')),
        );
        // Refresh auth user
        context.read<AuthProvider>().refreshUser();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Erreur mise à jour')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final profile = user?.agentProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil Agent'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Matricule Card (Read-only)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.badge, color: Theme.of(context).primaryColor, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Matricule Agent', style: TextStyle(fontWeight: FontWeight.w500)),
                          Text(
                            profile?.registrationNumber ?? 'Non défini',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Status Card (Read-only)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.verified_user, 
                        color: profile?.validationStatus == 'validated' 
                            ? Colors.green : Colors.orange, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Statut Validation', style: TextStyle(fontWeight: FontWeight.w500)),
                          Text(
                            profile?.validationStatus?.toUpperCase() ?? 'PENDING',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: profile?.validationStatus == 'validated' 
                                  ? Colors.green : Colors.orange,
                              fontSize: 16,
                            ),
                          ),
                          if (profile?.validationNotes != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                profile!.validationNotes!,
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text('Paramètres Modifiables', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // Commission Rate Slider
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.percent, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Taux de Commission (%)', style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Slider(
                      value: _commissionRate,
                      min: 0,
                      max: 50,
                      divisions: 50,
                      label: '${_commissionRate.toStringAsFixed(1)}%',
                      onChanged: (value) {
                        setState(() {
                          _commissionRate = value;
                          _commissionController.text = value.toStringAsFixed(2);
                        });
                      },
                    ),
                    TextField(
                      controller: _commissionController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        prefixText: '  ',
                        prefixIcon: Icon(Icons.percent),
                        labelText: 'Taux (%)',
                        suffixText: '%',
                      ),
                      onChanged: (value) {
                        final parsed = double.tryParse(value) ?? _commissionRate;
                        if (parsed >= 0 && parsed <= 50) {
                          setState(() => _commissionRate = parsed);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Phone
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.phone),
                        SizedBox(width: 8),
                        Text('Téléphone', style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.phone),
                        labelText: 'Numéro de téléphone',
                        hintText: '+228 XX XX XX XX',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Update Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isUpdating ? null : _updateProfile,
                icon: _isUpdating 
                    ? const SizedBox(
                        width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.save),
                label: Text(_isUpdating ? 'Mise à jour...' : 'Mettre à jour le profil'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
