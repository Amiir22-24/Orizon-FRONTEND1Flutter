# TODO_IMPLEMENTATION_PROPRIETAIRE_MODIFICATIONS.md

## Objectif
Réajuster la section Propriétaire selon les besoins de l'utilisateur.

## Modifications Demandées

### 1. Retirer la fonctionnalité de création de propriété
- **Fichier**: `owner_properties_screen.dart`
- **Action**: Supprimer le FloatingActionButton qui permet d'ajouter une propriété

### 2. Restructurer la section Messages (Discussions)
- **Fichier**: `owner_chat_list_screen.dart`
- **Nouvelle Structure avec Tabs**:
  - **Onglet 1: Discussions avec les Agents**
    - Afficher les détails de l'agent (matricule, nom)
    - Afficher les détails de la propriété concernée
    - Style WhatsApp pour chaque discussion
  
  - **Onglet 2: Discussions avec les Occupants**
    - Afficher les détails de l'occupant (nom)
    - Afficher les détails de la propriété occupée
    - Style WhatsApp pour chaque discussion

### 3. Retirer la partie Retrait (si existante)
- **Fichier**: `owner_dashboard_screen.dart`
- **Action**: Retirer "Retrait" de la bottom navigation si présent

---

## État d'Avancement

### Phase 1: owner_properties_screen.dart - Retirer FAB
- [ ] Supprimer le FloatingActionButton pour ajouter une propriété
- [ ] Conserver toutes les autres fonctionnalités (liste, filtrage, détails)

### Phase 2: owner_chat_list_screen.dart - Restructurer avec Tabs
- [ ] Ajouter TabController pour deux onglets (Agents / Occupants)
- [ ] Implémenter le style WhatsApp
- [ ] Créer la méthode _buildAgentDiscussions()
- [ ] Créer la méthode _buildOccupantDiscussions()
- [ ] Ajouter les méthodes pour charger les conversations

### Phase 3: owner_dashboard_screen.dart - Mise à jour navigation
- [ ] Ajouter "Discussions" à la bottom navigation
- [ ] Retirer "Retrait" si présent
- [ ] Mettre à jour la liste des destinations
- [ ] Gérer la navigation vers la section de discussions

### Phase 4: ChatService - Ajouter méthode pour owner
- [ ] Ajouter méthode pour récupérer les conversations owner-agents
- [ ] Ajouter méthode pour récupérer les conversations owner-occupants

---

## Fichiers à Modifier

1. `lib/features/owner/screens/owner_properties_screen.dart`
2. `lib/features/owner/screens/owner_chat_list_screen.dart`
3. `lib/features/owner/screens/owner_dashboard_screen.dart`
4. `lib/core/services/chat_service.dart` (si nécessaire)

---

## Détails d'Implémentation

### owner_chat_list_screen.dart - Structure avec Tabs

```dart
class OwnerChatListScreen extends StatefulWidget {
  const OwnerChatListScreen({super.key});

  @override
  State<OwnerChatListScreen> createState() => _OwnerChatListScreenState();
}

class _OwnerChatListScreenState extends State<OwnerChatListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Discussions'),
        backgroundColor: const Color(0xFF075E54), // WhatsApp green
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Agents', icon: Icon(Icons.person)),
            Tab(text: 'Occupants', icon: Icon(Icons.people)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAgentDiscussions(),
          _buildOccupantDiscussions(),
        ],
      ),
    );
  }
}
```

### Style WhatsApp pour les discussions

Chaque discussion affichera:
- Avatar avec initiale du nom
- Nom de la personne (agent/occupant)
- Badge avec infos de la propriété
- Dernier message avec aperçu
- Indicateur de temps
- Badge de messages non lus

---

## Commandes de Vérification

```bash
# Après les modifications, vérifier que:
# 1. Le FAB de création de propriété n'existe plus dans owner_properties_screen
# 2. La page de discussions a deux onglets
# 3. Le style WhatsApp est appliqué
```

---

## Notes
- Le style WhatsApp utilise typiquement une couleur verte (#075E54)
- Les discussions sont organisées comme une liste avec prévisualisation du dernier message
- Chaque élément de liste doit être cliquable pour ouvrir la conversation détaillée

