# BRAINSTORM PLAN - PROPRIÉTAIRE SECTIONS MODIFICATIONS

## Objectif
Réajuster la section Propriétaire selon les besoins de l'utilisateur.

## Modifications Demandées

### 1. Retirer la fonctionnalité de création de propriété
- **Emplacement**: `owner_properties_screen.dart`
- **Action**: Supprimer le FloatingActionButton qui permet d'ajouter une propriété
- **Impact**: Les propriétaires ne pourront plus créer de propriétés depuis cette section

### 2. Restructurer la section Messages (Discussions)
- **Structure comme la section Utilisateurs (tabs)**
- **Deux sections distinctes**:
  1. **Discussions avec les Agents**
     - Afficher les détails de l'agent (matricule, nom)
     - Afficher les détails de la propriété concernée
     - Style WhatsApp pour chaque discussion
  
  2. **Discussions avec les Occupants**
     - Afficher les détails de l'occupant (nom)
     - Afficher les détails de la propriété occupée
     - Style WhatsApp pour chaque discussion

### 3. Retirer la partie Retrait (si existante)
- Vérifier et supprimer toute référence au retrait dans la section propriétaire

---

## Plan d'Implémentation Détaillé

### Phase 1: owner_properties_screen.dart
- [ ] Supprimer le FloatingActionButton pour ajouter une propriété
- [ ] Conserver toutes les autres fonctionnalités (liste, filtrage, détails)

### Phase 2: owner_chat_list_screen.dart
- [ ] Ajouter TabController pour deux onglets (Agents / Occupants)
- [ ] Créer un style WhatsApp pour l'affichage des discussions
- [ ] Pour "Discussions avec Agents":
  - Récupérer les conversations où l'agent a publié les propriétés du owner
  - Afficher: Nom de l'agent, matricule, propriété concernée, dernier message
- [ ] Pour "Discussions avec Occupants":
  - Récupérer les conversations avec les occupants des propriétés du owner
  - Afficher: Nom de l'occupant, propriété occupée, dernier message

### Phase 3: owner_dashboard_screen.dart
- [ ] Ajouter "Discussions" à la bottom navigation (remplacer "Retrait" si présent)
- [ ] Mettre à jour la liste des destinations
- [ ] Gérer la navigation vers la nouvelle section de discussions

### Phase 4: Tests et Vérifications
- [ ] Vérifier que la création de propriété n'est plus accessible
- [ ] Vérifier que les deux types de discussions s'affichent correctement
- [ ] Vérifier le style WhatsApp

---

## Fichiers à Modifier

1. `lib/features/owner/screens/owner_properties_screen.dart`
2. `lib/features/owner/screens/owner_chat_list_screen.dart`
3. `lib/features/owner/screens/owner_dashboard_screen.dart`

---

## Détails d'Implémentation

### owner_chat_list_screen.dart - Structure avec Tabs

```dart
// Pseudo-code pour la structure
class OwnerChatListScreen extends StatefulWidget {
  @override
  State<OwnerChatListScreen> createState() => _OwnerChatListScreenState();
}

class _OwnerChatListScreenState extends State<OwnerChatListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Discussions'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Agents'),
            Tab(text: 'Occupants'),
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
- Dernier message avec apercu
- Indicateur de temps
- Badge de messages non lus

---

## Notes
- Le style WhatsApp utilise typiquement une couleur verte (#075E54)
- Les discussions sont organisées comme une liste avec prévisualisation du dernier message
- Chaque élément de liste doit être cliquable pour ouvrir la conversation détaillée

