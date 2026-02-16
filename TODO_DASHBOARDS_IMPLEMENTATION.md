# TODO - Implémentation Complète Tableaux de Bord Orizon Immo

## 📋 SUIVI D'AVANCEMENT

### PHASE 1: ADMIN DASHBOARD

| Fonctionnalité | Fichiers | Statut | Notes |
|----------------|----------|--------|-------|
| **1.1 Gestion Utilisateurs** | | | |
| Liste utilisateurs par type | admin_users_screen.dart | ⏳ À faire | Enrichir avec onglets Agent/Owner/Client |
| Détail utilisateur | admin_user_detail_screen.dart | ⏳ À faire | Créer - profil + activités + rapport PDF |
| Rapport PDF | admin_user_report_screen.dart | ⏳ À faire | Enrichir - inclure timeline activités |
| **1.2 Section Propriétés** | | | |
| Liste triée par date | admin_all_properties_screen.dart | ⏳ À faire | Ajouter tri date |
| **1.3 Notifications/Activités** | | | |
| Fil d'activités | admin_activity_feed_screen.dart | ⏳ À faire | Créer - tracker: property.created, user.registered, etc. |
| Modèle Activity | core/models/activity.dart | ⏳ À faire | Créer - type, description, metadata |
| Service Activity | core/services/activity_service.dart | ⏳ À faire | Créer - CRUD activités |
| Provider Activity | core/providers/activity_provider.dart | ⏳ À faire | Créer - état activités |
| **1.4 Conversations** | | | |
| Supervision chats | admin_all_conversations_screen.dart | ⏳ À faire | Enrichir - format cards, recherche |
| Recherche conversations | admin_conversation_search_screen.dart | ⏳ À faire | Créer - search by name |
| **1.5 Création Propriétés** | | | |
| Création Admin | create_property_screen.dart | ⏳ À faire | Ajouter permission Admin |
| **1.6 Contrats** | | | |
| Liste contrats | admin_contracts_screen.dart | ⏳ À faire | Existant - vérifier complétude |
| Détail contrat | admin_contract_detail_screen.dart | ⏳ À faire | Existant |
| **1.7 Stats Dashboard** | | | |
| Cartes statistiques | admin_dashboard_screen.dart | ⏳ À faire | Ajouter: total props, dispo, occupés, agents, propriétaires, transactions |

---

### PHASE 2: AGENT DASHBOARD

| Fonctionnalité | Fichiers | Statut | Notes |
|----------------|----------|--------|-------|
| **2.1 Section Propriétés** | | | |
| Propriétés occupées | agent_properties_screen.dart | ⏳ À faire | Séparer occupées/disponibles |
| Propriétés disponibles | agent_properties_screen.dart | ⏳ À faire | Avec toggle/tabs |
| **2.2 Section Chat** | | | |
| Liste chats clients | agent_chat_list_screen.dart | ⏳ À faire | Créer - format cards, header nom client |
| Filtres | agent_chat_list_screen.dart | ⏳ À faire | Intéressés vs Occupants |
| **2.3 Notifications** | | | |
| Notifications Agent | agent_notifications_screen.dart | ⏳ À faire | Créer - messages clients, occupation |

---

### PHASE 3: PROPRIÉTAIRE DASHBOARD

| Fonctionnalité | Fichiers | Statut | Notes |
|----------------|----------|--------|-------|
| **3.1 Section Propriétés** | | | |
| Propriétés occupées | owner_properties_screen.dart | ⏳ À faire | Avec info occupant + agent |
| Propriétés disponibles | owner_properties_screen.dart | ⏳ À faire | Séparer occupées/disponibles |
| **3.2 Section Agents** | | | |
| Liste agents | owner_agents_screen.dart | ⏳ À faire | Créer |
| Propriétés par agent | owner_agent_properties_screen.dart | ⏳ À faire | Créer |
| **3.3 Section Occupants** | | | |
| Liste occupants | owner_occupants_screen.dart | ⏳ À faire | Créer - avec profils + propriétés |
| **3.4 Section Transactions** | | | |
| Transactions TMoney/Flooz | owner_transactions_screen.dart | ⏳ À faire | Enrichir - avec identités clients |
| Détail transaction | owner_transaction_detail_screen.dart | ⏳ À faire | Créer |
| **3.5 Section Chat** | | | |
| Liste chats occupants | owner_chat_list_screen.dart | ⏳ À faire | Enrichir - format cards |
| **3.6 Notifications** | | | |
| Notifications Owner | owner_notifications_screen.dart | ⏳ À faire | Créer |

---

### PHASE 4: CLIENT DASHBOARD

| Fonctionnalité | Fichiers | Statut | Notes |
|----------------|----------|--------|-------|
| **4.1 Section Propriétés** | | | |
| Propriétés disponibles | client_dashboard_screen.dart | ⏳ À faire | Existant - vérifier filtres |
| Filtres équipements | client_properties_filter_screen.dart | ⏳ À faire | Créer - multi-sélection |
| Recherche Google Maps | client_properties_filter_screen.dart | ⏳ À faire | Intégrer Google Maps API |
| **4.2 Section Favoris** | | | |
| Favoris + notification | favorites_screen.dart | ⏳ À faire | Retirer si propriété occupée |
| **4.3 Notifications** | | | |
| Notifications Client | client_notifications_screen.dart | ⏳ À faire | Créer - message, occupation, transaction |
| **4.4 Section Transactions** | | | |
| Transactions TMoney/Flooz | client_transactions_screen.dart | ⏳ À faire | Existant - vérifier |
| Reçus PDF | client_receipts_screen.dart | ⏳ À faire | Créer - générer/télécharger |
| **4.5 Section Chat** | | | |
| Liste chats agents | client_chat_list_screen.dart | ⏳ À faire | Créer - avec propriété concernée |
| Bouton discussion propriété | property_card.dart | ⏳ À faire | Ajouter sur carte |
| **4.6 Section Aide** | | | |
| Aide Client | client_help_screen.dart | ⏳ À faire | Créer - Chat Admin + WhatsApp |

---

### PHASE 5: FONCTIONNALITÉS COMMUNES

| Fonctionnalité | Fichiers | Statut | Notes |
|----------------|----------|--------|-------|
| **5.1 Matricule Propriétaire** | | | |
| Auto-génération | auth_service.dart | ⏳ À faire | Format: PROP-YYYY-XXXXXX |
| Affichage profil | profile_screen.dart | ⏳ À faire | Afficher matricule |
| **5.2 Google Maps** | | | |
| Intégration Maps | create_property_screen.dart | ⏳ À faire | Remplacer coords manuelles |
| Google Maps Picker | google_maps_picker.dart | ⏳ À faire | Créer widget |
| **5.3 Auto-Validation** | | | |
| Propriétés auto-approuvées | create_property_screen.dart | ⏳ À faire | Statut = 'approved' direct |
| **5.4 Système Étoiles** | | | |
| Calcul automatique | property_rating_calculator.dart | ⏳ À faire | Existant - vérifier formule |
| Affichage | property_rating_display.dart | ⏳ À faire | Existant |
| **5.5 Galerie Photos** | | | |
| Auto-scroll | property_gallery.dart | ⏳ À faire | Implémenter carousel |

---

## 🚀 ORDRE D'IMPLÉMENTATION RECOMMANDÉ

### Priorité 1: Core Models & Services
1. [ ] Activity model + service + provider
2. [ ] Admin dashboard stats cards
3. [ ] Owner transactions with client info

### Priorité 2: Admin Dashboard
1. [ ] Enrichir admin_users_screen avec onglets
2. [ ] Créer admin_user_detail_screen
3. [ ] Créer admin_activity_feed_screen
4. [ ] Enrichir admin_all_conversations_screen
5. [ ] Ajouter Admin create property permission

### Priorité 3: Agent Dashboard
1. [ ] Séparer agent_properties_screen (occupées/disponibles)
2. [ ] Créer agent_chat_list_screen
3. [ ] Créer agent_notifications_screen

### Priorité 4: Propriétaire Dashboard
1. [ ] Enrichir owner_properties_screen
2. [ ] Créer owner_agents_screen + owner_agent_properties_screen
3. [ ] Créer owner_occupants_screen
4. [ ] Enrichir owner_transactions_screen avec identités clients
5. [ ] Créer owner_notifications_screen

### Priorité 5: Client Dashboard
1. [ ] Créer client_properties_filter_screen
2. [ ] Créer client_notifications_screen
3. [ ] Créer client_chat_list_screen
4. [ ] Créer client_receipts_screen
5. [ ] Créer client_help_screen
6. [ ] Ajouter bouton discussion sur property_card

### Priorité 6: Fonctionnalités Communes
1. [ ] Matricule propriétaire auto-généré
2. [ ] Google Maps intégration
3. [ ] Auto-scroll galerie photos

---

## 📦 DÉPENDANCES À AJOUTER

```yaml
# pubspec.yaml
dependencies:
  google_maps_flutter: ^2.5.0
  geocoding: ^2.1.0
  geolocator: ^11.0.0
  url_launcher: ^6.2.1
  flutter_local_notifications: ^16.3.0
  pdf: ^3.10.4
  printing: ^5.11.0
```

---

## ✅ CHECKLIST DÉPLOIEMENT

- [ ] Tests unitaires sur les providers
- [ ] Tests d'intégration sur les screens
- [ ] Vérification permissions API
- [ ] Documentation des endpoints
- [ ] Tests sur device réel (Android)
- [ ] Build release APK

---

*Dernière mise à jour: ${new Date().toISOString()}*

