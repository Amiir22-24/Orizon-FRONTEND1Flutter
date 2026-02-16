# 📐 ARCHITECTURE ET LOGIQUE DE L'APPLICATION ORIZON

## 🎯 Vue d'Ensemble

Ce document décrit l'architecture logique de l'application Flutter ORIZON et l'organisation des écrans selon les types d'utilisateurs.

---

## 👥 TYPES D'UTILISATEURS

| Type | Description | Permissions |
|------|-------------|-------------|
| **user** | Utilisateur simple/Client | Consulter propriétés, favorites, chat, notifications |
| **owner** | Propriétaire | + Créer/modifier ses propriétés, voir ses contrats |
| **agent** | Agent immobilier | + Créer propriétés (pour lui ou owners), commissions, territoires |
| **admin** | Administrateur | + Gestion totale: users, validations, propriétés, rapports, transactions |

---

## 🔐 FLUX D'AUTHENTIFICATION

```
┌─────────────────────────────────────────────────────────────┐
│                        SPLASH SCREEN                         │
│                    (Vérification token)                      │
└─────────────────────────┬───────────────────────────────────┘
                          │
            ┌─────────────┴─────────────┐
            │                           │
      Token valide                 Pas de token
            │                           │
            ▼                           ▼
┌───────────────────────┐    ┌───────────────────────┐
│   HOME SCREEN         │    │   LOGIN SCREEN        │
│   (Dashboard selon    │    │   ├── LoginScreen     │
│    type utilisateur)  │    │   ├── ForgotPassword  │
│   └── Navigation      │    │   └── RegisterScreen  │
└───────────────────────┘    └───────────────────────┘
```

---

## 🏠 ÉCRANS PAR TYPE D'UTILISATEUR

### 1. UTILISATEUR NON AUTHENTIFIÉ

| Écran | Route | Description |
|-------|-------|-------------|
| SplashScreen | `/` | Vérification auth |
| LoginScreen | `/login` | Connexion |
| RegisterScreen | `/register` | Inscription |
| ForgotPasswordScreen | `/forgot-password` | Mot de passe oublié |
| HomeScreen | `/home` | Parcourir propriétés |
| SearchScreen | `/search` | Recherche |
| PropertyDetailsScreen | `/property/:id` | Détails propriété |

---

### 2. CLIENT (user)

| Écran | Route | Description |
|-------|-------|-------------|
| ClientDashboardScreen | `/client/dashboard` | Dashboard client |
| FavoritesScreen | `/favorites` | Propriétés favorites |
| NotificationsScreen | `/notifications` | Notifications |
| ChatListScreen | `/chat/list` | Liste conversations |
| ChatDetailScreen | `/chat/:id` | Conversation détaillée |
| ProfileScreen | `/profile` | Modifier profil |

---

### 3. PROPRIÉTAIRE (owner)

| Écran | Route | Description |
|-------|-------|-------------|
| OwnerDashboardScreen | `/owner/dashboard` | Dashboard propriétaire |
| OwnerPropertiesScreen | `/owner/properties` | Mes propriétés |
| CreatePropertyScreen | `/owner/properties/create` | Créer propriété |
| CreatePropertyStepperScreen | `/owner/properties/create/stepper` | Créer avec score ORIZON |
| OccupancyScreen | `/owner/occupancy` | Contrats d'occupation |
| OwnerWithdrawalsScreen | `/owner/withdrawals` | Retraits |
| ProfileScreen | `/profile` | Modifier profil |
| FavoritesScreen | `/favorites` | Favoris |
| NotificationsScreen | `/notifications` | Notifications |
| ChatListScreen | `/chat/list` | Conversations |

#### Propriété Owner - Logique de création:

```
Agent créant pour un owner?
         │
         ├── OUI → create_property_with_owner_screen.dart
         │         └── Matricule OBLIGATOIRE
         │         └── Vérification API: /agent/owners/by-matricule/{matricule}
         │
         └── NON → create_property_screen.dart (Owner créant pour lui-même)
                   OU
                   create_property_stepper_screen.dart (avec score ORIZON)
```

---

### 4. AGENT IMMOBILIER (agent)

| Écran | Route | Description |
|-------|-------|-------------|
| AgentDashboardScreen | `/agent/dashboard` | Dashboard agent |
| AgentPropertiesScreen | `/agent/properties` | Mes propriétés |
| AgentCommissionsScreen | `/agent/commissions` | Mes commissions |
| AgentTerritoriesScreen | `/agent/territories` | Mes territoires |
| AgentPerformanceScreen | `/agent/performance` | Performances |
| RegisterOwnerScreen | `/agent/register-owner` | Enregistrer owner |
| CreatePropertyWithOwnerScreen | `/agent/properties/create/with-owner` | Créer pour owner |
| CreatePropertyScreen | `/agent/properties/create` | Créer pour soi |
| CreatePropertyStepperScreen | `/agent/properties/create/stepper` | Créer avec score |
| NotificationsScreen | `/notifications` | Notifications |
| ChatListScreen | `/chat/list` | Conversations |

#### Propriété Agent - Logique de création:

```
Agent veut créer une propriété?
         │
         ├── Pour LUI-MÊME?
         │       ├── OUI → create_property_screen.dart (simple)
         │       │         OU
         │       │         create_property_stepper_screen.dart (avec score ORIZON)
         │       │
         │       └── NON → create_property_with_owner_screen.dart
         │                   └── Matricule OBLIGATOIRE (pour identifier l'owner)
         │                   └── Bouton "Vérifier" → appel API getOwnerByMatricule()
         │                   └── Card affichant owner trouvé si succès
```

---

### 5. ADMINISTRATEUR (admin)

| Écran | Route | Description |
|-------|-------|-------------|
| AdminDashboardScreen | `/admin/dashboard` | Dashboard admin |
| AdminValidationsScreen | `/admin/validations` | Validations en attente |
| AdminAllPropertiesScreen | `/admin/properties` | Toutes propriétés |
| AdminAgentsScreen | `/admin/agents` | Gestion agents |
| AdminOwnersScreen | `/admin/owners` | Gestion propriétaires |
| AdminUsersScreen | `/admin/users` | Gestion utilisateurs |
| AdminTransactionsScreen | `/admin/transactions` | Transactions |
| AdminTransactionDetailScreen | `/admin/transactions/:id` | Détail transaction |
| AdminContractsScreen | `/admin/contracts` | Contrats |
| AdminContractDetailScreen | `/admin/contracts/:id` | Détail contrat |
| AdminAllConversationsScreen | `/admin/conversations` | Conversations |
| AdminReportsScreen | `/admin/reports` | Rapports |
| AdminUserReportScreen | `/admin/reports/user/:id` | Rapport utilisateur |
| NotificationsScreen | `/notifications` | Notifications |

---

## 📱 NAVIGATION PRINCIPALE

### Bottom Navigation Bar (selon type utilisateur):

```
┌─────────────────────────────────────────────────────────┐
│  🏠 ACCUEIL   │  🔍 RECHERCHE   │  💬 CHAT   │  👤 PROFIL  │
└─────────────────────────────────────────────────────────┘
```

### Drawer Navigation (Hamburger menu):

```
┌──────────────────────┐
│  ☰       ORIZON     │
├──────────────────────┤
│  🏠 Accueil          │
├──────────────────────┤
│  📋 Mes Propriétés   │
├──────────────────────┤
│  ➕ Ajouter Propriété│
├──────────────────────┤
│  💰 Commissions      │  ← Agent uniquement
├──────────────────────┤
│  📊 Performance      │  ← Agent uniquement
├──────────────────────┤
│  🗺️ Territoire       │  ← Agent uniquement
├──────────────────────┤
│  📁 Validations      │  ← Admin uniquement
├──────────────────────┤
│  👥 Utilisateurs     │  ← Admin uniquement
├──────────────────────┤
│  📈 Rapports         │  ← Admin uniquement
├──────────────────────┤
│  🔔 Notifications    │
├──────────────────────┤
│  ⚙️ Paramètres       │
├──────────────────────┤
│  🚪 Déconnexion      │
└──────────────────────┘
```

---

## 🏗️ STRUCTURE DES DOSSIERS

```
lib/
├── app/
│   ├── theme.dart           # Thème et couleurs
│   └── main.dart            # Point d'entrée
├── core/
│   ├── models/              # Modèles de données
│   │   ├── user.dart
│   │   ├── property.dart
│   │   ├── notification.dart
│   │   ├── commission.dart
│   │   └── ...
│   ├── providers/           # State management
│   │   ├── auth_provider.dart
│   │   ├── property_provider.dart
│   │   ├── agent_provider.dart
│   │   └── ...
│   ├── services/            # Services API
│   │   ├── api_service.dart
│   │   ├── auth_service.dart
│   │   ├── property_service.dart
│   │   ├── agent_service.dart
│   │   └── ...
│   └── utils/               # Utilitaires
│       └── property_mapper.dart
├── features/
│   ├── auth/                # Écrans auth
│   │   ├── screens/
│   │   │   ├── login_screen.dart
│   │   │   ├── register_screen.dart
│   │   │   └── ...
│   │   └── widgets/
│   ├── home/                # Écran d'accueil
│   │   ├── screens/
│   │   │   └── home_screen.dart
│   │   └── widgets/
│   │       ├── property_card.dart
│   │       └── category_filter.dart
│   ├── property/            # Propriétés
│   │   ├── screens/
│   │   │   ├── create_property_screen.dart
│   │   │   ├── create_property_with_owner_screen.dart  ← Avec matricule
│   │   │   ├── create_property_stepper_screen.dart
│   │   │   ├── property_details_screen.dart
│   │   │   └── search_screen.dart
│   │   └── widgets/
│   ├── agent/               # Section agent
│   │   ├── screens/
│   │   │   ├── agent_dashboard_screen.dart
│   │   │   ├── agent_commissions_screen.dart
│   │   │   ├── agent_territories_screen.dart
│   │   │   ├── agent_performance_screen.dart
│   │   │   ├── agent_properties_screen.dart
│   │   │   └── register_owner_screen.dart
│   │   └── widgets/
│   ├── owner/               # Section owner
│   │   ├── screens/
│   │   │   ├── owner_dashboard_screen.dart
│   │   │   ├── owner_properties_screen.dart
│   │   │   └── owner_withdrawals_screen.dart
│   │   └── widgets/
│   ├── admin/               # Section admin
│   │   ├── screens/
│   │   │   ├── admin_dashboard_screen.dart
│   │   │   ├── admin_validations_screen.dart
│   │   │   ├── admin_agents_screen.dart
│   │   │   ├── admin_owners_screen.dart
│   │   │   ├── admin_users_screen.dart
│   │   │   ├── admin_transactions_screen.dart
│   │   │   └── ...
│   │   └── widgets/
│   ├── chat/                # Messagerie
│   │   ├── screens/
│   │   │   ├── chat_list_screen.dart
│   │   │   └── chat_detail_screen.dart
│   │   └── widgets/
│   ├── notifications/       # Notifications
│   │   ├── screens/
│   │   │   └── notifications_screen.dart
│   │   └── widgets/
│   │       └── notification_tile.dart
│   └── profile/             # Profil
│       ├── screens/
│       │   └── profile_screen.dart
│       └── widgets/
```

---

## 🔄 FLUX DE CRÉATION DE PROPRIÉTÉ

### Pour un OWNER:

```
1. Owner → Dashboard → "Mes Propriétés"
2. Clic sur "+" ou "Ajouter une propriété"
3. Choix du formulaire:
   ├── Simple → create_property_screen.dart
   │           └── Pas de matricule (propriétaire = utilisateur actuel)
   │
   └── Avec Score → create_property_stepper_screen.dart
                   └── Pas de matricule
                   └── Score ORIZON calculé en temps réel
4. Soumission → API POST /properties
5. Redirect → PropertyDetailsScreen
```

### Pour un AGENT:

```
1. Agent → Dashboard → "Mes Propriétés"
2. Clic sur "+" ou "Ajouter une propriété"
3. Choix:
   ├── "Pour moi" → create_property_screen.dart
   │               └── Pas de matricule
   │               └── owner_id = agent.id
   │
   ├── "Pour un propriétaire" → create_property_with_owner_screen.dart
   │                           └── Matricule REQUIS
   │                           └── Bouton "Vérifier"
   │                           └── Appel API getOwnerByMatricule()
   │                           └── Si trouvé: owner_id = foundOwner.id
   │                           └── Si non trouvé: erreur
   │
   └── "Avec Score ORIZON" → create_property_stepper_screen.dart
                            └── Pas de matricule
                            └── owner_id = agent.id
4. Soumission → API POST /agent/properties
5. Redirect → PropertyDetailsScreen
```

---

## 📋 MATRICULE - FONCTIONNEMENT DÉTAILLÉ

### Backend - Endpoint requis:

```
GET /api/v1/agent/owners/by-matricule/{matricule}
```

### Format de réponse attendu:

```json
{
  "success": true,
  "data": {
    "id": 123,
    "first_name": "Jean",
    "last_name": "Dupont",
    "email": "jean@example.com",
    "phone": "+22890123456",
    "owner_profile": {
      "registration_number": "OWR-2025-001",
      "validation_status": "validated"
    }
  }
}
```

### Frontend - create_property_with_owner_screen.dart:

```dart
// 1. Champ de saisie du matricule
TextFormField(
  controller: _matriculeController,
  decoration: InputDecoration(labelText: 'Matricule du propriétaire *'),
);

// 2. Bouton de vérification
ElevatedButton(
  onPressed: _verifyOwnerByMatricule,
  child: Text('Vérifier'),
);

// 3. Appel API
Future<void> _verifyOwnerByMatricule() async {
  final owner = await _agentService.getOwnerByMatricule(_matriculeController.text);
  
  if (owner != null) {
    setState(() {
      _foundOwner = owner;
      _foundOwnerId = owner.id;  // Utilisé pour owner_id dans la requête
      _matriculeError = null;
    });
  } else {
    setState(() {
      _matriculeError = 'Aucun propriétaire trouvé avec ce matricule';
      _foundOwner = null;
      _foundOwnerId = null;
    });
  }
}

// 4. Envoi des données
final propertyData = {
  // ... autres champs
  'owner_id': _foundOwnerId,  // ID du propriétaire trouvé
};
```

---

## 📊 SCORE ORIZON (create_property_stepper_screen.dart)

Le score ORIZON est calculé en temps réel dans le stepper:

| Catégorie | Score Max | Critères |
|-----------|-----------|----------|
| **Confort** | 45 pts | Type murs, toit, fenêtres, sol, eau, électricité, clim |
| **Sécurité** | 18 pts | Type sécurité, clôture |
| **Accessibilité** | 18 pts | Type quartier, valeur marché |
| **Gestion** | 5 pts | Service gestion disponible |

### Conversion en étoiles:

| Score | Étoiles | Label |
|-------|---------|-------|
| 100+ | ★★★★★ | Premium |
| 75-99 | ★★★★☆ | Haut standing |
| 50-74 | ★★★☆☆ | Standard |
| 25-49 | ★★☆☆☆ | Économique |
| 0-24 | ★☆☆☆☆ | Basique |

---

## ✅ CHECKLIST DE VALIDATION

### Avant de déployer:

- [ ] Endpoint `/agent/owners/by-matricule/{matricule}` implémenté backend
- [ ] Frontend appelle correctement l'endpoint dans `create_property_with_owner_screen.dart`
- [ ] Gestion d'erreur (matricule non trouvé, erreur réseau)
- [ ] Visualisation du owner trouvé (card avec nom, email)
- [ ] Bouton "Vérifier" désactivé pendant le chargement
- [ ] Validation: Pas de soumission sans matricule vérifié pour agents créant pour owners
- [ ] Score ORIZON fonctionne dans le stepper
- [ ] Navigation cohérente entre les écrans
- [ ] Routes bien définies dans le router

---

*Document généré le: 2025*
*Projet: ORIZON - Application Immobilière Flutter*

