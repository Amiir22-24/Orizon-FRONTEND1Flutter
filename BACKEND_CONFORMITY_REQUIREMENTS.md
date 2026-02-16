# 📋 RÉSUMÉ DES EXIGENCES BACKEND POUR CONFORMITÉ FRONTEND ORIZON

## 📊 Vue d'Ensemble

Ce document présente **toutes les spécifications** que le backend Laravel doit respecter pour être pleinement conforme avec l'application Flutter frontend.

---

## 🔐 1. AUTHENTIFICATION

### 1.1 Format de Réponse API

Le backend DOIT retourner les réponses dans ce format:

```json
{
  "success": true,
  "data": {
    "token": "sanctum_token_here",
    "user": { ...user_object... }
  }
}
```

En cas d'erreur:
```json
{
  "success": false,
  "message": "Message d'erreur principal",
  "error_type": "validation_pending",
  "help": "Indice pour l'utilisateur",
  "suggestion": "Suggestion pour résoudre le problème",
  "errors": { "field": ["error message"] }
}
```

### 1.2 Endpoints Requis

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| POST | `/auth/login` | Connexion utilisateur |
| POST | `/auth/register` | Inscription utilisateur |
| GET | `/auth/user` | Récupérer utilisateur actuel |
| POST | `/auth/logout` | Déconnexion |
| POST | `/auth/refresh` | Rafraîchir token |
| POST | `/password/reset` | Demande réinitialisation mot de passe |
| POST | `/password/reset/confirm` | Confirmation nouveau mot de passe |
| PUT | `/auth/profile` | Mise à jour profil |
| POST | `/profile/password` | Changement mot de passe |
| POST | `/auth/upload-photo` | Upload photo de profil |

### 1.3 Types d'Erreurs (error_type)

Le backend doit retourner ces codes d'erreur:

| Code | Signification |
|------|---------------|
| `email_not_found` | Email non trouvé |
| `invalid_password` | Mot de passe incorrect |
| `validation_pending` | Compte en attente de validation |
| `validation_rejected` | Demande de validation rejetée |
| `account_inactive` | Compte inactif |
| `email_exists` | Email déjà utilisé |
| `phone_exists` | Téléphone déjà utilisé |
| `invalid_email` | Format email invalide |
| `password_mismatch` | Mots de passe non correspondants |
| `password_too_short` | Mot de passe trop court |
| `invalid_user_type` | Type utilisateur invalide |
| `owner_details_required` | Détails propriétaire requis |

### 1.4 Gestion des Tokens

- Format: **Bearer Token** (Laravel Sanctum)
- Stockage: Flutter Secure Storage
- Refresh automatique via interceptor Dio
- Timeout: 30 secondes

---

## 👤 2. MODÈLE UTILISATEUR (User)

### 2.1 Structure JSON Attendue

```json
{
  "id": 1,
  "first_name": "John",
  "last_name": "Doe",
  "email": "john@example.com",
  "phone": "+22890123456",
  "user_type": "agent",
  "address": "Rue de la Paix",
  "city": "Lomé",
  "region": "Maritime",
  "avatar": "https://cdn.orizon.com/avatars/1.jpg",
  "status": "active",
  "created_at": "2025-01-15T10:30:00Z",
  "agent_profile": {
    "id": 1,
    "registration_number": "AGT-2025-001",
    "validation_status": "validated",
    "validation_notes": "Documents vérifiés",
    "validated_at": "2025-01-16T14:00:00Z",
    "commission_rate": 75.00,
    "territories": ["Lomé", "Kpalimé"]
  },
  "owner_profile": null
}
```

### 2.2 Champs Obligatoires

| Champ | Type | Format |
|-------|------|--------|
| `id` | int | |
| `first_name` | string | |
| `last_name` | string | |
| `email` | string | email valide |
| `phone` | string | Format international |
| `user_type` | string | `admin`, `agent`, `owner`, `user` |
| `status` | string | `active`, `inactive`, `suspended` |
| `agent_profile` | object | null si pas agent |
| `owner_profile` | object | null si pas owner |

### 2.3 AgentProfile

```json
{
  "id": 1,
  "registration_number": "AGT-2025-001",
  "validation_status": "pending|validated|rejected",
  "validation_notes": "Notes de validation",
  "validated_at": "2025-01-16T14:00:00Z",
  "commission_rate": 75.00,
  "territories": ["Lomé", "Kpalimé"]
}
```

### 2.4 OwnerProfile

```json
{
  "id": 1,
  "owner_type": "individual|company",
  "company_name": "Nom de l'entreprise",
  "validation_status": "pending|validated|rejected",
  "validation_notes": "Notes de validation",
  "validated_at": "2025-01-16T14:00:00Z"
}
```

---

## 🏠 3. PROPRIÉTÉS (Properties)

### 3.1 Format de Réponse

**Format paginé standard:**
```json
{
  "success": true,
  "data": {
    "current_page": 1,
    "data": [
      { ...property_1... },
      { ...property_2... }
    ],
    "total": 50,
    "per_page": 15
  }
}
```

**Format simple (liste directe):**
```json
{
  "success": true,
  "data": [ ...properties_array... ]
}
```

### 3.2 Structure Property

```json
{
  "id": 1,
  "title": "Superbe Villa à Lomé",
  "description": "Description détaillée...",
  "catalog_type": "residential|commercial|project",
  "property_type": "villa|appartment|studio|duplex|bureau|local_commercial",
  "operation_type": "rent|sale|lease|reservation",
  "price": 150000,
  "currency": "XOF",
  "price_period": "monthly|daily|annual",
  "condition": "new|good|average|to_renovate",
  "address": "123 Rue Principale",
  "city": "Lomé",
  "region": "Maritime",
  "neighborhood": "Bè",
  "latitude": 6.1256,
  "longitude": 1.2215,
  "bedrooms": 3,
  "bathrooms": 2,
  "surface_area": 150.5,
  "floors": 2,
  "star_rating": 4,
  "main_photo_url": "https://cdn.orizon.com/properties/1/main.jpg",
  "photos": [
    { "photo_url": "url", "is_main": true },
    { "photo_url": "url", "is_main": false }
  ],
  "amenities": ["piscine", "garage", "climatisation"],
  "owner": { "id": 1, "first_name": "Jean", "last_name": "Dupont", "phone": "+228..." },
  "owner_id": 1,
  "agent_id": 2,
  "is_available": true,
  "is_featured": false,
  "status": "pending|validated|rejected",
  "created_at": "2025-01-15T10:30:00Z",
  "updated_at": "2025-01-16T14:00:00Z"
}
```

### 3.3 Valeurs Acceptées

| Champ | Valeurs |
|-------|---------|
| `catalog_type` | `residential`, `commercial`, `project` |
| `property_type` | `villa`, `appartment`, `studio`, `duplex`, `bureau`, `local_commercial` |
| `operation_type` | `rent`, `sale`, `lease`, `reservation` |
| `price_period` | `monthly`, `daily`, `annual` |
| `condition` | `new`, `good`, `average`, `to_renovate` |
| `status` | `pending`, `validated`, `rejected` |

### 3.4 Endpoints Properties

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/properties` | Liste toutes les propriétés |
| GET | `/properties/{id}` | Détail propriété |
| POST | `/properties` | Créer propriété |
| PUT | `/properties/{id}` | Modifier propriété |
| DELETE | `/properties/{id}` | Supprimer propriété |
| GET | `/properties/featured` | Propriétés en vedette |
| GET | `/properties/search` | Recherche simple |
| GET | `/properties/nearby` | Propriétés proches |
| GET | `/properties/validated` | Propriétés validées |
| POST | `/properties/{id}/occupy` | Marquer comme occupée |
| POST | `/properties/{id}/contract` | Uploader contrat occupation |
| GET | `/agent/{id}/properties` | Propriétés d'un agent |
| GET | `/favorites` | Favoris de l'utilisateur |
| POST | `/favorites` | Ajouter aux favoris |
| DELETE | `/favorites/{id}` | Retirer des favoris |
| POST | `/inquiries` | Créer une inquiry |

### 3.5 Paramètres de Filtre

```javascript
// GET /properties
{
  catalog_type: 'residential',    // optional
  property_type: 'villa',         // optional
  operation_type: 'rent',         // optional
  city: 'Lomé',                   // optional
  min_price: 50000,               // optional
  max_price: 500000,              // optional
  star_rating: 4,                 // optional
  exclude_occupied: 'true',       // optional
  page: 1,
  per_page: 15
}
```

### 3.6 Upload de Photos

- **Nombre max**: 20 photos
- **Taille max**: 5MB par photo
- **Formats**: jpeg, png, jpg, gif
- **Méthode**: FormData avec champ `photos[]`
- **Endpoint**: POST avec données multipart

---

## 🔔 4. NOTIFICATIONS

### 4.1 Format de Réponse

```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "type": "PropertyValidated",
      "title": "Propriété validée",
      "message": "Votre propriété a été validée par l'administrateur",
      "data": {
        "property_id": 123,
        "property_title": "Villa à Lomé"
      },
      "is_read": false,
      "created_at": "2025-01-15T10:30:00Z"
    }
  ]
}
```

### 4.2 Types de Notifications

| Type | actionRoute |
|------|-------------|
| `PropertyValidated` | `/properties/{property_id}` |
| `PropertyRejected` | `/properties/{property_id}` |
| `AgentValidated` | `/profile` |
| `OwnerValidated` | `/profile` |
| `NewInquiry` | `/inquiries/{inquiry_id}` |
| `NewViewing` | `/viewings/{viewing_id}` |
| `PaymentReceived` | `/payments` |
| `AgentCommission` | `/agent/commissions` |
| `SubscriptionExpiring` | `/subscription` |
| `WithdrawalProcessed` | `/owner/withdrawals` |

### 4.3 Endpoints Notifications

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/notifications` | Liste notifications |
| GET | `/notifications/unread` | Non lues uniquement |
| POST | `/notifications/{id}/read` | Marquer comme lu |
| POST | `/notifications/read-all` | Marquer tout comme lu |
| DELETE | `/notifications/{id}` | Supprimer notification |

---

## 💰 5. PAIEMENTS (Mobile Money)

### 5.1 Format Requête Initiation

```json
POST /payments/mobile-money/initiate
{
  "amount": 150000.00,
  "phone_number": "+22890123456",
  "operator": "toogocel|moov",
  "payment_type": "rent|deposit|commission|subscription",
  "property_id": 123,        // optional
  "contract_id": 456         // optional
}
```

### 5.2 Format Réponse Initiation

```json
{
  "success": true,
  "data": {
    "transaction_id": "TXN-2025-001234",
    "status": "pending",
    "message": "Veuillez confirmer sur votre téléphone"
  }
}
```

### 5.3 Format Vérification

```json
POST /payments/mobile-money/verify
{
  "transaction_id": "TXN-2025-001234"
}
```

```json
{
  "success": true,
  "data": {
    "transaction_id": "TXN-2025-001234",
    "status": "completed|pending|failed",
    "amount": 150000,
    "operator": "toogocel"
  }
}
```

### 5.4 Endpoints Paiements

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| POST | `/payments` | Créer paiement |
| GET | `/payments` | Liste paiements |
| GET | `/payments/{id}` | Détail paiement |
| POST | `/payments/mobile-money/initiate` | Initier Mobile Money |
| POST | `/payments/mobile-money/verify` | Vérifier paiement |
| GET | `/payments/methods` | Méthodes de paiement |

### 5.5 Opérateurs Supportés

- `toogocel` (Togo Cellulaire)
- `moov` (Moov Africa Togo)

---

## 👔 6. AGENT

### 6.1 Endpoints Agent

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/agent/dashboard` | Dashboard agent |
| GET | `/agent/properties` | Propriétés de l'agent |
| POST | `/agent/properties` | Créer propriété |
| PUT | `/agent/properties/{id}` | Modifier propriété |
| DELETE | `/agent/properties/{id}` | Supprimer propriété |
| GET | `/agent/commissions` | Liste commissions |
| GET | `/agent/commissions/summary` | Résumé commissions |
| GET | `/agent/territories` | Liste territoires |
| POST | `/agent/territories` | Ajouter territoire |
| PUT | `/agent/territories/{id}` | Modifier territoire |
| DELETE | `/agent/territories/{id}` | Supprimer territoire |
| GET | `/agent/performance` | Rapport performance |
| GET | `/agent/owners/check` | Vérifier owner existant |
| POST | `/agent/owners/register` | Enregistrer owner |
| GET | `/agent/owners` | Liste owners enregistrés |
| GET | `/agent/owners/for-selection` | Owners pour sélection |
| GET | `/agent/owners/by-matricule/{matricule}` | Owner par matricule |

### 6.2 Format Commission

```json
{
  "id": 1,
  "property_id": 123,
  "property_title": "Villa à Lomé",
  "amount": 11250,
  "rate": 75.00,
  "status": "pending|paid",
  "created_at": "2025-01-15T10:30:00Z",
  "paid_at": null
}
```

### 6.3 Format CommissionSummary

```json
{
  "total_commissions": 45000,
  "pending_commissions": 22500,
  "paid_commissions": 22500,
  "this_month": 15000,
  "this_year": 45000
}
```

### 6.4 Format Territory

```json
{
  "id": 1,
  "name": "Lomé",
  "region": "Maritime",
  "property_count": 25,
  "created_at": "2025-01-15T10:30:00Z"
}
```

### 6.5 Format Performance

```json
{
  "period": "monthly|yearly",
  "properties_added": 10,
  "properties_sold": 3,
  "properties_rented": 5,
  "total_revenue": 4500000,
  "commissions_earned": 225000,
  "monthly_data": [
    { "month": "Janvier", "revenue": 500000, "commissions": 25000 }
  ],
  "top_properties": [
    { "id": 1, "title": "Villa", "views": 150, "inquiries": 10 }
  ]
}
```

---

## 👑 7. ADMIN

### 7.1 Endpoints Admin

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/admin/dashboard` | Dashboard admin |
| GET | `/admin/pending-validations` | Validations en attente |
| GET | `/admin/properties` | Toutes propriétés |
| GET | `/admin/properties/{id}` | Détail propriété |
| POST | `/admin/properties` | Créer propriété |
| PUT | `/admin/properties/{id}` | Modifier propriété |
| DELETE | `/admin/properties/{id}` | Supprimer propriété |
| GET | `/admin/agents` | Liste agents |
| GET | `/admin/agents/{id}` | Détail agent |
| PUT | `/admin/agents/{id}/validate` | Valider agent |
| PUT | `/admin/agents/{id}/reject` | Rejeter agent |
| GET | `/admin/owners` | Liste propriétaires |
| GET | `/admin/owners/{id}` | Détail propriétaire |
| PUT | `/admin/owners/{id}/validate` | Valider propriétaire |
| PUT | `/admin/owners/{id}/reject` | Rejeter propriétaire |
| GET | `/admin/users` | Liste utilisateurs |
| GET | `/admin/users/{id}` | Détail utilisateur |
| PUT | `/admin/users/{id}/status` | Changer statut |
| GET | `/admin/transactions` | Liste transactions |
| GET | `/admin/transactions/{id}` | Détail transaction |
| GET | `/admin/contracts` | Liste contrats |
| GET | `/admin/contracts/{id}` | Détail contrat |
| GET | `/admin/conversations` | Liste conversations |
| GET | `/admin/reports` | Rapports |
| POST | `/admin/reports/generate` | Générer rapport |

### 7.2 Format Validations en Attente

```json
{
  "success": true,
  "data": {
    "agents": [
      { ...agent_data..., "validation_status": "pending" }
    ],
    "owners": [
      { ...owner_data..., "validation_status": "pending" }
    ],
    "properties": [
      { ...property_data..., "status": "pending" }
    ],
    "counts": {
      "agents": 5,
      "owners": 3,
      "properties": 8
    }
  }
}
```

---

## 💬 8. CHAT / MESSAGERIE

### 8.1 Endpoints Chat

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/conversations` | Liste conversations |
| GET | `/conversations/{id}` | Détail conversation |
| POST | `/conversations` | Créer conversation |
| GET | `/conversations/{id}/messages` | Messages d'une conversation |
| POST | `/conversations/{id}/messages` | Envoyer message |
| PUT | `/conversations/{id}/archive` | Archiver conversation |
| DELETE | `/conversations/{id}` | Supprimer conversation |

### 8.2 Format Conversation

```json
{
  "id": 1,
  "participants": [
    { "id": 1, "first_name": "Jean", "last_name": "Dupont", "avatar": "url" },
    { "id": 2, "first_name": "Marie", "last_name": "Curie", "avatar": "url" }
  ],
  "property": { "id": 1, "title": "Villa à Lomé" },
  "last_message": {
    "content": "Bonjour, interested?",
    "created_at": "2025-01-15T14:30:00Z",
    "is_read": false
  },
  "unread_count": 2,
  "created_at": "2025-01-14T10:00:00Z"
}
```

### 8.3 Format Message

```json
{
  "id": 1,
  "conversation_id": 1,
  "sender_id": 2,
  "content": "Bonjour, je suis intéressé par cette propriété",
  "is_read": false,
  "created_at": "2025-01-15T10:30:00Z"
}
```

---

## 📊 9. CONTRATS D'OCCUPATION

### 9.1 Endpoints Contrats

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/occupancy/contracts` | Liste contrats |
| GET | `/occupancy/contracts/{id}` | Détail contrat |
| POST | `/occupancy/contracts` | Créer contrat |
| PUT | `/occupancy/contracts/{id}` | Modifier contrat |
| POST | `/occupancy/contracts/{id}/terminate` | Terminer contrat |
| GET | `/occupancy/properties/available` | Propriétés disponibles |

### 9.2 Format OccupancyContract

```json
{
  "id": 1,
  "property_id": 123,
  "tenant_id": 456,
  "owner_id": 789,
  "start_date": "2025-02-01",
  "end_date": "2026-01-31",
  "monthly_rent": 150000,
  "deposit_amount": 300000,
  "contract_url": "https://cdn.orizon.com/contracts/1.pdf",
  "status": "active|pending|terminated",
  "created_at": "2025-01-15T10:30:00Z"
}
```

---

## 💳 10. ABONNEMENTS

### 10.1 Endpoints Abonnements

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/subscription/plans` | Liste des plans |
| GET | `/subscription/current` | Abonnement actuel |
| POST | `/subscription/subscribe` | Souscrire à un plan |
| POST | `/subscription/cancel` | Annuler abonnement |
| GET | `/subscription/history` | Historique abonnements |

### 10.2 Format Subscription

```json
{
  "id": 1,
  "plan": {
    "id": 1,
    "name": "Premium",
    "price": 50000,
    "duration_days": 30,
    "features": ["Illimité", "Support 24/7"]
  },
  "status": "active|expired|cancelled",
  "starts_at": "2025-01-01",
  "expires_at": "2025-01-31",
  "auto_renew": true
}
```

---

## 🏠 11. PROPRIÉTAIRES (Owner)

### 11.1 Endpoints Owner

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/owner/dashboard` | Dashboard propriétaire |
| GET | `/owner/properties` | Propriétés du propriétaire |
| GET | `/owner/contracts` | Contrats du propriétaire |
| GET | `/owner/commissions` | Commissions du propriétaire |
| POST | `/owner/withdrawals` | Demande de retrait |
| GET | `/owner/withdrawals` | Historique retraits |
| GET | `/owner/stats` | Statistiques |

---

## 📡 12. CONFIGURATION API GLOBALE

### 12.1 Base URL

```
http://localhost:8000/api/v1
```

**Pour Android Emulator:**
```
http://10.0.2.2:8000/api/v1
```

**Pour iOS Simulator:**
```
http://localhost:8000/api/v1
```

### 12.2 Headers Requête

```http
Authorization: Bearer {token}
Accept: application/json
Content-Type: application/json
```

**Pour FormData (upload):**
```
Content-Type: multipart/form-data
```

### 12.3 Timeouts

- **Connection**: 30 secondes
- **Receive**: 30 secondes

### 12.4 CORS

- `Access-Control-Allow-Origin`: * ou domaine spécifique
- `Access-Control-Allow-Credentials`: true
- `Access-Control-Allow-Headers`: Content-Type, Authorization, Accept

---

## 🔄 13. FORMAT DE RÉPONSE STANDARD

### Succès

```json
{
  "success": true,
  "data": { ... }
}
```

### Erreur

```json
{
  "success": false,
  "message": "Description de l'erreur",
  "error_type": "error_code",
  "help": "Indice pour l'utilisateur",
  "suggestion": "Suggestion pour résoudre",
  "errors": {
    "field_name": ["Erreur 1", "Erreur 2"]
  }
}
```

### Pagination

```json
{
  "success": true,
  "data": {
    "current_page": 1,
    "data": [ ...items... ],
    "first_page_url": "...",
    "from": 1,
    "last_page": 10,
    "last_page_url": "...",
    "next_page_url": "...",
    "path": "...",
    "per_page": 15,
    "prev_page_url": "...",
    "to": 15,
    "total": 150
  }
}
```

---

## 📋 14. CHECKLIST CONFORMITÉ BACKEND

### Authentication
- [ ] Endpoints login/register/logout implémentés
- [ ] Token Sanctum généré et retourné
- [ ] Refresh token fonctionnel
- [ ] error_type retourné en cas d'erreur
- [ ] hint et suggestion retournés
- [ ] Validation status vérifié

### User Model
- [ ] Champs first_name, last_name
- [ ] Champ status ('active', 'inactive', 'suspended')
- [ ] AgentProfile avec validation_status
- [ ] OwnerProfile avec validation_status

### Properties
- [ ] Format réponse paginé { success, data: { data: [], total: ... } }
- [ ] Champs en snake_case (property_type, price_period, etc.)
- [ ] Photos formatées avec photo_url et is_main
- [ ] Owner et Agent intégrés dans la réponse
- [ ] Status property ('pending', 'validated', 'rejected')
- [ ] Upload photos (multipart, max 20, 5MB)

### Payments
- [ ] initiateMobileMoney avec amount, phone_number, operator, payment_type
- [ ] verifyPayment avec transaction_id
- [ ] Opérateurs: toogocel, moov

### Notifications
- [ ] Type notifications cohérents
- [ ] Données structurées pour navigation
- [ ] Endpoints markAsRead et delete

### Admin
- [ ] Endpoint pending-validations avec counts
- [ ] Validation agents/proprietaries
- [ ] Statistiques dashboard

### Chat
- [ ] Conversations avec participants
- [ ] Messages avec sender_id
- [ ] Unread count

---

## 📝 NOTES IMPORTANTES

1. **Format des Dates**: ISO 8601 (`2025-01-15T10:30:00Z`)
2. **Monnaie**: Toujours `XOF` (Franc CFA)
3. **Téléphone**: Format international (`+22890123456`)
4. **Nommage**: snake_case pour les clés JSON
5. **Code HTTP**: 200 pour succès, 201 pour création, 400/401/422/500 pour erreurs
6. **Pagination**: Toujours paginer les listes
7. **Validation**: Retourner errors field pour validation formulaire

---

*Document généré le: 2025*
*Projet: ORIZON - Application Immobilière*

