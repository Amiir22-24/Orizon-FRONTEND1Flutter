# Résumé Implémentation Frontend Flutter - Validation Automatique

## 🔄 Changements dans le Modèle Property

### Nouveaux champs dans `lib/core/models/property.dart`

```dart
class Property {
  // ... champs existants ...
  
  // NOUVEAUX CHAMPS
  final String rejectionReason;      // Motif du rejet
  final bool wasAutoValidated;       // true = auto-validé
  final int? rejectedByAdminId;
  final DateTime? rejectedAt;
  
  // NOUVELLES PROPRIÉTÉS
  bool get isRejected => status == 'rejected';
  bool get isAutoValidated => wasAutoValidated;
  String? get displayRejectionReason => isRejected ? rejectionReason : null;
}
```

---

## 🔔 Gestion des Notifications

### Nouveaux types dans `lib/core/models/notification.dart`

```dart
class NotificationModel {
  static const String TYPE_NEW_PROPERTY_CREATED = 'new_property_created';
  static const String TYPE_PROPERTY_REJECTED = 'property_rejected';
  
  bool get isNewPropertyCreated => type == TYPE_NEW_PROPERTY_CREATED;
  bool get isPropertyRejected => type == TYPE_PROPERTY_REJECTED;
  
  int? get propertyId {
    if (isNewPropertyCreated || isPropertyRejected) {
      return data?['property_id']?.toInt();
    }
    return null;
  }
  
  String? get rejectionReason {
    if (isPropertyRejected) return data?['rejection_reason'];
    return null;
  }
}
```

---

## 📡 Modifications dans PropertyService

```dart
// lib/core/services/property_service.dart

Future<List<Property>> getProperties({
  String? city,
  String? propertyType,
  String? operationType,
  double? minPrice,
  double? maxPrice,
  bool excludeRejected = true,  // NOUVEAU
  int page = 1,
}) async {
  final params = {
    if (city != null) 'city': city,
    if (propertyType != null) 'property_type': propertyType,
    if (operationType != null) 'operation_type': operationType,
    if (minPrice != null) 'min_price': minPrice,
    if (maxPrice != null) 'max_price': maxPrice,
    if (excludeRejected) 'status': 'validated',  // Clients voient only validées
    'page': page,
  };
  // ...
}
```

---

## 👨‍💼 Écran Admin - Liste Nouvelles Propriétés

```dart
// lib/features/admin/screens/admin_properties_screen.dart

class AdminPropertiesScreen extends StatefulWidget {
  @override
  _AdminPropertiesScreenState createState() => _AdminPropertiesScreenState();
}

class _AdminPropertiesScreenState extends State<AdminPropertiesScreen> {
  List<Property> _newProperties = [];
  List<Property> _rejectedProperties = [];
  
  @override
  void initState() {
    super.initState();
    _loadProperties();
  }
  
  Future<void> _loadProperties() async {
    // Nouvelles propriétés (7 derniers jours)
    final newResponse = await ApiService.get('/admin/properties/new/list', params: {
      'days': 7,
    });
    
    // Propriétés rejetées
    final rejectedResponse = await ApiService.get('/admin/properties/rejected/list');
    
    setState(() {
      _newProperties = _parseProperties(newResponse.data);
      _rejectedProperties = _parseProperties(rejectedResponse.data);
    });
  }
  
  // Dialog pour rejeter une propriété
  Future<void> _showRejectDialog(Property property) async {
    final TextEditingController _reasonController = TextEditingController();
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Rejeter la propriété'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Rejetter "${property.title}" ?'),
            SizedBox(height: 16),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Motif du rejet * (min 10 caractères)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              if (_reasonController.text.length < 10) {
                _showError('Le motif doit contenir au moins 10 caractères');
                return;
              }
              Navigator.pop(context);
              _rejectProperty(property, _reasonController.text);
            },
            child: Text('Rejeter'),
          ),
        ],
      ),
    );
  }
  
  Future<void> _rejectProperty(Property property, String reason) async {
    final response = await ApiService.post(
      '/admin/properties/${property.id}/reject',
      data: {'reason': reason},
    );
    
    if (response.data['success']) {
      _showMessage('Propriété rejetée');
      _loadProperties();
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Gestion des Propriétés'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Nouvelles (${_newProperties.length})'),
              Tab(text: 'Validées'),
              Tab(text: 'Rejetées (${_rejectedProperties.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildNewPropertiesList(),
            _buildValidatedPropertiesList(),
            _buildRejectedPropertiesList(),
          ],
        ),
      ),
    );
  }
  
  Widget _buildNewPropertiesList() {
    if (_newProperties.isEmpty) {
      return Center(child: Text('Aucune nouvelle propriété'));
    }
    
    return ListView.builder(
      itemCount: _newProperties.length,
      itemBuilder: (context, index) {
        final property = _newProperties[index];
        return Card(
          margin: EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              property.mainPhotoUrl.isNotEmpty
                  ? Image.network(property.mainPhotoUrl, height: 150, width: double.infinity, fit: BoxFit.cover)
                  : Container(height: 150, color: Colors.grey[300], child: Icon(Icons.home)),
              Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(property.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(property.formattedPrice, style: TextStyle(fontSize: 14, color: Colors.blue)),
                    Text('${property.city} - ${property.address}'),
                    Row(
                      children: List.generate(property.starRating, (i) => Icon(Icons.star, size: 16, color: Colors.amber)),
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.blue[100], borderRadius: BorderRadius.circular(4)),
                      child: Text('Auto-validé', style: TextStyle(fontSize: 12, color: Colors.blue[700])),
                    ),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton.icon(onPressed: () {}, icon: Icon(Icons.visibility), label: Text('Voir')),
                        SizedBox(width: 8),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          onPressed: () => _showRejectDialog(property),
                          icon: Icon(Icons.cancel),
                          label: Text('Rejeter'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
```

---

## 🏠 Écran Propriétés Owner - Afficher statut

```dart
class OwnerPropertyCard extends StatelessWidget {
  final Property property;
  
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8),
      child: Column(
        children: [
          Stack(
            children: [
              property.mainPhotoUrl.isNotEmpty
                  ? Image.network(property.mainPhotoUrl, height: 180, width: double.infinity, fit: BoxFit.cover)
                  : Container(height: 180, color: Colors.grey[300]),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: property.isRejected ? Colors.red : Colors.green,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    property.isRejected ? 'Rejeté' : 'Validé',
                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(property.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(property.formattedPrice),
                Text('${property.city} - ${property.address}'),
                
                if (property.isRejected && property.rejectionReason != null) ...[
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.red[200]!)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.warning, color: Colors.red, size: 16),
                            SizedBox(width: 4),
                            Text('Motif du rejet:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(property.rejectionReason!, style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## 📱 Écran Détails - Message de rejet

```dart
class PropertyDetailsScreen extends StatelessWidget {
  final Property property;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            // ...
            
            // NOUVEAU: Message si rejeté
            if (property.isRejected && _canShowRejectionMessage())
              _buildRejectionMessage(),
            
            // Informations
            // ...
          ],
        ),
      ),
    );
  }
  
  bool _canShowRejectionMessage() {
    final currentUser = context.read<AuthProvider>().currentUser;
    return currentUser != null && (
      currentUser.isAdmin ||
      property.ownerId == currentUser.id ||
      property.agentId == currentUser.id
    );
  }
  
  Widget _buildRejectionMessage() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cancel, color: Colors.red),
              SizedBox(width: 8),
              Text('Propriété rejetée', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red)),
            ],
          ),
          SizedBox(height: 8),
          Text('Cette propriété a été rejetée par l\'administrateur.', style: TextStyle(color: Colors.red[700])),
          if (property.rejectionReason != null) ...[
            SizedBox(height: 8),
            Text('Motif:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(property.rejectionReason!),
          ],
        ],
      ),
    );
  }
}
```

---

## 🔔 NotificationTile - Gérer nouveaux types

```dart
class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  
  @override
  Widget build(BuildContext context) {
    IconData iconData;
    Color iconColor;
    
    if (notification.isNewPropertyCreated) {
      iconData = Icons.home;
      iconColor = Colors.blue;
    } else if (notification.isPropertyRejected) {
      iconData = Icons.cancel;
      iconColor = Colors.red;
    } else if (notification.type == 'new_message') {
      iconData = Icons.chat;
      iconColor = Colors.green;
    } else {
      iconData = Icons.notifications;
      iconColor = Colors.grey;
    }
    
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: iconColor.withOpacity(0.1),
        child: Icon(iconData, color: iconColor),
      ),
      title: Text(notification.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(notification.message),
          if (notification.isPropertyRejected && notification.rejectionReason != null)
            Text(
              'Motif: ${notification.rejectionReason}',
              style: TextStyle(fontSize: 12, color: Colors.red, fontStyle: FontStyle.italic),
            ),
        ],
      ),
      onTap: () => _handleTap(context),
    );
  }
  
  void _handleTap(BuildContext context) {
    context.read<NotificationProvider>().markAsRead(notification.id);
    
    if (notification.isNewPropertyCreated) {
      final propertyId = notification.propertyId;
      if (propertyId != null) {
        Navigator.pushNamed(context, '/admin/properties/$propertyId');
      }
    } else if (notification.isPropertyRejected) {
      final propertyId = notification.propertyId;
      if (propertyId != null) {
        Navigator.pushNamed(context, '/properties/$propertyId');
      }
    }
  }
}
```

---

## 📋 Résumé des Modifications

| Fichier | Modification |
|---------|-------------|
| `lib/core/models/property.dart` | Ajouter rejectionReason, wasAutoValidated, rejectedAt |
| `lib/core/models/notification.dart` | Ajouter isNewPropertyCreated, isPropertyRejected |
| `lib/core/services/property_service.dart` | Mettre à jour getProperties |
| `lib/features/admin/screens/admin_properties_screen.dart` | Ajouter onglets + reject |
| `lib/features/owner/screens/owner_properties_screen.dart` | Afficher statut + motif |
| `lib/features/property_details/.../property_details_screen.dart` | Message rejet |
| `lib/features/notifications/widgets/notification_tile.dart` | Gérer nouveaux types |

---

## 🔄 Flux UI

```
1. Owner/Agent crée propriété
   └── Message: "Propriété créée et publiée immédiatement!"
   
2. Admin reçoit notification "Nouvelle propriété créée"
   └── Peut voir et vérifier la propriété
   
3. Si Admin rejette:
   └── Entre le motif (obligatoire)
   └── Propriété masquée des clients
   
4. Owner/Agent reçoit notification "Propriété rejetée"
   └── Avec le motif du rejet
   └── Peut voir le détail avec le motif
```


