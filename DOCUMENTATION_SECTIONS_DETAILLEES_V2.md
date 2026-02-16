# Documentation Détaillée des Sections - Orizon Mobile App

## 📋 Vue d'Ensemble

Ce document décrit en détail toutes les sections de l'application Orizon, leurs fonctionnalités, et les modifications apportées (notamment l'auto-validation des propriétés en Janvier 2025).

---

## 👥 SECTION ADMIN

### 1.1 Tableau de Bord Admin (`admin_dashboard_screen.dart`)

#### Fonctionnalités Principales

| Élément | Description |
|---------|-------------|
| **En-tête** | Message de bienvenue, notifications, menu paramètres |
| **Métriques Header** | Total utilisateurs, propriétés, agents |
| **Stats Grid** | Utilisateurs actifs, propriétés validées, agents actifs, propriétaires |
| **Validations** | Agents en attente, Propriétaires en attente (PROPRIÉTÉS SUPPRIMÉES) |
| **Actions Rapides** | Utilisateurs, Propriétés, Conversations, Retraits |
| **Outils** | Création propriétés directe |

#### Modifications Janvier 2025 (Auto-Validation)

**AVANT:**
```dart
GridView.count(
  crossAxisCount: 3,
  children: [
    _buildValidationActionCard(title: 'Agents en Attente', ...),
    _buildValidationActionCard(title: 'Propriétaires en Attente', ...),
    _buildValidationActionCard(title: 'Propriétés en Attente', ...),  // ⛔ SUPPRIMÉ
  ],
);
```

**APRÈS:**
```dart
GridView.count(
  crossAxisCount: isMobile ? 1 : 2,  // Changé de 3 à 2
  children: [
    _buildValidationActionCard(title: 'Agents en Attente', ...),
    _buildValidationActionCard(title: 'Propriétaires en Attente', ...),
    // Propriétés auto-approuvées - plus besoin de validation
  ],
);
```

#### Données du Dashboard
```dart
// Données affichées
'dashboard': {
  'total_users': int,
  'total_agents': int,
  'total_owners': int,
  'total_properties': int,
  'pending_agents': int,      // ⚠️ REQUIERT VALIDATION
  'pending_owners': int,      // ⚠️ REQUIERT VALIDATION
  // 'pending_properties': int,  // ⛔ SUPPRIMÉ - auto-approuvé
}
```

---

### 1.2 Gestion des Utilisateurs (`admin_users_screen.dart`)

#### Fonctionnalités
| Fonctionnalité | Description |
|----------------|-------------|
| **Liste paginée** | Affichage de tous les utilisateurs |
| **Tri par type** | Agents, Propriétaires, Clients |
| **Recherche** | Par nom, email, téléphone |
| **Actions** | Profil détaillé, Historique activités, Rapport PDF |

#### Endpoints API
```
GET    /admin/users              - Liste utilisateurs
GET    /admin/users/{id}         - Détails utilisateur
GET    /admin/users/{id}/report  - Génération PDF
POST   /admin/users/{id}/ban     - Bannir utilisateur
POST   /admin/users/{id}/unban   - Réactiver utilisateur
```

---

### 1.3 Gestion des Propriétés (`admin_all_properties_screen.dart`)

#### Fonctionnalités
| Fonctionnalité | Description |
|----------------|-------------|
| **Liste complète** | Grid/List view avec pagination |
| **Tri par date** | Plus récent au plus ancien |
| **Filtrage** | Par statut (approved, rejected) - **plus de 'pending'** |
| **Statut occupation** | isOccupied: true/false |
| **Recherche** | Par titre, adresse, ville |

> **Note**: Le filtre `pending` a été supprimé car les propriétés sont maintenant auto-approuvées.

---

### 1.4 Supervision des Conversations (`admin_all_conversations_screen.dart`)

#### Fonctionnalités
| Fonctionnalité | Description |
|----------------|-------------|
| **Vue en cards** | En-tête: Client + Agent/Propriétaire |
| **Recherche** | Par nom de participant |
| **Lecture seule** | Consultation sans intervention |
| **Filtres** | Par date, type de conversation |
| **Statistiques** | Nombre de messages, dernière activité |

---

### 1.5 Gestion des Contrats (`admin_contracts_screen.dart`)

#### Fonctionnalités
| Fonctionnalité | Description |
|----------------|-------------|
| **Liste contrats** | Uploadés lors de l'occupation |
| **Archivage** | Consultation et classement |
| **Statut** | pending / active / expired |
| **Recherche** | Par numéro, client, propriété |

---

### 1.6 Centre de Notifications Admin

#### Types de Notifications (AVANT vs APRÈS)

| Événement | Avant | Après | Action Requise |
|-----------|-------|-------|----------------|
| Nouvel agent | Valider ⏳ | Valider ⏳ | ✅ Obligatoire |
| Nouveau propriétaire | Valider ⏳ | Valider ⏳ | ✅ Obligatoire |
| Propriété créée | Valider ⏳ | Info uniquement ℹ️ | ⛔ Plus d'action |
| Occupation validée | Info ℹ️ | Info ℹ️ | ℹ️ Info |
| Transaction | Info ℹ️ | Info ℹ️ | ℹ️ Info |

---

## 🧑‍💼 SECTION AGENT

### 2.1 Tableau de Bord Agent (`agent_dashboard_screen.dart`)

#### Fonctionnalités Principales

| Élément | Description |
|---------|-------------|
| **Message bienvenue** | Bonjour, [Nom Agent] |
| **Stats Row 1** | Total, Disponibles |
| **Stats Row 2** | Occupées, Commissions |
| **Actions Rapides** | 7 actions disponibles |

#### Modifications Janvier 2025 (Stats)

**AVANT (4 cards):**
```dart
Row(
  children: [
    Expanded(child: _buildStatCard(title: 'Propriétés', ...)),
    Expanded(child: _buildStatCard(title: 'En Attente', ...)),  // ⛔ SUPPRIMÉ
  ],
),
Row(
  children: [
    Expanded(child: _buildStatCard(title: 'Validées', ...)),    // ⛔ SUPPRIMÉ
    Expanded(child: _buildStatCard(title: 'Rejetées', ...)),    // ⛔ SUPPRIMÉ
  ],
),
```

**APRÈS (4 cards):**
```dart
Row(
  children: [
    Expanded(child: _buildStatCard(
      icon: Icons.home_work,
      title: 'Total',
      value: agentProvider.totalProperties.toString(),
      color: Colors.blue,
    )),
    Expanded(child: _buildStatCard(
      icon: Icons.check_circle,
      title: 'Disponibles',
      value: agentProvider.availableProperties.toString(),
      color: Colors.green,
    )),
  ],
),
Row(
  children: [
    Expanded(child: _buildStatCard(
      icon: Icons.home,
      title: 'Occupées',
      value: agentProvider.occupiedProperties.toString(),
      color: Colors.orange,
    )),
    Expanded(child: _buildStatCard(
      icon: Icons.attach_money,
      title: 'Commissions',
      value: '${_formatCurrency(...)}',
      color: Colors.purple,
    )),
  ],
),
```

#### Actions Rapides Agent

| Action | Écran Destination | Description |
|--------|-------------------|-------------|
| **Mes Propriétés** | `AgentPropertiesScreen` | Gérer ses propriétés |
| **Ajouter Propriété** | `CreatePropertyScreen` | Créer nouvelle annonce |
| **Mes Commissions** | `AgentCommissionsScreen` | Voir gains et paiements |
| **Mes Territoires** | `AgentTerritoriesScreen` | Gérer zones géographiques |
| **Enregistrer Propriétaire** | `RegisterOwnerScreen` | Ajouter nouveau propriétaire |
| **Messages** | `ChatListScreen` | Conversations clients |
| **Mes Performances** | `AgentPerformanceScreen` | Statistiques détaillées |

---

### 2.2 Enregistrement d'un Propriétaire (`register_owner_screen.dart`)

#### Logique Métier

```
┌─────────────────────────────────────────────────────────────┐
│                 FLUX D'ENREGISTREMENT PROPRIÉTAIRE           │
├─────────────────────────────────────────────────────────────┤
│  1. Agent saisit le numéro de téléphone                      │
│  2. Système vérifie si le propriétaire existe                │
│     ├─→ EXISTE : Affiche détails, pré-remplit form           │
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
│     ├── Vérification champs obligatoires                     │
│     ├── Appel API POST /agent/owners                         │
│     ├── Si existant : Association                            │
│     └── Si nouveau : Création compte                         │
│  5. Notification Admin                                       │
│     └── Propriétaire en ATTENTE de validation                │
└─────────────────────────────────────────────────────────────┘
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

#### Logique Métier

```
┌─────────────────────────────────────────────────────────────┐
│              FLUX DE CRÉATION PROPRIÉTÉ (AGENT)              │
├─────────────────────────────────────────────────────────────┤
│  1. VÉRIFICATION MATRICULE (OBLIGATOIRE)                     │
│     ├── Saisie du matricule                                  │
│     ├── Vérification via API                                 │
│     ├── Si valide : Propriétaire trouvé → CONTINUE           │
│     └── Si invalide : ERREUR, BLOQUÉ                        │
│                                                                 │
│  2. INFORMATIONS PROPRIÉTÉ                                   │
│     ├── Type catalogue * (residential/commercial/project)    │
│     ├── Type propriété * (apartment/maison/villa/studio)     │
│     ├── Type opération * (rent/sale/lease/reservation)       │
│     ├── Titre *                                              │
│     ├── Description *                                        │
│     ├── Prix *                                               │
│     ├── Période prix (monthly/daily/annual)                  │
│     └── État (new/good/average/to_renovate)                  │
│                                                                 │
│  3. LOCALISATION                                             │
│     ├── Adresse *                                            │
│     ├── Ville * (défaut: "Lomé")                             │
│     ├── Région * (défaut: "Maritime")                        │
│     ├── Quartier                                             │
│     ├── Latitude (GPS)                                       │
│     └── Longitude (GPS)                                      │
│                                                                 │
│  4. CARACTÉRISTIQUES                                        │
│     ├── Chambres                                             │
│     ├── Salles de bain                                       │
│     ├── Surface (m²)                                         │
│     └── Étages                                                │
│                                                                 │
│  5. ÉQUIPEMENTS (Multi-sélection)                           │
│     ├── garage, cuisine_equipee, balcon                      │
│     ├── climatisation, piscine, jardin                       │
│     ├── security, elevator, furnished                        │
│     ├── internet, parking, guard, terrasse                   │
│     └── water_included, electricity_included                 │
│                                                                 │
│  6. PHOTOS                                                   │
│     ├── Sélection multiple (maxWidth: 1200, quality: 80)     │
│     └── Upload lors de la soumission                          │
│                                                                 │
│  7. SOUMISSION                                               │
│     ├── Validation formulaire                                │
│     ├── Vérification matricule obligatoire                   │
│     ├── Appel API POST /agent/properties                      │
│     ├── Association property → owner (via matricule)         │
│     └── ⚡ PROPRIÉTÉ IMMÉDIATEMENT VISIBLE (auto-approuvée)  │
└─────────────────────────────────────────────────────────────┘
```

#### Endpoint API
```
POST /agent/properties
Headers: { "Content-Type": "multipart/form-data" }
Body: {
  "catalog_type": "residential",
  "property_type": "apartment",
  "operation_type": "sale",
  "title": string,
  "description": string,
  "price": double,
  "owner_id": int,    // REQUIS pour les agents
  "amenities": string[],
  "photos": File[]
}

Response: {
  "success": true,
  "property": {
    "id": int,
    "title": string,
    "status": "approved",  // ⬅️ AUTO-APPROUVÉ!
    "created_at": "2025-01-15 10:30:00"
  },
  "message": "Propriété créée avec succès! Elle est immédiatement visible."
}
```

---

### 2.4 Gestion des Propriétés Agent (`agent_properties_screen.dart`)

#### Tri et Filtrage

| Onglet | Filtre | Description |
|--------|--------|-------------|
| **Toutes** | status: all | Toutes les propriétés |
| **Occupées** | status: occupied | Propriétés louées/vendues |
| **Non Occupées** | status: free | Propriétés disponibles |

> **Note**: Les filtres "En Attente" et "Validées" ont été supprimés car toutes les propriétés sont auto-approuvées.

---

### 2.5 Chat Agent-Client (`chat_list_screen.dart`)

#### Fonctionnalités

| Fonctionnalité | Description |
|----------------|-------------|
| **Liste conversations** | Format cards avec nom client |
| **Filtres** | Intéressés vs Occupants |
| **Actions** | Consultation, réponse |
| **Statut** | Indicateur lecture/non-lecture |

---

## 🏠 SECTION PROPRIÉTAIRE (OWNER)

### 3.1 Tableau de Bord Propriétaire (`owner_dashboard_screen.dart`)

#### Navigation (Bottom Navigation Bar)

| Onglet | Icon | Description |
|--------|------|-------------|
| **Dashboard** | 📊 | Vue d'ensemble |
| **Propriétés** | 🏠 | Mes propriétés |
| **Transactions** | 💰 | Historique paiements |
| **Agents** | 👥 | Mes agents |
| **Occupants** | 🚶 | Locataires |

#### Statistiques Affichées

| Stat | Description |
|------|-------------|
| **Propriétés** | Nombre total de propriétés |
| **Occupants** | Nombre de locataires actifs |
| **Revenus** | Total des revenus |

#### Actions Rapides

| Action | Description |
|--------|-------------|
| **Ajouter Propriété** | Créer nouvelle propriété |
| **Voir Transactions** | Consulter l'historique financier |

#### Sections Complémentaires

| Section | Description |
|---------|-------------|
| **Transactions Récentes** | Derniers paiements reçus |
| **Occupants Récents** | Derniers locataires |

---

## 👤 SECTION CLIENT (UTILISATEUR)

### 4.1 Tableau de Bord Client (`client_dashboard_screen.dart`)

#### Structure (TabBar)

| Onglet | Description |
|--------|-------------|
| **Propriétés** | Liste des propriétés disponibles |
| **Mes Occupations** | Contrats actifs/en attente |

#### Onglet Propriétés

| Fonctionnalité | Description |
|----------------|-------------|
| **Liste properties** | Propriétés non occupées uniquement |
| **Filtrage** | Automatique: `!p.isOccupied && p.status == 'approved'` |
| **Pull to refresh** | Actualiser la liste |
| **Card property** | Image, titre, localisation, prix, boutons |

#### Onglet Mes Occupations

| Fonctionnalité | Description |
|----------------|-------------|
| **Contrats actifs** | `status == 'active'` |
| **Contrats en attente** | `status == 'pending'` |
| **Card contrat** | Détails du contrat, actions rapides |

#### Actions par Propriété

| Action | Comportement |
|--------|--------------|
| **Consulter** | Ouvre dialogue confirmation → Chat |
| **Détails** | Navigation vers PropertyDetailsScreen |

---

## 📝 LOGIQUE D'OCCUPATION (COMMUNE)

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
│  7. Passage statut propriété → 'occupied'                    │
│  8. Propriété disparaît de la liste "disponibles"           │
└─────────────────────────────────────────────────────────────┘
```

---

## 📡 ARCHITECTURE API - RÉSUMÉ

### Endpoints Admin

| Méthode | Endpoint | Validation Requise |
|---------|----------|-------------------|
| GET | /admin/dashboard | Non |
| GET | /admin/users | Non |
| GET | /admin/properties | Non |
| GET | /admin/pending-agents | Non |
| GET | /admin/pending-owners | Non |
| ~~GET~~ | ~~/admin/pending-properties~~ | ~~SUPPRIMÉ~~ |
| POST | /admin/validate/agent/{id} | Oui |
| POST | /admin/validate/owner/{id} | Oui |
| GET | /admin/contracts | Non |
| GET | /admin/transactions | Non |
| GET | /admin/chats | Non |

### Endpoints Agent

| Méthode | Endpoint | Auto-Approval |
|---------|----------|---------------|
| GET | /agent/dashboard | Non |
| GET | /agent/properties | Non |
| POST | /agent/properties | ✅ Oui |
| POST | /agent/owners | Non (Admin valide) |
| GET | /agent/owners/matricule/{mat} | Non |
| GET | /agent/commissions | Non |
| GET | /agent/chats | Non |

### Endpoints Property (Clients)

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | /properties | Liste publique (status: approved uniquement) |
| GET | /properties/{id} | Détails |
| PUT | /properties/{id}/occupy | Marquer occupée |

---

## 🔔 SYSTÈME DE NOTIFICATIONS

### Admin
| Événement | Type | Action |
|-----------|------|--------|
| Nouvel agent | ⚠️ | Validation requise |
| Nouveau propriétaire | ⚠️ | Validation requise |
| Propriété créée | ℹ️ | Info uniquement |
| Occupation validée | ℹ️ | Info uniquement |

### Agent
| Événement | Type |
|-----------|------|
| Nouveau message client | Notification |
| Occupation validée | Notification |
| Propriétaire validé | Notification |
| Commission reçue | Notification |

### Client
| Événement | Type |
|-----------|------|
| Propriété occupée | Notification |
| Contrat validé | Notification |
| Nouveau message | Notification |

---

## 📊 PROGRESSIONS ET STATUTS

### Système de Statuts (Janvier 2025)

| Statut | Signification | Visibilité | Validation |
|--------|---------------|------------|------------|
| `approved` | Auto-approuvée | Immédiate | Non requise |
| `occupied` | Loué/vendu | Masquée | Non requise |
| `rejected` | Rejeté | Masquée | Rare |

---

## 📄 DOCUMENTATION COMPLÉMENTAIRE

Pour plus de détails, consulter :
- `DOCUMENTATION_SECTIONS_COMPLETE.md` - Documentation complète
- `TODO_AUTO_VALIDATION_PROPERTIES.md` - Plan d'implémentation
- `lib/features/*/screens/` - Implémentations détaillées

---

*Document généré automatiquement - Janvier 2025*
*Application: Orizon Mobile - Framework: Flutter*

