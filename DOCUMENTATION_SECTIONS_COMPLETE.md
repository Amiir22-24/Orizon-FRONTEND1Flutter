# Documentation Technique Complète - Orizon Mobile App

## 📋 Résumé Exécutif

Ce document présente une analyse technique complète de l'application mobile **Orizon**, une plateforme immobilière développée en Flutter. L'application gère trois types d'utilisateurs principaux : **Admin**, **Agent** et **Client/Propriétaire**, avec des fonctionnalités distinctes pour chaque rôle.

> **⚡ CHANGEMENT MAJEUR (Janvier 2025)**: Les propriétés sont maintenant **auto-approuvées** dès leur création. Plus besoin de validation Admin pour les propriétés.

---

## 🏗️ Architecture Générale

### Structure du Projet
```
lib/
├── core/
│   ├── models/          # Modèles de données (Property, User, Contract, etc.)
│   ├── providers/       # Gestion d'état (Provider pattern)
│   ├── services/        # Services API et business logic
│   └── utils/           # Utilitaires et helpers
├── features/
│   ├── admin/           # Écrans Admin (Dashboard, Users, Properties, etc.)
│   ├── agent/           # Écrans Agent (Dashboard, Properties, Chat, etc.)
│   ├── auth/            # Authentification (Login, Register, etc.)
│   ├── chat/            # Système de chat complet
│   ├── client/          # Écrans Client (Dashboard, Properties, etc.)
│   ├── home/            # Écran d'accueil avec propriétés en vedette
│   ├── notifications/   # Centre de notifications
│   ├── owner/           # Écrans Propriétaire
│   ├── profile/         # Gestion du profil utilisateur
│   ├── property/        # Gestion des propriétés (CRUD)
│   ├── property_details/# Détails et caractéristiques des propriétés
│   └── search/          # Recherche avancée
└── app/                 # Thème et configuration globale
```

---

## 👥 SECTION ADMIN

### 1.1 Tableau de Bord Admin (`admin_dashboard_screen.dart`)

#### Fonctionnalités Principales

**En-tête Principal**
- Message de bienvenue personnalisé avec nom de l'Admin
- Accès rapide aux notifications (icone avec badge)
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
| Utilisateurs Actifs | `active_users` | Actifs cette semaine |
| Propriétés Validées | `validated_properties` | Total validé |
| Agents Validés | `validated_agents` | Agents actifs |
| Propriétaires | `total_owners` | Propriétaires enregistrés |

**Indicateurs de Tendances**
- Affichage de tendance (ex: `+12%`)
- Couleurs dynamiques (vert = positif, rouge = négatif)

---

#### 1.1.1 Validation et Actions (MODIFIÉ - Janvier 2025)

**AVANT**: 3 cartes de validation (Agents, Propriétaires, Propriétés)

**APRÈS**: 2 cartes de validation uniquement (Propriétés auto-approuvées)

```dart
// AdminDashboard - Section Validations
GridView.count(
  crossAxisCount: isMobile ? 1 : 2,
  children: [
    _buildValidationActionCard(
      title: 'Agents en Attente',
      count: adminProvider.pendingAgents.length,
      icon: Icons.business,
      color: const Color(0xFFFF9800),
      route: '/admin/agents',
      description: 'Valider les nouveaux agents',
    ),
    _buildValidationActionCard(
      title: 'Propriétaires en Attente',
      count: adminProvider.pendingOwners.length,
      icon: Icons.account_balance,
      color: const Color(0xFF9C27B0),
      route: '/admin/owners',
      description: 'Approuver les propriétaires',
    ),
    // PROPRIÉTÉS EN ATTENTE - SUPPRIMÉ (auto-approuvées)
  ],
),
```

**Ce qui a changé**:
- ✅ Les propriétés sont maintenant **auto-approuvées**
- ✅ L'Admin ne valide que les Agents et Propriétaires
- ✅ Meilleure efficacité opérationnelle

---

#### Gestion Rapide (Quick Actions)
| Action | Route | Description |
|--------|-------|-------------|
| Utilisateurs | `/admin/users` | Gérer tous les comptes |
| Propriétés | `/admin/all-properties` | Voir toutes les propriétés |
| Conversations | `/chat/list` | Surveiller les discussions |
| Retraits | `/admin/withdrawals` | Gérer les paiements |
| Contrats | `/admin/contracts` | Consulter les contrats |
| Transactions | `/admin/transactions` | Historique financier |
| Rapports | `/admin/reports` | Rapports et statistiques |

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
GET /admin/users              - Liste tous les utilisateurs (paginé)
GET /admin/users/{id}         - Détails d'un utilisateur
GET /admin/users/{id}/report  - Génération PDF du rapport
POST /admin/users/{id}/ban    - Bannir un utilisateur
POST /admin/users/{id}/unban  - Réactiver un utilisateur
```

#### Modèle AdminUser
```dart
class AdminUser {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String role;           // admin, agent, owner, client
  final bool isActive;
  final DateTime createdAt;
  final AgentProfile? agentProfile;
  final OwnerProfile? ownerProfile;
}
```

---

### 1.3 Gestion des Propriétés (`admin_all_properties_screen.dart`)

#### Fonctionnalités
| Fonctionnalité | Implémentation |
|----------------|----------------|
| Liste complète | Grid/List view avec pagination |
| Tri par date | `orderBy('created_at', descending: true)` |
| Filtrage par statut | `status: 'approved' | 'rejected'` (plus de 'pending') |
| Statut occupation | `isOccupied: true/false` |
| Recherche | Par titre, adresse, ville |

> **Note**: Le filtre `pending` n'est plus nécessaire car les propriétés sont auto-approuvées.

#### Modèle Property (Complet)
```dart
class Property {
  final int id;
  final String title;
  final String description;
  final String catalogType;      // residential, commercial, project
  final String propertyType;     // apartment, maison, villa, bureau, terrain...
  final String operationType;    // rent, sale, lease, reservation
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
  final String? ownerMatricule;
  final int? agentId;
  final String? agentName;
  final bool isAvailable;
  final bool isFeatured;
  final String status;           // 'approved' (auto), 'rejected', 'occupied'
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isOccupied;
  final int? occupiedByUserId;
  final String? occupiedByUserName;
  final DateTime? occupiedAt;
  final String? contractUrl;
}
```

---

### 1.4 Supervision des Conversations (`admin_all_conversations_screen.dart`)

#### Fonctionnalités
- **Vue en cards** : En-tête avec nom Client + Agent/Propriétaire
- **Recherche** : Par nom de participant
- **Accès lecture seule** : Consultation sans intervention
- **Filtres** : Par date, par type de conversation
- **Statistiques** : Nombre de messages, dernière activité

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
  final int totalMessages;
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
| Recherche | Par numéro, client, propriété |

#### Modèle Contract
```dart
class Contract {
  final int id;
  final String contractNumber;
  final int propertyId;
  final String propertyTitle;
  final int userId;
  final String userName;
  final DateTime startDate;
  final DateTime endDate;
  final String status;           // pending, active, expired
  final String? contractUrl;     // Lien vers le PDF
  final double amount;
  final DateTime createdAt;
}
```

---

### 1.6 Gestion des Transactions (`admin_transactions_screen.dart`)

#### Fonctionnalités
- Liste des transactions financières
- Détails par transaction
- Statistiques de revenus
- Filtrage par date et type

#### Modèle Transaction
```dart
class Transaction {
  final int id;
  final String type;             // payment, withdrawal, commission
  final double amount;
  final String currency;
  final String status;           // pending, completed, failed
  final int? userId;
  final String? userName;
  final int? propertyId;
  final String? description;
  final DateTime createdAt;
}
```

---

### 1.7 Centre de Notifications Admin

#### Types de Notifications
| Événement | Source | Description |
|-----------|--------|-------------|
| Nouvel utilisateur | `user.created` | Inscription type User |
| Nouvel agent | `agent.created` | Inscription Agent (⚠️ REQUIERT VALIDATION) |
| Nouveau propriétaire | `owner.created` | Inscription Propriétaire (⚠️ REQUIERT VALIDATION) |
| Propriété créée | `property.created` | Nouvelle propriété (✅ AUTO-APPROUVÉE) |
| Occupation validée | `occupation.approved` | Occupation confirmée |
| Transaction | `transaction.completed` | Paiement effectué |
| Retrait demandé | `withdrawal.request` | Demande de retrait |

#### Implémentation
```dart
// admin_provider.dart
Future<void> fetchDashboard() async {
  final response = await api.get('/admin/dashboard');
  _dashboard = response.data;
  notifyListeners();
}

Future<void> fetchPendingValidations() async {
  // PLUS DE propriétés en attente - auto-approuvées
  final agents = await api.get('/admin/pending-agents');
  final owners = await api.get('/admin/pending-owners');
  
  // Affectation aux providers
  _pendingAgents = agents.data;
  _pendingOwners = owners.data;
  notifyListeners();
}
```

---

## 🧑‍💼 SECTION AGENT

### 2.1 Tableau de Bord Agent (`agent_dashboard_screen.dart`)

#### Métriques Affichées (MODIFIÉ - Janvier 2025)

**AVANT**:
| Métrique | Source |
|----------|--------|
| En Attente | `pending_properties` |
| Validées | `validated_properties` |
| Rejetées | `rejected_properties` |

**APRÈS**:
| Métrique | Source | Description |
|----------|--------|-------------|
| Total | `total_properties` | Toutes les propriétés |
| Disponibles | `available_properties` | Non occupées |
| Occupées | `occupied_properties` | Louées/vendues |
| Commissions | `commissionSummary.totalEarnings` | Gains totaux |
| Territoires | `territories.length` | Zones gérées |

```dart
// AgentDashboard - Cartes de stats (APRÈS)
Row(
  children: [
    Expanded(
      child: _buildStatCard(
        icon: Icons.home_work,
        title: 'Total',
        value: agentProvider.totalProperties.toString(),
        color: Colors.blue,
      ),
    ),
    Expanded(
      child: _buildStatCard(
        icon: Icons.check_circle,
        title: 'Disponibles',
        value: agentProvider.availableProperties.toString(),
        color: Colors.green,
      ),
    ),
    Expanded(
      child: _buildStatCard(
        icon: Icons.home,
        title: 'Occupées',
        value: agentProvider.occupiedProperties.toString(),
        color: Colors.orange,
      ),
    ),
  ],
),
```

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
│     └── Propriétaire en attente de validation                │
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

Response: {
  "success": true,
  "owner": { ... },
  "message": "Propriétaire créé avec succès. En attente de validation par l'Admin."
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
│     └── Notification Admin (pour INFO uniquement)            │
│         ⚡ Propriété IMMÉDIATEMENT visible (auto-approuvée)  │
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
    
    // Message de confirmation (APRÈS - Janvier 2025)
    showSnackBar('Propriété créée avec succès! Elle est maintenant visible par les clients.');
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

Response: {
  "success": true,
  "property": {
    "id": int,
    "title": string,
    "status": "approved",  // Auto-approuvée!
    "created_at": "2025-01-15 10:30:00"
  },
  "message": "Propriété créée avec succès! Elle est immédiatement visible."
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
- **Statut** : Indicateur de lecture/non-lecture

#### Endpoints API
```
GET /agent/chats              - Liste des conversations
GET /agent/chats/{id}         - Messages d'une conversation
POST /agent/chats/{id}/messages - Envoyer un message
```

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
    .where((p) => !p.isOccupied && p.status == 'approved')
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
| Favoris | Ajoute aux favoris |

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
  final String propertyTitle;
  final int userId;
  final String status;           // pending, active, expired
  final String? contractUrl;
  final DateTime createdAt;
  final DateTime? validatedAt;
}
```

---

## 📡 ARCHITECTURE API

### Endpoints Admin
| Méthode | Endpoint | Description | Status |
|---------|----------|-------------|--------|
| GET | /admin/dashboard | Métriques dashboard | ✅ |
| GET | /admin/users | Liste utilisateurs | ✅ |
| GET | /admin/users/{id} | Détails utilisateur | ✅ |
| GET | /admin/users/{id}/report | Rapport PDF | ✅ |
| GET | /admin/properties | Liste propriétés | ✅ |
| GET | /admin/pending-agents | Agents en attente | ✅ |
| GET | /admin/pending-owners | Propriétaires en attente | ✅ |
| ~~GET~~ | ~~/admin/pending-properties~~ | ~~En attente~~ | ❌ **SUPPRIMÉ** |
| POST | /admin/validate/agent/{id} | Valider agent | ✅ |
| POST | /admin/validate/owner/{id} | Valider propriétaire | ✅ |
| POST | /admin/reject/{type}/{id} | Rejeter | ✅ |
| GET | /admin/contracts | Liste contrats | ✅ |
| GET | /admin/transactions | Liste transactions | ✅ |
| GET | /admin/chats | Liste conversations | ✅ |
| GET | /admin/notifications | Centre notifications | ✅ |

### Endpoints Agent
| Méthode | Endpoint | Description | Status |
|---------|----------|-------------|--------|
| GET | /agent/dashboard | Métriques agent | ✅ |
| GET | /agent/properties | Liste propriétés | ✅ |
| POST | /agent/properties | Créer propriété | ✅ |
| GET | /agent/owners | Liste propriétaires | ✅ |
| POST | /agent/owners | Enregistrer propriétaire | ✅ |
| GET | /agent/owners/matricule/{mat} | Vérifier matricule | ✅ |
| GET | /agent/commissions | Commissions | ✅ |
| GET | /agent/territories | Territoires | ✅ |
| GET | /agent/chats | Conversations client | ✅ |

### Endpoints Property (Mis à jour)
| Méthode | Endpoint | Description | Status |
|---------|----------|-------------|--------|
| GET | /properties | Liste publique | ✅ |
| GET | /properties/{id} | Détails | ✅ |
| POST | /properties | Créer (owner) | ✅ |
| PUT | /properties/{id}/occupy | Marquer occupée | ✅ |
| POST | /properties/{id}/inquiere | Envoyer inquiry | ✅ |

> **Note**: Toutes les propriétés sont retournées avec `status: 'approved'` (auto-approuvées) par défaut.

---

## 🔔 SYSTÈME DE NOTIFICATIONS

### Types de Notifications par Rôle

#### Admin (Toutes les activités)
```dart
NotificationTypes.admin = [
  'user.registered',      // Nouvel utilisateur
  'agent.registered',     // Nouvel agent ⚠️ REQUIERT VALIDATION
  'owner.registered',     // Nouveau propriétaire ⚠️ REQUIERT VALIDATION
  'property.created',     // Propriété créée ✅ AUTO-APPROUVÉE (info seulement)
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
  'owner.validated',         // Propriétaire validé par Admin
  'commission.paid',         // Commission reçue
  'property.approved',       // Property approved (info, auto)
];
```

#### Client (Ses activités)
```dart
NotificationTypes.client = [
  'property.occupied',       // Propriété occupée
  'contract.approved',       // Contrat validé
  'message.received',        // Nouveau message
];
```

---

## 🔑 POINTS CLÉS D'IMPLÉMENTATION

### 1. Matricule Obligatoire pour Agents
- **Raison** : Lier propriété à propriétaire existant
- **Validation** : Avant soumission property
- **Recherche** : API dédiée `/owners/matricule/{matricule}`

---

### 2. Système de Statuts (MODIFIÉ - Janvier 2025)

#### AVANT (Validation Manuelle)
| Statut | Signification |
|--------|---------------|
| `pending` | En attente validation Admin |
| `approved` | Validé par Admin (visible) |
| `rejected` | Rejeté par Admin |
| `occupied` | Loué/vendu |
| `available` | Non occupée et validée |

#### APRÈS (Validation Automatique)
| Statut | Signification | Visibilité |
|--------|---------------|------------|
| `approved` | **Auto-approuvée** (par défaut) | Immédiate |
| `occupied` | Loué/vendu | Masquée |
| `rejected` | Rejeté (rare, système) | Masquée |

> **Changement majeur**: Les propriétés sont maintenant **auto-approuvées** dès leur création.

---

### 3. Rôles et Permissions (MIS À JOUR)
| Rôle | Permissions |
|------|-------------|
| Admin | **SUPPRIMÉ**: Validation propriétés<br>**GARDÉ**: Validation Agents & Propriétaires, CRUD total, rapports |
| Agent | Créer propriétés (auto-approuvées), register owners, chat |
| Owner | Créer ses propriétés (auto-approuvées), chat |
| Client | Consulter, réserver, occuper, chat |

---

## 📝 RÈGLES MÉTIER ESSENTIELLES

### Règle 1 : Enregistrement Propriétaire (SANS CHANGEMENT)
```
SI Agent vérifie téléphone/néant
  ET propriétaire EXISTE
  ALORS pre-remplir formulaire ET proposer association
  SINON créer nouveau propriétaire
FINSI
```

### Règle 2 : Création Propriété (MODIFIÉE)
```
SI type_utilisateur = Agent
  ALORS matricule_obligatoire = VRAI
       propriétaire_trouvé != NULL
       propriété_auto_approuvée = VRAI  // CHANGEMENT: plus de pending
FINSI

SI type_utilisateur = Owner
  ALORS propriété_auto_approuvée = VRAI  // CHANGEMENT: plus de pending
FINSI
```

### Règle 3 : Occupation Propriété (SANS CHANGEMENT)
```
SI Client manifeste intérêt
  ET discussion avec Agent/Propriétaire
  ALORS upload contrat
       changement statut propriété -> 'occupied'
       propriété masquée de la liste 'disponibles'
FINSI
```

### Règle 4 : Validation Admin (MODIFIÉE)
```
// AVANT:
TOUTE nouvelle propriété attendait validation Admin
statut_initial = 'pending'

// APRÈS:
PROPRIÉTÉS: Auto-approuvées, pas de validation Admin requise
AGENTS: Validation Admin requise (statut initial = 'pending')
PROPRIÉTAIRES: Validation Admin requise (statut initial = 'pending')
```

---

## 🔄 FLUX DE DONNÉES - AVANT vs APRÈS

### Diagramme AVANT (Validation Manuelle)
```
                    ┌─────────────┐
                    │ Agent/Owner │
                    └──────┬──────┘
                           │
                           ▼
                   [Status: pending]
                           │
           ┌───────────────┼───────────────┐
           │               │               │
           ▼               ▼               ▼
    ┌────────────┐  ┌────────────┐  ┌────────────┐
    │ En attente │  │ En attente │  │ En attente │
    │   Admin    │  │   Admin    │  │   Admin    │
    └─────┬──────┘  └─────┬──────┘  └─────┬──────┘
          │               │               │
          ▼               ▼               ▼
    ┌────────────┐  ┌────────────┐  ┌────────────┐
    │ Validé     │  │ Rejeté     │  │ En attente │
    │ Visible ✓  │  │ Caché ✗    │  │ Caché ✗    │
    └────────────┘  └────────────┘  └────────────┘
```

### Diagramme APRÈS (Validation Automatique)
```
                    ┌─────────────┐
                    │ Agent/Owner │
                    └──────┬──────┘
                           │
                           ▼
              [Status: approved] ← AUTO-APPROUVÉE
                           │
                           │ Propriété immédiatement visible
                           ▼
              ┌─────────────────────────┐
              │   Liste clients ✓       │
              │   Dashboard Agent ✓     │
              │   Recherche ✓           │
              └─────────────────────────┘
                           │
                           ▼
              ┌─────────────────────────┐
              │   Admin notifié (info)  │
              │   Pas d'action requise  │
              └─────────────────────────┘
```

---

## 📊 IMPACT DE LA VALIDATION AUTOMATIQUE

### Avant vs Après - Comparaison

| Aspect | Avant | Après | Impact |
|--------|-------|-------|--------|
| Temps avant visibilité | 1-24h (varie) | Immédiat | ⚡ **Rapidité** |
| Charge Admin | Haute (valide propriétés) | Réduite (valide agents/owners) | 👤 **Efficacité** |
| Expérience Agent | Frustration attente | Satisfaction immédiate | 😊 **UX** |
| Expérience Client | Propriétés manquantes | Plus de choix | 📈 **Business** |
| Complexité code | validateProperty(), rejectProperty() | Simplifié | 🔧 **Maintenance** |

---

## 📄 DOCUMENTATION COMPLÉMENTAIRE

Pour plus de détails, consulter :
- `PROJECT_PLAN.md` - Planification globale
- `BRAINSTORM_PLAN_COMPREHENSIVE.md` - Plan brainstormé
- `TODO_AGENT_SECTION_COMPLETE.md` - Tâches Agent
- `TODO_AUTO_VALIDATION_PROPERTIES.md` - Plan auto-validation
- `BACKEND_CONFORMITY_REQUIREMENTS.md` - Conformité Backend
- `lib/features/*/screens/` - Implémentations détaillées

---

*Document généré automatiquement - Dernière mise à jour: Janvier 2025*
*Application: Orizon Mobile - Framework: Flutter*

