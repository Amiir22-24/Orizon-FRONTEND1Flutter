# 📋 PLAN D'IMPLÉMENTATION COMPLET - TABLEAUX DE BORD ORIZON IMMO

## 📊 Vue d'Ensemble du Projet

Ce document détaille le plan complet pour implémenter toutes les fonctionnalités des tableaux de bord pour les 4 types d'utilisateurs: Admin, Agent, Propriétaire, et Client.

---

## 📑 TABLE DES MATIÈRES

1. [PHASE 1: ADMIN DASHBOARD](#phase-1-admin-dashboard)
2. [PHASE 2: AGENT DASHBOARD](#phase-2-agent-dashboard)
3. [PHASE 3: PROPRIÉTAIRE DASHBOARD](#phase-3-propriétaire-dashboard)
4. [PHASE 4: CLIENT DASHBOARD](#phase-4-client-dashboard)
5. [PHASE 5: FONCTIONNALITÉS COMMUNES](#phase-5-fonctionnalités-communes)
6. [DÉPENDANCES & CONFIGURATION](#dépendances--configuration)
7. [STRUCTURE DES FICHIERS](#structure-des-fichiers)
8. [SUIVI D'AVANCEMENT](#suivi-davancement)

---

## PHASE 1: ADMIN DASHBOARD

### 1.1 Gestion des Utilisateurs

#### 1.1.1 Écran Liste Utilisateurs (`admin_users_screen.dart`)
```
Fichiers à créer/modifier:
- lib/features/admin/screens/admin_users_screen.dart (EXISTANT - À ENRICHIR)
- lib/features/admin/screens/admin_user_detail_screen.dart (NOUVEAU)
- lib/features/admin/screens/admin_user_report_screen.dart (EXISTANT - À ENRICHIR)

Fonctionnalités:
├── Onglets de filtrage par type:
│   ├── Agents (onglets Agents)
│   ├── Propriétaires (onglets Propriétaires)
│   └── Utilisateurs/Clients (onglets Clients)
│
├── Liste avec cartes utilisateurs:
│   ├── Avatar avec initiale
│   ├── Nom complet
│   ├── Email
│   ├── Téléphone
│   ├── Statut (actif/banni/en attente)
│   └── Date d'inscription
│
├── Recherche par nom, email, téléphone
│
└── Actions:
    ├── Clic sur utilisateur → Profil détaillé
    └── Bouton générer rapport PDF
```

#### 1.1.2 Écran Détail Utilisateur (`admin_user_detail_screen.dart`)
```
Fonctionnalités:
├── En-tête profil:
│   ├── Photo avatar
│   ├── Nom complet
│   ├── Matricule (pour propriétaires)
│   └── Statut du compte
│
├── Sections d'information:
│   ├── Informations personnelles
│   ├── Activités récentes
│   ├── Propriétés créées (si agent/propriétaire)
│   ├── Transactions effectuées
│   └── Conversations initiées
│
└── Actions:
    ├── Bouton "Générer Rapport PDF"
    └── Bouton "Bannir/Réactiver" (selon statut)
```

#### 1.1.3 Génération Rapport PDF (`admin_user_report_screen.dart`)
```
Fonctionnalités:
├── Informations du rapport:
│   ├── Données personnelles utilisateur
│   ├── Timeline activités
│   ├── Liste propriétés créées
│   ├── Liste transactions
│   └── Liste conversations
│
└── Actions:
    ├── Bouton exporter PDF
    ├── Partager PDF
    └── Imprimer PDF
```

### 1.2 Section Propriétés (Admin)

#### 1.2.1 Écran Liste Propriétés (`admin_all_properties_screen.dart`)
```
Fonctionnalités:
├── Tri:
│   └── Du plus récent au plus ancien (défaut)
│
├── Filtres:
│   ├── Par statut (toutes, disponibles, occupées)
│   └── Par type (appartement, maison, villa, etc.)
│
├── Carte propriété:
│   ├── Photo principale
│   ├── Titre
│   ├── Localisation
│   ├── Prix
│   ├── Badge statut (disponible/occupée)
│   ├── Date de création
│   └── Info propriétaire/agent
│
└── Actions:
    ├── Clic → Voir détails
    └── Admin peut créer propriété (voir 1.5)
```

### 1.3 Centre de Notifications/Activités (Admin)

#### 1.3.1 Écran Fil d'Activités (`admin_activity_feed_screen.dart`)
```
Fonctionnalités:
├── Types d'activités à tracker:
│   ├── property.created (propriété créée)
│   ├── property.deleted (propriété supprimée)
│   ├── user.registered (utilisateur inscrit)
│   ├── property.occupied (propriété occupée)
│   ├── transaction.completed (transaction effectuée)
│   ├── conversation.started (conversation initiée Client↔Agent)
│   └── conversation.started (conversation initiée Client↔Propriétaire)
│
├── Interface:
│   ├── Timeline avec date et heure
│   ├── Icône type d'activité
│   ├── Description activité
│   └── Lien vers élément concerné
│
├── Filtres:
│   ├── Par type d'activité
│   └── Par date (aujourd'hui, semaine, mois)
│
└── Actions:
    └── Clic sur activité → Navigation vers élément
```

#### 1.3.2 Modèle de données Activité (`activity.dart`)
```dart
class Activity {
  final int id;
  final String type; // property.created, user.registered, etc.
  final String description;
  final int? userId;
  final int? propertyId;
  final int? transactionId;
  final int? conversationId;
  final DateTime createdAt;
  final Map<String, dynamic> metadata;
}
```

### 1.4 Supervision des Conversations (Admin)

#### 1.4.1 Écran Conversations (`admin_all_conversations_screen.dart`)
```
Fonctionnalités:
├── Format cards avec:
│   ├── Header: Nom Client + Nom Agent/Propriétaire
│   ├── Aperçu dernier message
│   └── Date dernière activité
│
├── Recherche:
│   ├── Par nom client
│   ├── Par nom agent
│   └── Par nom propriétaire
│
├── Filtres:
│   ├── Toutes conversations
│   ├── Client-Agent uniquement
│   └── Client-Propriétaire uniquement
│
└── Actions:
    └── Clic → Ouvrir conversation (lecture seule, sans intervention)
```

#### 1.4.2 Écran Détail Conversation (Lecture Seule)
```
Fonctionnalités:
├── Historique messages complet
├── Indicateur lecture seule
├── Sans possibilité d'envoyer message
└── Info: "Conversation supervisée par Admin"
```

### 1.5 Création Propriétés (Admin)

#### 1.5.1 Écran Création Propriété Admin
```
Fonctionnalités:
├── Même formulaire que création agent
│   ├── Informations base
│   ├── Localisation (Google Maps)
│   ├── Caractéristiques
│   ├── Équipements
│   └── Photos
│
└── Propriétés auto-approuvées (statut = 'approved')
```

### 1.6 Section Contrats (Admin)

#### 1.6.1 Écran Liste Contrats (`admin_contracts_screen.dart`)
```
Fonctionnalités:
├── Liste contrats d'occupation uploadés:
│   ├── Contrat PDF
│   ├── Info propriété
│   ├── Info client
│   ├── Info propriétaire
│   └── Statut contrat
│
├── Actions:
    ├── Voir contrat
    └── Télécharger contrat
│
└── Filtres:
    ├── Par statut
    └── Par date
```

### 1.7 Cartes Statistiques (Admin Dashboard)

#### 1.7.1 Stats à afficher
```
├── Nombre total propriétés enregistrées
├── Nombre propriétés pas encore occupées (disponibles)
├── Nombre agents en activité
├── Nombre propriétaires
├── Nombre propriétés occupées
└── Nombre transactions effectuées
```

---

## PHASE 2: AGENT DASHBOARD

### 2.1 Section Propriétés (Agent)

#### 2.1.1 Écran Propriétés Agent (`agent_properties_screen.dart`)
```
Fonctionnalités:
├── Deux sections distinctes:
│   ├── Section 1: Propriétés occupées
│   └── Section 2: Propriétés non occupées (disponibles)
│
├── Toggle/onglets pour basculer entre sections
│
└── Carte propriété avec:
    ├── Photos
    ├── Titre
    ├── Localisation
    ├── Prix
    └── Statut occupation
```

### 2.2 Section Chat (Agent)

#### 2.2.1 Écran Liste Chats Agent (`agent_chat_list_screen.dart`)
```
Fonctionnalités:
├── Format grid/cards:
│   └── Header carte: Nom du client
│
├── Une carte par client avec:
│   ├── Nom client
│   ├── Info propriété concernée
│   ├── Aperçu dernier message
│   └── Date dernière activité
│
├── Filtres:
│   ├── Tous les chats
│   ├── Clients intéressés (propriété pas encore occupée)
│   └── Clients occupants (propriété occupée)
│
└── Actions:
    └── Clic → Ouvrir chat avec ce client
```

### 2.3 Section Notifications (Agent)

#### 2.3.1 Écran Notifications Agent (`agent_notifications_screen.dart`)
```
Fonctionnalités:
├── Types notifications:
│   ├── Nouveau message chatbot d'un client
│   └── Validation d'occupation d'une propriété
│
├── Interface:
│   ├── Liste notifications
│   └── Clic → Navigation vers contenu concerné
```

---

## PHASE 3: PROPRIÉTAIRE DASHBOARD

### 3.1 Section Propriétés (Propriétaire)

#### 3.1.1 Écran Propriétés Propriétaire (`owner_properties_screen.dart`)
```
Fonctionnalités:
├── Deux sections distinctes:
│   ├── Section 1: Propriétés non occupées
│   └── Section 2: Propriétés occupées
│
└── Actions sur propriété occupée:
    ├── Clic → Voir profil occupant
    └── Clic → Voir info agent ayant créé la propriété
```

### 3.2 Section Agents (Propriétaire)

#### 3.2.1 Écran Liste Agents (`owner_agents_screen.dart`)
```
Fonctionnalités:
├── Liste agents ayant créé propriétés pour ce propriétaire:
│   ├── Nom agent
│   ├── Nombre propriétés créées
│   └── Photo profil
│
└── Actions:
    └── Clic agent → Liste propriétés créées par cet agent
```

#### 3.2.2 Écran Propriétés par Agent (`owner_agent_properties_screen.dart`)
```
Fonctionnalités:
├── Liste toutes propriétés créées par un agent spécifique
└── Affiche détails de chaque propriété
```

### 3.3 Section Occupants (Propriétaire)

#### 3.3.1 Écran Liste Occupants (`owner_occupants_screen.dart`)
```
Fonctionnalités:
├── Liste tous les clients occupant les propriétés du propriétaire:
│   ├── Nom client
│   ├── Propriété occupée
│   ├── Date début occupation
│   └── Statut contrat
│
└── Actions:
    └── Clic client → Voir profil + propriété occupée
```

### 3.4 Section Transactions (Propriétaire)

#### 3.4.1 Écran Transactions (`owner_transactions_screen.dart`)
```
Fonctionnalités:
├── Affichage transactions TMoney/Flooz:
│   ├── Client effectuant transaction
│   ├── Montant
│   ├── Méthode paiement (TMoney/Flooz)
│   ├── Date/heure
│   └── Statut
│
├── Identification client:
│   ├── Nom complet
│   ├── Téléphone
│   └── Email
│
└── Actions:
    ├── Clic transaction → Détails complets
    └── Info client ayant effectué transaction
```

#### 3.4.2 Écran Détail Transaction
```
Fonctionnalités:
├── Détails transaction:
│   ├── ID transaction
│   ├── Date/heure
│   ├── Montant
│   ├── Méthode paiement
│   └── Statut
│
├── Info client:
│   ├── Nom complet
│   ├── Téléphone
│   ├── Email
│   └── Photo
│
└── Info propriété:
    ├── Titre
    ├── Localisation
    └── Référence contrat
```

### 3.5 Section Chat (Propriétaire)

#### 3.5.1 Écran Liste Chats Propriétaire (`owner_chat_list_screen.dart`)
```
Fonctionnalités:
├── Format cards:
│   └── Header: Nom du client
│
├── Une carte par client occupant:
│   ├── Nom client
│   ├── Propriété occupée
│   └── Aperçu message
│
└── Actions:
    └── Clic → Ouvrir chat avec ce client
```

### 3.6 Section Notifications (Propriétaire)

#### 3.6.1 Écran Notifications Propriétaire (`owner_notifications_screen.dart`)
```
Fonctionnalités:
├── Types notifications:
│   ├── Envoi message chatbot par un client
│   └── Validation occupation propriété
│
└── Navigation vers contenu concerné
```

---

## PHASE 4: CLIENT DASHBOARD

### 4.1 Section Propriétés (Client)

#### 4.1.1 Écran Propriétés Client (`client_dashboard_screen.dart`)
```
Fonctionnalités:
├── Liste propriétés non occupées uniquement:
│   └── Filter: !p.isOccupied && p.status == 'approved'
│
├── Système de filtrage:
│   ├── Recherche par nom lieu
│   ├── Localisation Google Maps (5-10 km)
│   └── Filtre par structures/équipements:
│       ├── WiFi
│       ├── Parking
│       ├── Piscine
│       ├── Climatisation
│       └── Etc.
│
└── Actions par propriété:
    ├── Bouton discussion avec agent
    ├── Mettre en favori
    └── Voir détails
```

#### 4.1.2 Écran Filtre Propriétés (`client_properties_filter_screen.dart`)
```
Fonctionnalités:
├── Filtres disponibles:
│   ├── Type propriété (appartement, maison, etc.)
│   ├── Prix min/max
│   ├── Nombre chambres
│   └── Équipements (multi-sélection)
│
├── Recherche localisation:
│   ├── Saisie nom lieu
│   └── Rayon Google Maps (5-10 km)
│
└── Bouton appliquer filtres
```

### 4.2 Section Favoris (Client)

#### 4.2.1 Écran Favoris (`favorites_screen.dart`)
```
Fonctionnalités:
├── Liste propriétés mises en favori:
│   └── Filter: propriétés favorites ET non occupées
│
├── Mise à jour automatique:
│   └── Si propriété favorite occupée → Retirer de liste
│
└── Actions:
    ├── Clic propriété → Voir détails
    └── Retirer favoris
```

### 4.3 Section Notifications (Client)

#### 4.3.1 Écran Notifications Client (`client_notifications_screen.dart`)
```
Fonctionnalités:
├── Types notifications:
│   ├── Nouveau message chatbot
│   ├── Occupation propriété validée
│   ├── Propriété favorite occupée (supprimée des favoris)
│   └── Transaction réussie vers propriétaire
│
└── Actions:
    └── Navigation vers contenu concerné
```

### 4.4 Section Transactions (Client)

#### 4.4.1 Écran Transactions Client (`client_transactions_screen.dart`)
```
Fonctionnalités:
├── Effectuer transaction:
│   ├── TMoney
│   └── Flooz
│
├── Infos requises:
│   ├── Montant
│   ├── Numéro destinataire (propriétaire)
│   └── Référence propriété
│
└── Génération automatique reçu après transaction
```

#### 4.4.2 Écran Reçus (`client_receipts_screen.dart`)
```
Fonctionnalités:
├── Liste reçus générés:
│   └── Tri: plus récent au plus ancien
│
├── Info reçu:
│   ├── ID transaction
│   ├── Date/heure
│   ├── Montant
│   ├── Méthode paiement
│   ├── Info propriétaire
│   └── Info propriété
│
└── Actions:
    ├── Voir détail
    └── Télécharger PDF
```

### 4.5 Section Chat (Client)

#### 4.5.1 Écran Liste Chats Client (`client_chat_list_screen.dart`)
```
Fonctionnalités:
├── Format cards:
│   └── Header: Nom agent + Détails propriété
│
├── Une carte par agent:
│   ├── Nom agent
│   ├── Propriété concernée
│   └── Aperçu message
│
├── Après occupation propriété:
│   ├── Ajouter chat avec Agent
│   ├── Ajouter chat avec Propriétaire
│   └── Ajouter chat avec Admin
│
└── Actions:
    └── Clic → Ouvrir conversation
```

#### 4.5.2 Bouton Discussion sur Propriété
```
Fonctionnalités:
├── Bouton sur carte propriété
├── Ouvre conversation avec agent de la propriété
└── Nouveau chat ou chat existant
```

### 4.6 Section Aide (Client)

#### 4.6.1 Écran Aide Client (`client_help_screen.dart`)
```
Fonctionnalités:
├── Option 1: Chat direct avec Admin
│   └── Ouvre conversation chatbot Admin
│
└── Option 2: Contact WhatsApp
    └── Bouton ouvre WhatsApp avec numéro support
```

---

## PHASE 5: FONCTIONNALITÉS COMMUNES

### 5.1 Inscription avec Matricule Propriétaire

#### 5.1.1 Génération Automatique Matricule
```
Format: PROP-YYYY-XXXXXX

Exemple: PROP-2025-000001

Procédure:
├── Lors inscription propriétaire:
│   └── Générer matricule unique auto-incrémenté
│
└── Afficher matricule sur:
    └── Profil propriétaire
```

### 5.2 Création Propriété avec Google Maps

#### 5.2.1 Intégration Google Maps
```
Fonctionnalités:
├── Remplacement coordonnées géographiques manuelles:
│   └── Sélection lieu via Google Maps Place Picker
│
├── Fonctionnalités:
│   ├── Recherche lieu par nom
│   ├── Sélection point sur carte
│   └── Auto-remplissage adresse
│
└── Dépendances:
    ├── google_maps_flutter
    ├── geocoding
    └── geolocator
```

#### 5.2.2 Champ Matricule Propriétaire
```
Fonctionnalités:
├── Saisie matricule propriétaire lors création propriété:
│   └── Recherche propriétaire via matricule
│
└── Afficher profil propriétaire:
    └── Bouton voir profil propriétaire sur propriété
```

### 5.3 Auto-Validation Propriétés

```
Fonctionnalités:
├── Après enregistrement propriété:
│   └── Statut auto: 'approved' (pas de validation Admin)
│
└── Propriété immédiatement visible:
    └── Tous les clients peuvent voir la propriété
```

### 5.4 Système Étoiles (Rating 1-5)

#### 5.4.1 Calcul Automatique Étoiles
```
Critères d'attribution:

★☆☆☆☆ (1 étoile):
└── Équipements base: électricité, eau

★★☆☆☆ (2 étoiles):
└── Base + 1-2 équipements extra

★★★☆☆ (3 étoiles):
└── Base + 3-4 équipements

★★★★☆ (4 étoiles):
└── Base + 5-6 équipements + bon état

★★★★★ (5 étoiles):
└── Base + tous équipements + excellent état + localisation prime

Formule:
├── Score de base: 1
├── Bonus équipements: +0.5 par équipement
├── Bonus condition: +0.5 si état "neuf" ou "bon"
└── Bonus localisation: +0.5 si zone premium
```

#### 5.4.2 Affichage Étoiles
```
├── Sur carte propriété:
│   └── Afficher ★★★☆☆
│
└── Sur page détails:
    └── Afficher rating + détail calcul
```

### 5.5 Galerie Photos Propriété

```
Fonctionnalités:
├── Défilement automatique si > 1 photo:
│   └── Carousel avec auto-scroll
│
└── Interface:
    ├── Compteur photos (1/5)
    └── Swipe pour naviguer
```

---

## DÉPENDANCES & CONFIGURATION

### pubspec.yaml

```yaml
dependencies:
  # PDF Generation
  flutter_pdfview: ^1.3.1
  pdf: ^3.10.4
  printing: ^5.11.0
  
  # Google Maps
  google_maps_flutter: ^2.5.0
  geocoding: ^2.1.0
  geolocator: ^11.0.0
  
  # Image/Camera
  image_picker: ^1.0.4
  cached_network_image: ^3.3.0
  
  # Date/Time
  intl: ^0.19.0
  
  # URL Launcher (WhatsApp, etc.)
  url_launcher: ^6.2.1
  
  # Local Notifications
  flutter_local_notifications: ^16.3.0
  
  # File Handling
  path_provider: ^2.1.1
  open_file: ^3.3.2
  
  # HTTP/Network
  dio: ^5.4.0
```

### Configuration Android (android/app/build.gradle)

```gradle
android {
    defaultConfig {
        minSdkVersion 21
    }
}

dependencies {
    implementation 'com.google.android.gms:play-services-maps:18.2.0'
    implementation 'com.google.android.gms:play-services-location:21.0.1'
}
```

---

## STRUCTURE DES FICHIERS

```
lib/
├── core/
│   ├── models/
│   │   ├── activity.dart (NOUVEAU)
│   │   └── admin_report.dart (EXISTANT - À ENRICHIR)
│   ├── providers/
│   │   ├── activity_provider.dart (NOUVEAU)
│   │   └── admin_provider.dart (EXISTANT - À ENRICHIR)
│   ├── services/
│   │   ├── activity_service.dart (NOUVEAU)
│   │   └── admin_service.dart (EXISTANT - À ENRICHIR)
│   └── utils/
│       └── property_rating_calculator.dart (EXISTANT)
│
├── features/
│   ├── admin/
│   │   ├── screens/
│   │   │   ├── admin_user_detail_screen.dart (NOUVEAU)
│   │   │   ├── admin_activity_feed_screen.dart (NOUVEAU)
│   │   │   └── admin_all_conversations_screen.dart (EXISTANT - À ENRICHIR)
│   │   └── widgets/
│   │       └── activity_tile.dart (NOUVEAU)
│   │
│   ├── agent/
│   │   ├── screens/
│   │   │   ├── agent_chat_list_screen.dart (NOUVEAU)
│   │   │   └── agent_notifications_screen.dart (NOUVEAU)
│   │   └── widgets/
│   │       └── chat_card.dart (NOUVEAU)
│   │
│   ├── owner/
│   │   ├── screens/
│   │   │   ├── owner_agents_screen.dart (NOUVEAU)
│   │   │   ├── owner_agent_properties_screen.dart (NOUVEAU)
│   │   │   ├── owner_occupants_screen.dart (NOUVEAU)
│   │   │   ├── owner_transactions_screen.dart (NOUVEAU)
│   │   │   ├── owner_transaction_detail_screen.dart (NOUVEAU)
│   │   │   ├── owner_chat_list_screen.dart (NOUVEAU)
│   │   │   └── owner_notifications_screen.dart (NOUVEAU)
│   │   └── widgets/
│   │       ├── transaction_card.dart (NOUVEAU)
│   │       └── occupant_card.dart (NOUVEAU)
│   │
│   ├── client/
│   │   ├── screens/
│   │   │   ├── client_properties_filter_screen.dart (NOUVEAU)
│   │   │   ├── client_notifications_screen.dart (NOUVEAU)
│   │   │   ├── client_transactions_screen.dart (NOUVEAU)
│   │   │   ├── client_receipts_screen.dart (NOUVEAU)
│   │   │   ├── client_chat_list_screen.dart (NOUVEAU)
│   │   │   └── client_help_screen.dart (NOUVEAU)
│   │   └── widgets/
│   │       ├── filter_chip_widget.dart (NOUVEAU)
│   │       └── property_filter.dart (NOUVEAU)
│   │
│   └── property/
│       ├── screens/
│       │   └── create_property_screen.dart (EXISTANT - À ENRICHIR)
│       └── widgets/
│           └── google_maps_picker.dart (NOUVEAU)
```

---

## SUIVI D'AVANCEMENT

### PHASE 1: ADMIN DASHBOARD
| Fonctionnalité | Statut | Priorité |
|----------------|--------|----------|
| Gestion utilisateurs (liste + détails) | ⏳ À faire | Haute |
| Génération rapport PDF utilisateur | ⏳ À faire | Haute |
| Liste propriétés (tri date) | ⏳ À faire | Haute |
| Fil d'activités notifications | ⏳ À faire | Haute |
| Supervision conversations (lecture seule) | ⏳ À faire | Moyenne |
| Création propriétés Admin | ⏳ À faire | Moyenne |
| Liste contrats | ⏳ À faire | Moyenne |
| Cartes statistiques dashboard | ⏳ À faire | Haute |

### PHASE 2: AGENT DASHBOARD
| Fonctionnalité | Statut | Priorité |
|----------------|--------|----------|
| Section propriétés occupées/disponibles | ⏳ À faire | Haute |
| Liste chats avec clients (format cards) | ⏳ À faire | Haute |
| Notifications Agent | ⏳ À faire | Moyenne |

### PHASE 3: PROPRIÉTAIRE DASHBOARD
| Fonctionnalité | Statut | Priorité |
|----------------|--------|----------|
| Section propriétés occupées/disponibles | ⏳ À faire | Haute |
| Liste agents + propriétés par agent | ⏳ À faire | Haute |
| Liste occupants + profils | ⏳ À faire | Haute |
| Transactions TMoney/Flooz + détails client | ⏳ À faire | Haute |
| Liste chats avec clients occupants | ⏳ À faire | Moyenne |
| Notifications Propriétaire | ⏳ À faire | Moyenne |

### PHASE 4: CLIENT DASHBOARD
| Fonctionnalité | Statut | Priorité |
|----------------|--------|----------|
| Liste propriétés + filtres (équipements) | ⏳ À faire | Haute |
| Recherche Google Maps (5-10 km) | ⏳ À faire | Haute |
| Favoris + notification occupation | ⏳ À faire | Haute |
| Transactions TMoney/Flooz + reçus PDF | ⏳ À faire | Haute |
| Liste chats agents + propriété | ⏳ À faire | Haute |
| Bouton discussion sur propriété | ⏳ À faire | Haute |
| Aide: Chat Admin + WhatsApp | ⏳ À faire | Moyenne |

### PHASE 5: FONCTIONNALITÉS COMMUNES
| Fonctionnalité | Statut | Priorité |
|----------------|--------|----------|
| Matricule propriétaire auto-généré | ⏳ À faire | Haute |
| Google Maps intégration création | ⏳ À faire | Haute |
| Auto-validation propriétés | ⏳ À faire | Haute |
| Système étoiles automatique | ⏳ À faire | Haute |
| Galerie photos auto-scroll | ⏳ À faire | Moyenne |

---

## NOTES

- **Légende Statut**: ⏳ À faire | 🔄 En cours | ✅ Terminé
- **Priorité**: Haute (blocker) | Moyenne (important) | Basse (nice to have)
- Ce plan est évolutif et peut être ajusté selon les retours

---

*Document généré automatiquement*
*Application: Orizon Immo Mobile*
*Framework: Flutter*

