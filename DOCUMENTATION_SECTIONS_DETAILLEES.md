# Documentation Technique Complète - Orizon Mobile App

## 📋 Résumé Exécutif

Ce document présente une analyse technique complète de l'application mobile Orizon, une plateforme immobilière développée en Flutter. L'application gère trois types d'utilisateurs principaux : **Admin**, **Agent** et **Client/Propriétaire**, avec des fonctionnalités distinctes pour chaque rôle.

---

## 🏗️ Architecture Générale

### Structure du Projet
```
lib/
├── core/
│   ├── models/          # Modèles de données
│   ├── providers/       # Gestion d'état (Provider)
│   ├── services/        # Services API et business logic
│   └── utils/           # Utilitaires
├── features/
│   ├── admin/           # Écran Admin
│   ├── agent/           # Écran Agent
│   ├── auth/            # Authentification
│   ├── chat/            # Système de chat
│   ├── client/          # Écran Client
│   ├── home/            # Écran d'accueil
│   ├── notifications/   # Notifications
│   ├── owner/           # Écran Propriétaire
│   ├── profile/         # Profil utilisateur
│   ├── property/        # Gestion des propriétés
│   ├── property_details/# Détails des propriétés
│   └── search/          # Recherche
└── app/                 # Thème et configuration
```

---

## 👥 SECTION ADMIN

### 1.1 Tableau de Bord Admin (`admin_dashboard_screen.dart`)

#### Fonctionnalités Principales

**En-tête Principal**
- Message de bienvenue personnalisé
- Accès rapide aux notifications
- Menu des paramètres
- Menu hamburger pour navigation mobile

**Métriques Principales (Header)**
| Métrique | Source de Données | Description |
|----------|-------------------|-------------|
| Utilisateurs | `dashboard['total_users']` | Nombre total d'utilisateurs |
| Propriétés | `dashboard['total_properties']` | Total des propriétés |
| Agents | `dashboard['total_agents']` | Nombre d'agents |

**Statistiques Détaillées (Grid Cards)**
| Card | Champ API | Description |
|------|-----------|-------------|
| Utilisateurs Actifs | `active_users` | Cette semaine |
| Propriétés Validées | `validated_properties` | Total validé |
| Agents Validés | `validated_agents` | Actifs |
| Propriétaires | `total_owners` | Enregistrés |

**Indicateurs de Tendances**
- Affichage de tendance (ex: `+12%`)
- Couleurs dynamiques (vert = positif, rouge = négatif)

#### Validation et Actions
- **Agents en Attente** : `adminProvider.pendingAgents.length`
- **Propriétaires en Attente** : `adminProvider.pendingOwners.length`
- **Propriétés en Attente** : `adminProvider.pendingValidations.length`

Navigation vers les écrans de validation respectifs.

#### Gestion Rapide (Quick Actions)
| Action | Route | Description |
|--------|-------|-------------|
| Utilisateurs | `/admin/users` | Gérer tous les comptes |
| Propriétés | `/admin/all-properties` | Voir toutes les propriétés |
| Conversations | `/chat/list` | Surveiller les discussions |
| Retraits | `/admin/withdrawals` | Gérer les paiements |

#### Outils de Création
- Accès direct à la création de propriétés
- Notification automatique du calcul des étoiles

---

### 1.2 Gestion des Utilisateurs (`admin_users_screen.dart`)

#### Fonctionnalités
- **Affichage** : Liste paginée des utilisateurs
- **Tri** : Par type (Agents, Propriétaires, Clients)
- **Recherche** : Par nom, email, téléphone
- **Actions** :
  - Consultation du profil détaillé
  - Historique des activités
  - Génération de rapport PDF

#### Endpoints API
```
GET /admin/users          - Liste tous les utilisateurs
GET /admin/users/{id}     - Détails d'un utilisateur
GET /admin/users/{id}/report - Génération PDF
```

---

### 1.3 Gestion des Propriétés (`admin_all_properties_screen.dart`)

#### Fonctionnalités
| Fonctionnalité | Implémentation |
|----------------|----------------|
| Liste complète | Grid/List view |
| Tri par date | `orderBy('created_at', descending: true)` |
| Filtrage par statut | `status: 'pending' | 'approved' | 'rejected'` |
| Statut occupation | `isOccupied: true/false` |

#### Modèle de Données (Property)
```dart
class Property {
  final int id;
  final String title;
  final String catalogType;      // residential, commercial, project
  final String propertyType;      // apartment, maison, villa, studio...
  final String operationType;     // rent, sale, lease, reservation
  final double price;
  final bool isOccupied;
  final int ownerId;
  final String? ownerMatricule;   // Matricule du propriétaire
  final int? agentId;             // Agent associé
  final String status;            // pending, approved, rejected
  final List<String> amenities;
  // ... autres champs
}
```

---

### 1.4 Supervision des Conversations (`admin_all_conversations_screen.dart`)

#### Fonctionnalités
- **Vue en cards** : En-tête avec nom Client + Agent/Propriétaire
- **Recherche** : Par nom de participant
- **Accès lecture seule** : Consultation sans intervention
- **Filtres** : Par date, par type de conversation

#### Modèle Conversation
```dart
class Conversation {
  final int id;
  final int clientId;
  final String clientName;
  final int? agentId;
  final String? agentName;
  final int? ownerId;
  final String? ownerName;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;
}
```

---

### 1.5 Gestion des Contrats (`admin_contracts_screen.dart`)

#### Fonctionnalités
| Feature | Description |
|---------|-------------|
| Liste des contrats | Uploadés lors de l'occupation |
| Archivage | Consultation et classement |
| Statut | `pending` / `active` / `expired` |
| Détails | Informations complètes du contrat |

#### Modèle Contract
```dart
class Contract {
  final int id;
  final String contractNumber;
  final int propertyId;
  final int userId;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final String? contractUrl;
  final double amount;
}
```

---

### 1.6 Centre de Notifications Admin

#### Types de Notifications
| Événement | Source | Description |
|-----------|--------|-------------|
| Nouvel utilisateur | `user.created` | Inscription type User |
| Nouvel agent | `agent.created` | Inscription Agent |
| Nouveau propriétaire | `owner.created` | Inscription Propriétaire |
| Propriété créée | `property.created` | Nouvelle propriété |
| Propriété supprimée | `property.deleted` | Suppression propriété |
| Occupation validée | `occupation.approved` | Occupation confirmée |
| Transaction | `transaction.completed` | Paiement effectué |

#### Implémentation
```dart
// admin_provider.dart
Future<void> fetchDashboard() async {
  final response = await api.get('/admin/dashboard');
  _dashboard = response.data;
  notifyListeners();
}

Future<void> fetchPendingValidations() async {
  final agents = await api.get('/admin/pending-agents');
  final owners = await api.get('/admin/pending-owners');
  final properties = await api.get('/admin/pending-properties');
  // Affectation aux providers
}
```

---

## 🧑‍💼 SECTION AGENT

### 2.1 Tableau de Bord Agent (`agent_dashboard_screen.dart`)

#### Métriques Affichées
| Métrique | Source | Description |
|----------|--------|-------------|
| Propriétés | `dashboard['total_properties']` | Total des propriétés |
| En Attente | `dashboard['pending_properties']` | En validation |
| Validées | `dashboard['validated_properties']` | Approuvées |
| Rejetées | `dashboard['rejected_properties']` | Refusées |
| Commissions | `commissionSummary.totalEarnings` | Gains totaux |
| Territoires | `territories.length` | Zones gérées |

#### Actions Rapides
1. **Mes Propriétés** → `AgentPropertiesScreen`
2. **Ajouter Propriété** → `CreatePropertyScreen`
3. **Mes Commissions** → `AgentCommissionsScreen`
4. **Mes Territoires** → `AgentTerritoriesScreen`
5. **Enregistrer Propriétaire** → `RegisterOwnerScreen`
6. **Messages** → `ChatListScreen`
7. **Mes Performances** → `AgentPerformanceScreen`

---

### 2.2 Enregistrement d'un Propriétaire (`register_owner_screen.dart`)

#### Logique Métier Détaillée

```
┌─────────────────────────────────────────────────────────────┐
│                    FLUX D'ENREGISTREMENT                     │
├─────────────────────────────────────────────────────────────┤
│  1. Agent saisit le numéro de téléphone                      │
│  2. Système vérifie si le propriétaire existe                │
│     ├─→ EXISTE : Affiche les détails, pré-remplit le form    │
│     └─→ N'EXISTE PAS : Continue avec formulaire vide         │
│  3. Agent remplit les informations                           │
│     ├── Nom *                                                │
│     ├── Prénom *                                             │
│     ├── Téléphone *                                          │
│     ├── Email                                                │
│     ├── Adresse *                                            │
│     ├── Ville                                                │
│     └── Région                                               │
│  4. Soumission du formulaire                                 │
│     ├── Vérification des champs obligatoires                 │
│     ├── Appel API POST /agent/owners                         │
│     ├── Si existant : Association propriété                  │
│     └── Si nouveau : Création compte propriétaire            │
│  5. Notification Admin (automatique)                         │
└─────────────────────────────────────────────────────────────┘
```

#### Implémentation Technique

```dart
class RegisterOwnerScreen extends StatefulWidget {
  // Controllers
  final TextEditingController _firstNameController;
  final TextEditingController _lastNameController;
  final TextEditingController _phoneController;
  final TextEditingController _emailController;
  final TextEditingController _addressController;
  final TextEditingController _cityController;
  final TextEditingController _regionController;

  // États
  bool _isLoading = false;
  bool _isCheckingExisting = false;
  User? _existingOwner;
  String? _checkError;

  // Méthodes
  Future<void> _checkExistingOwner() async {
    final phone = _phoneController.text.trim();
    // Appel API pour vérifier l'existence
    final existing = await agentProvider.checkExistingOwner(phone: phone);
    if (existing != null) {
      _existingOwner = existing;
      _prefillForm(existing);
    }
  }

  Future<void> _submitForm() async {
    final ownerData = {
      'first_name': _firstNameController.text,
      'last_name': _lastNameController.text,
      'phone': _phoneController.text,
      'email': _emailController.text,
      'address': _addressController.text,
      'city': _cityController.text,
      'region': _regionController.text,
      'agent_id': agentId,
      'existing_owner_id': _existingOwner?.id,
    };
    await agentProvider.registerOwner(ownerData);
  }
}
```

#### Endpoint API
```
POST /agent/owners
Body: {
  "first_name": string,
  "last_name": string,
  "phone": string,
  "email": string?,
  "address": string,
  "city": string?,
  "region": string?,
  "agent_id": int,
  "existing_owner_id": int?
}
```

---

### 2.3 Enregistrement d'une Propriété (`create_property_with_owner_screen.dart`)

#### Logique Métier Détaillée

```
┌─────────────────────────────────────────────────────────────┐
│              FLUX DE CRÉATION PROPRIÉTÉ                      │
├─────────────────────────────────────────────────────────────┤
│  1. VÉRIFICATION MATRICULE (OBLIGATOIRE pour Agent)         │
│     ├── Saisie du matricule                                 │
│     ├── Vérification via API                                │
│     ├── Si valide : Propriétaire trouvé, on continue        │
│     └── Si invalide : Erreur, bloqué                        │
│                                                                 │
│  2. INFORMATIONS PROPRIÉTÉ                                   │
│     ├── Type catalogue * (residential/commercial/project)   │
│     ├── Type propriété * (appartment/maison/villa/studio)   │
│     ├── Type opération * (rent/sale/lease/reservation)      │
│     ├── Titre *                                             │
│     ├── Description *                                       │
│     ├── Prix *                                              │
│     ├── Période prix (monthly/daily/annual)                 │
│     └── État (new/good/average/to_renovate)                 │
│                                                                 │
│  3. LOCALISATION                                             │
│     ├── Adresse *                                           │
│     ├── Ville * (défaut: "Lomé")                            │
│     ├── Région * (défaut: "Maritime")                       │
│     ├── Quartier                                            │
│     ├── Latitude (GPS)                                      │
│     └── Longitude (GPS)                                     │
│                                                                 │
│  4. CARACTÉRISTIQUES                                        │
│     ├── Chambres                                            │
│     ├── Salles de bain                                       │
│     ├── Surface (m²)                                        │
│     └── Étages                                               │
│                                                                 │
│  5. ÉQUIPEMENTS (Multi-sélection)                           │
│     ├── garage, cuisine_equipee, balcon                     │
│     ├── climatisation, piscine, jardin                      │
│     ├── security, elevator, furnished                       │
│     ├── internet, parking, guard, terrasse                  │
│     └── water_included, electricity_included                │
│                                                                 │
│  6. PHOTOS                                                   │
│     ├── Sélection multiple (maxWidth: 1200, quality: 80)    │
│     └── Upload lors de la soumission                         │
│                                                                 │
│  7. SOUMISSION                                               │
│     ├── Validation formulaire                               │
│     ├── Vérification matricule obligatoire                  │
│     ├── Appel API POST /agent/properties                     │
│     ├── Association property -> owner (via matricule)       │
│     └── Notification Admin (validation requise)             │
└─────────────────────────────────────────────────────────────┘
```

#### Implémentation Technique

```dart
class CreatePropertyWithOwnerScreen extends StatefulWidget {
  // Matricule validation (OBLIGATOIRE pour agents)
  final TextEditingController _matriculeController;
  int? _foundOwnerId;
  User? _foundOwner;

  Future<void> _verifyOwnerByMatricule() async {
    final matricule = _matriculeController.text.trim();
    if (matricule.isEmpty) {
      _matriculeError = 'Veuillez entrer un matricule';
      return;
    }

    try {
      final owner = await _agentService.getOwnerByMatricule(matricule);
      if (owner != null) {
        _foundOwner = owner;
        _foundOwnerId = owner.id;
        _matriculeError = null;
      } else {
        _foundOwner = null;
        _foundOwnerId = null;
        _matriculeError = 'Aucun propriétaire trouvé avec ce matricule';
      }
    } catch (e) {
      _matriculeError = 'Erreur lors de la vérification du matricule';
    }
  }

  void _submitForm() {
    // Vérification obligatoire du matricule pour les agents
    if (user.isAgent && _foundOwnerId == null) {
      showError('Veuillez vérifier le matricule du propriétaire');
      return;
    }

    final propertyData = {
      'catalog_type': _selectedCatalogType,
      'property_type': _selectedPropertyType,
      'operation_type': _selectedOperationType,
      'title': _titleController.text,
      'description': _descriptionController.text,
      'price': double.parse(_priceController.text),
      'owner_id': _foundOwnerId, // Association obligatoire
      // ... autres champs
    };

    await agentProvider.createProperty(propertyData, photos: _selectedPhotos);
  }
}
```

#### Endpoints API
```
POST /agent/properties
Headers: {
  "Content-Type": "multipart/form-data"
}
Body: {
  "catalog_type": "residential",
  "property_type": "apartment",
  "operation_type": "sale",
  "title": string,
  "description": string,
  "price": double,
  "owner_id": int, // REQUIRED for agents
  "amenities": string[],
  "photos": File[]
}

GET /agent/owners/matricule/{matricule}
Response: {
  "id": int,
  "first_name": string,
  "last_name": string,
  "email": string,
  "matricule": string
}
```

---

### 2.4 Gestion des Propriétés Agent (`agent_properties_screen.dart`)

#### Tri et Filtrage
| Onglet | Filtre | Endpoint |
|--------|--------|----------|
| Toutes | `status: all` | GET /agent/properties |
| Occupées | `status: occupied` | GET /agent/properties?status=occupied |
| Non Occupées | `status: free` | GET /agent/properties?status=free |

---

### 2.5 Chat Agent-Client (`chat_list_screen.dart`)

#### Fonctionnalités
- **Liste des conversations** : Format cards avec nom client
- **Filtres** : Intéressés vs Occupants
- **Actions** : Consultation, réponse

---

## 🏠 SECTION CLIENT / PROPRIÉTAIRE

### 3.1 Tableau de Bord Client (`client_dashboard_screen.dart`)

#### Structure (TabBar)
| Onglet | Contenu |
|--------|---------|
| Propriétés | Liste des propriétés disponibles |
| Mes Occupations | Contrats actifs/en attente |

#### Fonctionnalités Propriétés
```dart
// Filtrage des propriétés disponibles
final availableProperties = propertyProvider.properties
    .where((p) => !p.isOccupied)
    .toList();
```

#### Fonctionnalités Occupations
```dart
// Filtrage des contrats actifs
final occupiedContracts = contractProvider.contracts
    .where((c) => c.status == 'active' || c.status == 'pending')
    .toList();
```

#### Actions par Propriété
| Action | Comportement |
|--------|--------------|
| Consulter | Ouvre dialogue de contact → Chat |
| Détails | Navigation vers PropertyDetailsScreen |

---

### 3.2 Logique d'Occupation

```
┌─────────────────────────────────────────────────────────────┐
│                  FLUX D'OCCUPATION                           │
├─────────────────────────────────────────────────────────────┤
│  1. Client consulte une propriété                            │
│  2. Clic sur "Consulter"                                     │
│  3. Dialogue de confirmation → Ouvrir le Chat               │
│  4. Discussion avec Agent/Propriétaire                       │
│  5. Accord trouvé                                            │
│  6. Upload du contrat (obligatoire)                          │
│  7. Passage statut "occupée"                                 │
│  8. Propriété disappears de la liste "disponibles"          │
└─────────────────────────────────────────────────────────────┘
```

#### Modèle OccupancyContract
```dart
class OccupancyContract {
  final int id;
  final int propertyId;
  final int userId;
  final String status; // pending, active, expired
  final String? contractUrl;
  final DateTime createdAt;
  final DateTime? validatedAt;
}
```

---

## 📡 ARCHITECTURE API

### Endpoints Admin
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | /admin/dashboard | Métriques dashboard |
| GET | /admin/users | Liste utilisateurs |
| GET | /admin/users/{id} | Détails utilisateur |
| GET | /admin/users/{id}/report | Rapport PDF |
| GET | /admin/properties | Liste propriétés |
| GET | /admin/pending-validations | En attente validation |
| POST | /admin/validate/{type}/{id} | Valider |
| POST | /admin/reject/{type}/{id} | Rejeter |
| GET | /admin/contracts | Liste contrats |
| GET | /admin/transactions | Liste transactions |
| GET | /admin/chats | Liste conversations |
| GET | /admin/notifications | Centre notifications |

### Endpoints Agent
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | /agent/dashboard | Métriques agent |
| GET | /agent/properties | Liste propriétés |
| POST | /agent/properties | Créer propriété |
| GET | /agent/owners | Liste propriétaires |
| POST | /agent/owners | Enregistrer propriétaire |
| GET | /agent/owners/matricule/{mat} | Vérifier matricule |
| GET | /agent/commissions | Commissions |
| GET | /agent/territories | Territoires |
| GET | /agent/chats | Conversations client |

### Endpoints Property
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | /properties | Liste publique |
| GET | /properties/{id} | Détails |
| POST | /properties | Créer (owner) |
| PUT | /properties/{id}/occupy | Marquer occupée |
| POST | /properties/{id}/inquière | Envoyer inquiry |

---

## 🔔 SYSTÈME DE NOTIFICATIONS

### Types de Notifications par Rôle

#### Admin (Toutes les activités)
```dart
NotificationTypes.admin = [
  'user.registered',      // Nouvel utilisateur
  'agent.registered',     // Nouvel agent
  'owner.registered',     // Nouveau propriétaire
  'property.created',     // Propriété créée
  'property.deleted',     // Propriété supprimée
  'occupation.request',   // Demande occupation
  'occupation.approved',  // Occupation validée
  'transaction.completed',// Transaction effectuée
  'withdrawal.request',   // Demande retrait
];
```

#### Agent (Activités liées)
```dart
NotificationTypes.agent = [
  'new.client.message',      // Nouveau message client
  'property.occupation',     // Occupation validée
  'property.validation',     // Propriété validée
  'commission.paid',         // Commission reçue
];
```

#### Client (Ses activités)
```dart
NotificationTypes.client = [
  'property.occupied',       // Propriété occupée
  'contract.approved',       // Contrat validé
  'message.received',        // Nouveau message,
];
```

---

## 📊 MODÈLES DE DONNÉES

### User
```dart
class User {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String role; // admin, agent, owner, client
  final bool isAgent;
  final bool isOwner;
  final bool isAdmin;
  final AgentProfile? agentProfile;
  final OwnerProfile? ownerProfile;
}
```

### Property (Complet)
```dart
class Property {
  final int id;
  final String title;
  final String description;
  final String catalogType;    // residential, commercial, project
  final String propertyType;   // apartment, maison, villa, bureau, terrain...
  final String operationType;  // rent, sale, lease, reservation
  final double price;
  final String currency;
  final String? pricePeriod;
  final String condition;
  final String address;
  final String city;
  final String region;
  final String? neighborhood;
  final double latitude;
  final double longitude;
  final int? bedrooms;
  final int? bathrooms;
  final double? surfaceArea;
  final int? floors;
  final int starRating;
  final String mainPhotoUrl;
  final List<String> photos;
  final List<String> amenities;
  final int ownerId;
  final String? ownerName;
  final String? ownerPhone;
  final String? ownerMatricule;  // IMPORTANT pour association agent-owner
  final int? agentId;
  final String? agentName;
  final bool isAvailable;
  final bool isFeatured;
  final String status;  // pending, approved, rejected
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isOccupied;
  final int? occupiedByUserId;
  final String? occupiedByUserName;
  final DateTime? occupiedAt;
  final String? contractUrl;
}
```

---

## 🔑 POINTS CLÉS D'IMPLÉMENTATION

### 1. Matricule Obligatoire pour Agents
- **Raison** : Lier propriété à propriétaire existant
- **Validation** : Avant soumission property
- **Recherche** : API dédiée `/owners/matricule/{matricule}`

### 2. Système de Statuts
| Statut | Signification |
|--------|---------------|
| `pending` | En attente validation |
| `approved` | Validé (visible) |
| `rejected` | Rejeté |
| `occupied` | Loué/vendu |
| `available` | Non occupé |

### 3. Rôles et Permissions
| Rôle | Permissions |
|------|-------------|
| Admin | CRUD total, validation, rapports |
| Agent | Créer propriétés, register owners, chat |
| Owner | Créer ses propriétés, chat |
| Client | Consulter, réserver, occuper, chat |

---

## 📝 RÈGLES MÉTIER ESSENTIELLES

### Règle 1 : Enregistrement Propriétaire
```
SI Agent vérifie téléphone/néant
  ET propriétaire EXISTE
  ALORS pre-remplir formulaire ET proposer association
  SINON créer nouveau propriétaire
FINSI
```

### Règle 2 : Création Propriété par Agent
```
SI type_utilisateur = Agent
  ALORS matricule_obligatoire = VRAI
       propriétaire_trouvé != NULL
FINSI
```

### Règle 3 : Occupation Propriété
```
SI Client manifeste intérêt
  ET discussion avec Agent/Propriétaire
  ALORS upload contrat
       changement statut propriété -> 'occupied'
       propriété masquée de la liste 'disponibles'
FINSI
```

### Règle 4 : Validation Admin
```
TOUTE nouvelle entité (Agent/Owner/Propriété)
  attend validation Admin
  statut_initial = 'pending'
FIN
```

---

## 🔄 FLUX DE DONNÉES

### Diagramme de Flux Simplifié

```
                    ┌─────────────┐
                    │   Utilisateur│
                    └──────┬──────┘
                           │
            ┌──────────────┼──────────────┐
            │              │              │
            ▼              ▼              ▼
     ┌──────────┐   ┌──────────┐   ┌──────────┐
     │  Admin   │   │  Agent   │   │  Client  │
     └────┬─────┘   └────┬─────┘   └────┬─────┘
          │              │              │
          │    ┌─────────┴─────────┐    │
          │    │                   │    │
          ▼    ▼                   ▼    ▼
     ┌─────────────────────────────────────────┐
     │              API BACKEND                │
     │  Controllers:                           │
     │  - AdminController                      │
     │  - AgentController                      │
     │  - PropertyController                   │
     │  - UserController                       │
     │  - ChatController                       │
     │  - ContractController                   │
     └─────────────────────────────────────────┘
                    │
                    ▼
            ┌──────────────┐
            │   Database   │
            │   (MySQL)    │
            └──────────────┘
```

---

## 📄 DOCUMENTATION COMPLÉMENTAIRE

Pour plus de détails, consulter :
- `PROJECT_PLAN.md` - Planification globale
- `BRAINSTORM_PLAN_COMPREHENSIVE.md` - Plan brainstormé
- `TODO_AGENT_SECTION_COMPLETE.md` - Tâches Agent
- `BACKEND_CONFORMITY_REQUIREMENTS.md` - Conformité Backend
- `lib/features/*/screens/` - Implémentations détaillées

---

*Document généré automatiquement - Dernière mise à jour: Janvier 2025*
*Application: Orizon Mobile - Framework: Flutter*

