# 📋 PLAN D'IMPLÉMENTATION - CORRECTIONS & GOOGLE MAPS

## 🎯 OBJECTIFS

### 1. Intégration Google Maps Picker (Priorité Haute)
- Intégrer le widget `GoogleMapsPicker` existant dans `CreatePropertyScreen`
- Remplacer les champs de saisie manuelle GPS par la sélection visuelle sur carte
- Ajouter un bouton pour ouvrir le picker Maps

### 2. Corrections de Bugs (Priorité Haute)
- Vérifier les navigation routes
- Corriger les potentiels null-safety errors
- Améliorer la gestion des erreurs API

---

## 📁 TÂCHES À EFFECTUER

### TÂCHE 1: Intégrer Google Maps Picker dans CreatePropertyScreen

**Fichier:** `lib/features/property/screens/create_property_screen.dart`

**Modifications:**
1. Ajouter l'import du GoogleMapsPicker
2. Créer un bouton "Sélectionner sur carte" après les champs GPS
3. Ouvrir une bottom sheet avec le GoogleMapsPicker
4. Mettre à jour les coordonnées automatiquement

```dart
// Ajouter après les champs latitude/longitude

// Bouton de sélection sur carte
ElevatedButton.icon(
  onPressed: _showMapsPicker,
  icon: const Icon(Icons.map),
  label: const Text('Sélectionner sur carte'),
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.blue[700],
    foregroundColor: Colors.white,
  ),
),

// Coordonnées actuelles
if (_latitudeController.text.isNotEmpty && _longitudeController.text.isNotEmpty)
  Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: Colors.green[50],
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Icon(Icons.check_circle, color: Colors.green[700], size: 16),
        const SizedBox(width: 8),
        Text(
          'Position sélectionnée: ${_latitudeController.text}, ${_longitudeController.text}',
          style: TextStyle(color: Colors.green[800], fontSize: 12),
        ),
      ],
    ),
  ),

// Méthode pour ouvrir le picker
void _showMapsPicker() {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sélectionner la position',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          
          // Maps Picker
          Expanded(
            child: GoogleMapsPicker(
              onLocationSelected: (location, address) {
                setState(() {
                  _latitudeController.text = location.latitude.toString();
                  _longitudeController.text = location.longitude.toString();
                  _addressController.text = address;
                });
                Navigator.pop(context);
                _showPositionConfirmed();
              },
              initialLocation: LatLng(
                double.tryParse(_latitudeController.text) ?? 6.1725,
                double.tryParse(_longitudeController.text) ?? 1.2314,
              ),
              mapHeight: double.infinity,
            ),
          ),
        ],
      ),
    ),
  );
}

void _showPositionConfirmed() {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: const Text('Position confirmée avec succès!'),
      backgroundColor: Colors.green,
      action: SnackBarAction(
        label: 'OK',
        onPressed: () {},
      ),
    ),
  );
}
```

---

### TÂCHE 2: Ajouter des Routes Manquantes pour Agent Screens

**Fichier:** `lib/main.dart`

**Ajouter les imports:**
```dart
import 'features/agent/screens/agent_chat_list_screen.dart';
import 'features/agent/screens/agent_notifications_screen.dart';
```

**Ajouter les routes:**
```dart
'/agent/chat': (context) => const AgentChatListScreen(),
'/agent/notifications': (context) => const AgentNotificationsScreen(),
```

---

### TÂCHE 3: Ajouter des Routes Manquantes pour Owner Screens

**Fichier:** `lib/main.dart`

**Ajouter les imports:**
```dart
import 'features/owner/screens/owner_agents_screen.dart';
import 'features/owner/screens/owner_occupants_screen.dart';
import 'features/owner/screens/owner_transactions_screen.dart';
import 'features/owner/screens/owner_chat_list_screen.dart';
import 'features/owner/screens/owner_notifications_screen.dart';
```

**Ajouter les routes:**
```dart
'/owner/agents': (context) => const OwnerAgentsScreen(),
'/owner/occupants': (context) => const OwnerOccupantsScreen(),
'/owner/transactions': (context) => const OwnerTransactionsScreen(),
'/owner/chat': (context) => const OwnerChatListScreen(),
'/owner/notifications': (context) => const OwnerNotificationsScreen(),
```

---

### TÂCHE 4: Navigation vers les Sections depuis Owner Dashboard

**Fichier:** `lib/features/owner/screens/owner_dashboard_screen.dart`

**Remplacer les placeholders:**
```dart
Widget _buildNavContent() {
  switch (_selectedIndex) {
    case 1: // Propriétés
      return const OwnerPropertiesScreen();
    case 2: // Transactions
      return const OwnerTransactionsScreen();
    case 3: // Agents
      return const OwnerAgentsScreen();
    case 4: // Occupants
      return const OwnerOccupantsScreen();
    default:
      return const SizedBox.shrink();
  }
}
```

**Et ajouter les imports:**
```dart
import 'owner_agents_screen.dart';
import 'owner_occupants_screen.dart';
import 'owner_transactions_screen.dart';
```

---

### TÂCHE 5: Améliorer la Navigation vers Chat et Notifications

**Dans Owner Dashboard**, naviguer vers les screens de chat et notifications:

```dart
// Dans _buildDashboardContent
IconButton(
  icon: const Icon(Icons.chat),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OwnerChatListScreen()),
    ),
  },
),
IconButton(
  icon: const Icon(Icons.notifications),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OwnerNotificationsScreen()),
    ),
  },
),
```

---

## 📊 ORDRE DE PRIORITÉ

| # | Tâche | Fichier | Priorité |
|---|-------|---------|----------|
| 1 | Intégrer Google Maps Picker | create_property_screen.dart | Haute |
| 2 | Ajouter routes Agent | main.dart | Moyenne |
| 3 | Ajouter routes Owner | main.dart | Moyenne |
| 4 | Connecter navigation Owner | owner_dashboard_screen.dart | Moyenne |

---

## 🔍 VÉRIFICATIONS À FAIRE

### Après les modifications:

1. **Tester la sélection de position sur carte**
   - Ouvrir l'écran de création de propriété
   - Cliquer sur "Sélectionner sur carte"
   - Vérifier que la carte s'affiche
   - Sélectionner une position
   - Vérifier que les coordonnées sont remplies

2. **Tester la navigation Owner**
   - Ouvrir le dashboard Owner
   - Cliquer sur les onglets Propriétés, Transactions, Agents, Occupants
   - Vérifier que les écrans s'affichent correctement

3. **Tester la navigation Agent**
   - Accéder au dashboard Agent
   - Vérifier les liens vers Chat et Notifications

---

## ⏱️ TEMPS ESTIMÉ

- **Tâche 1 (Google Maps):** 30 minutes
- **Tâche 2-3 (Routes):** 20 minutes
- **Tâche 4-5 (Navigation):** 30 minutes
- **Total:** ~1h20

---

*Document généré le ${new Date().toLocaleDateString('fr-FR')}*
*Projet: Orizon Immo Mobile - Flutter*

