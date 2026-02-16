# Résumé de la Logique et des Données - Application Mobile ORIZON

## 📋 Vue d'Ensemble

Ce document présente la logique métier et les structures de données utilisées par l'application Flutter ORIZON. Il doit être utilisé comme référence pour le développement du backend Laravel.

---

## 🏗️ Architecture de Communication

### Base URL
```
http://localhost:8000/api/v1
```

### Format Standard des Réponses API

```json
{
  "success": true,
  "message": "Message descriptif",
  "data": { ... },
  "error_type": "validation_pending",
  "hint": "Indice pour l'utilisateur",
  "suggestion": "Suggestion pour l'utilisateur"
}
```

### Format des Erreurs
```json
{
  "success": false,
  "message": "Erreur descriptive",
  "error_type": "email_not_found",
  "hint": "Votre email n'est pas trouvé",
  "suggestion": "Veuillez vérifier votre email"
}
```

---

## 👥 Types d'Utilisateurs

| Type | Description | Rôle |
|------|-------------|------|
| `admin` | Administrateur | Gestion complète |
| `agent` | Agent immobilier | Gestion propriétés, commissions |
| `owner` | Propriétaire | Gestion ses propriétés |
| `client` | Client standard | Recherche, favoris |

### Statuts de Validation

| Statut | Signification | Accès |
|--------|---------------|-------|
| `pending` | En attente | Connexion refusée |
| `validated` | Validé | Accès complet |
| `rejected` | Rejeté | Connexion refusée |

---

## 📝 Modèles de Données

### 1. Utilisateur (User)

#### Champs requis pour l'inscription :
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "phone": "+2250700000000",
  "password": "min 8 caractères",
  "user_type": "admin|agent|owner|client"
}
```

#### Réponse API attendue :
```json
{
  "id": 1,
  "first_name": "John",
  "last_name": "Doe",
  "name": "John Doe",
  "email": "john@example.com",
  "phone": "+2250700000000",
  "user_type": "agent",
  "status": "active",
  "matricule": "ABC123",
  "avatar": "https://...",
  "agent_profile": {
    "id": 1,
    "commission_rate": 75.00,
    "territory": "Abidjan",
    "validation_status": "pending|validated|rejected",
    "validation_notes": null,
    "documents": ["url1", "url2"]
  },
  "owner_profile": { ... },
  "created_at": "2025-01-15T10:30:00Z",
  "updated_at": "2025-01-15T10:30:00Z"
}
```

#### Endpoints Auth :
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| POST | `/auth/login` | Connexion |
| POST | `/auth/register` | Inscription |
| POST | `/auth/logout` | Déconnexion |
| GET | `/auth/user` | Utilisateur actuel |
| POST | `/auth/refresh` | Rafraîchir token |
| PUT | `/auth/profile` | Modifier profil |
| POST | `/password/reset` | Mot de passe oublié |
| POST | `/password/reset/confirm` | Réinitialiser mot de passe |

---

### 2. Propriété (Property)

#### Format JSON attendu :
```json
{
  "id": 1,
  "title": "Belle villa à Cocody",
  "description": "Superbe villa...",
  "catalog_type": "residential",
  "property_type": "villa",
  "operation_type": "rent",
  "price": 1500000.00,
  "currency": "XOF",
  "price_period": "monthly",
  "condition": "new",
  "address": "Cocody, Riviera",
  "city": "Abidjan",
  "region": "Lagunes",
  "neighborhood": "Riviera 3",
  "latitude": 5.3600,
  "longitude": -4.0083,
  "bedrooms": 4,
  "bathrooms": 3,
  "surface_area": 250.5,
  "floors": 2,
  "star_rating": 5,
  "main_photo_url": "https://...",
  "photos": [
    "https://photo1.jpg",
    "https://photo2.jpg"
  ],
  "amenities": ["wifi", "pool", "parking", "security"],
  "owner_id": 1,
  "owner_name": "Jean Dupont",
  "owner_phone": "+2250700000000",
  "owner_matricule": "ABC123",
  "agent_id": 2,
  "agent_name": "Marie Martin",
  "is_available": true,
  "is_featured": false,
  "status": "pending|validated|rejected",
  "created_at": "2025-01-15T10:30:00Z",
  "updated_at": "2025-01-15T10:30:00Z",
  "is_occupied": false,
  "occupied_by_user_id": null,
  "contract_url": null
}
```

#### Valeurs possibles pour les énumérations :

**property_type** (Type de bien) :
| Valeur FR | Valeur API |
|-----------|------------|
| Appartement | `apartment` |
| Maison | `house` |
| Villa | `villa` |
| Studio | `studio` |
| Bureau | `bureau` |
| Commerce | `commercial` |
| Garage | `garage` |
| Terrain | `land` |

**operation_type** (Type d'opération) :
| Valeur FR | Valeur API |
|-----------|------------|
| À vendre | `sale` |
| À louer | `rent` |
| À céder | `lease` |
| Réservation | `reservation` |

**condition** (État du bien) :
| Valeur FR | Valeur API |
|-----------|------------|
| Neuf | `new` |
| Excellent | `excellent` |
| Bon | `good` |
| Moyen | `fair` |
| À rénover | `poor` |

**status** (Statut de validation) :
- `pending` - En attente
- `validated` - Validé
- `rejected` - Rejeté

**catalog_type** :
- `residential` - Résidentiel
- `commercial` - Commercial
- `project` - Projet

**amenities** (Équipements) :
```json
["wifi", "parking", "pool", "security", "air_conditioning", 
 "furnished", "elevator", "garden", "balcony", "terrasse"]
```

#### Endpoints Propriétés :
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/properties` | Liste toutes les propriétés |
| GET | `/properties/{id}` | Détails propriété |
| POST | `/properties` | Créer propriété |
| PUT | `/properties/{id}` | Modifier propriété |
| DELETE | `/properties/{id}` | Supprimer propriété |
| GET | `/properties/search?q=...` | Rechercher |
| GET | `/properties/featured` | Propriétés en vedette |
| POST | `/properties/{id}/occupy` | Marquer comme occupée |
| POST | `/properties/{id}/contract` | Upload contrat occupation |
| GET | `/favorites` | Favoris |
| POST | `/favorites` | Ajouter favori |
| DELETE | `/favorites/{id}` | Supprimer favori |
| POST | `/inquiries` | Créer demande |

---

### 3. Paiement (Payment)

#### Format :
```json
{
  "id": 1,
  "user_id": 1,
  "property_id": 1,
  "amount": 150000.00,
  "currency": "XOF",
  "payment_type": "rent|deposit|commission|subscription",
  "status": "pending|completed|failed|refunded",
  "operator": "toogocel|moov",
  "phone_number": "+2250700000000",
  "transaction_id": "TX123456",
  "created_at": "2025-01-15T10:30:00Z"
}
```

#### Endpoints Paiements :
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| POST | `/payments` | Créer paiement |
| POST | `/payments/mobile-money/initiate` | Initier Mobile Money |
| POST | `/payments/mobile-money/verify` | Vérifier paiement |
| GET | `/payments` | Liste paiements |
| GET | `/payments/{id}` | Détails paiement |
| GET | `/payments/methods` | Méthodes disponibles |

#### Format pour initiation Mobile Money :
```json
{
  "amount": 150000,
  "phone_number": "+2250700000000",
  "operator": "toogocel",  // ou "moov"
  "payment_type": "rent",
  "property_id": 1,
  "contract_id": 1
}
```

---

### 4. Abonnement (Subscription)

#### Format :
```json
{
  "id": 1,
  "user_id": 1,
  "plan_id": 1,
  "plan_name": "Premium",
  "amount": 50000.00,
  "currency": "XOF",
  "status": "active|expired|cancelled",
  "starts_at": "2025-01-01T00:00:00Z",
  "expires_at": "2025-02-01T00:00:00Z",
  "created_at": "2025-01-01T00:00:00Z"
}
```

#### Endpoints Abonnements :
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/subscriptions` | Liste abonnements |
| GET | `/subscriptions/{id}` | Détails abonnement |
| POST | `/subscriptions` | Créer abonnement |
| POST | `/subscriptions/{id}/renew` | Renouveler |
| POST | `/subscriptions/{id}/cancel` | Annuler |
| GET | `/subscriptions/plans` | Plans disponibles |

---

### 5. Contrat (Contract)

#### Format :
```json
{
  "id": 1,
  "property_id": 1,
  "owner_id": 1,
  "client_id": 2,
  "agent_id": 3,
  "type": "rent|sale|lease",
  "amount": 1500000.00,
  "start_date": "2025-02-01T00:00:00Z",
  "end_date": "2026-02-01T00:00:00Z",
  "status": "draft|signed|active|terminated",
  "pdf_url": "https://...",
  "terms": "Conditions du contrat...",
  "created_at": "2025-01-15T10:30:00Z"
}
```

#### Endpoints Contrats :
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/contracts` | Liste contrats |
| GET | `/contracts/{id}` | Détails contrat |
| POST | `/contracts` | Créer contrat |
| PUT | `/contracts/{id}` | Modifier contrat |
| POST | `/contracts/{id}/sign` | Signer contrat |
| POST | `/contracts/{id}/terminate` | Résilier contrat |
| GET | `/contracts/{id}/payments` | Paiements du contrat |
| GET | `/contracts/{id}/download` | Télécharger PDF |
| GET | `/contracts/templates` | Modèles de contrats |

---

### 6. Conversation & Messages (Chat)

#### Format Conversation :
```json
{
  "id": 1,
  "property_id": 1,
  "client_id": 2,
  "agent_id": 3,
  "owner_id": 4,
  "status": "open|closed",
  "last_message": "Je suis intéressé...",
  "last_message_at": "2025-01-15T14:30:00Z",
  "created_at": "2025-01-15T10:30:00Z"
}
```

#### Format Message :
```json
{
  "id": 1,
  "conversation_id": 1,
  "sender_id": 2,
  "sender_name": "Jean Dupont",
  "sender_type": "client|agent|owner",
  "message": "Bonjour, je suis intéressé par...",
  "type": "text|visit_request|property_confirmed",
  "is_read": false,
  "created_at": "2025-01-15T14:30:00Z"
}
```

#### Endpoints Conversations :
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/conversations` | Liste conversations |
| GET | `/conversations/{id}` | Détails conversation |
| POST | `/conversations` | Créer conversation |
| POST | `/conversations/get-or-create` | Créer/récupérer |
| POST | `/conversations/{id}/close` | Fermer conversation |
| POST | `/conversations/{id}/read` | Marquer lu |
| GET | `/conversations/{id}/messages` | Messages |
| POST | `/conversations/{id}/messages` | Envoyer message |
| GET | `/agent/conversations` | Conversations agent |
| GET | `/admin/conversations` | Conversations admin |

---

### 7. Commission (Agent)

#### Format :
```json
{
  "id": 1,
  "agent_id": 1,
  "property_id": 2,
  "contract_id": 3,
  "amount": 112500.00,
  "rate": 75.00,
  "currency": "XOF",
  "status": "pending|paid|withdrawn",
  "description": "Commission location villa",
  "created_at": "2025-01-15T10:30:00Z",
  "paid_at": null
}
```

---

### 8. Notification

#### Format :
```json
{
  "id": 1,
  "user_id": 1,
  "type": "property_validated|agent_validated|new_message|payment_received",
  "title": "Propriété validée",
  "message": "Votre propriété a été validée",
  "action_route": "/properties/1",
  "data": {
    "property_id": 1,
    "property_title": "Belle villa"
  },
  "is_read": false,
  "created_at": "2025-01-15T10:30:00Z"
}
```

#### Types de notifications :
| Type | actionRoute | Description |
|------|-------------|-------------|
| `PropertyValidated` | `/properties/{id}` | Propriété validée |
| `PropertyRejected` | `/properties/{id}` | Propriété rejetée |
| `AgentValidated` | `/profile` | Agent validé |
| `OwnerValidated` | `/profile` | Propriétaire validé |
| `NewInquiry` | `/chat` | Nouvelle demande |
| `NewMessage` | `/chat/{id}` | Nouveau message |
| `PaymentReceived` | `/payments` | Paiement reçu |
| `AgentCommission` | `/agent/commissions` | Commission reçue |
| `OccupancyReminder` | `/owner/occupancy` | Rappel occupation |

#### Endpoints Notifications :
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/notifications` | Liste notifications |
| GET | `/notifications/unread` | Non lues |
| POST | `/notifications/{id}/read` | Marquer lu |
| POST | `/notifications/read-all` | Marquer toutes lues |
| DELETE | `/notifications/{id}` | Supprimer |

---

### 9. Tableau de Bord (Dashboard)

#### Format Admin :
```json
{
  "total_properties": 150,
  "pending_validations": 12,
  "total_users": 500,
  "total_transactions": 2500000,
  "properties_by_type": {
    "apartment": 50,
    "house": 40,
    "villa": 30,
    "land": 20,
    "commercial": 10
  },
  "recent_transactions": [...],
  "monthly_growth": [...]
}
```

#### Format Agent :
```json
{
  "total_properties": 25,
  "total_commissions": 500000,
  "pending_commissions": 100000,
  "total_sales": 10,
  "performance": {...}
}
```

#### Format Owner :
```json
{
  "total_properties": 5,
  "occupied_properties": 3,
  "pending_requests": 2,
  "total_earnings": 1500000
}
```

#### Format Client :
```json
{
  "saved_properties": 10,
  "recent_searches": [...],
  "recent_views": [...]
}
```

#### Endpoints Dashboard :
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/admin/dashboard` | Dashboard admin |
| GET | `/agent/dashboard` | Dashboard agent |
| GET | `/owner/dashboard` | Dashboard propriétaire |
| GET | `/client/dashboard` | Dashboard client |
| GET | `/admin/stats/growth` | Croissance mensuelle |

---

### 10. Retraits (Withdrawals)

#### Format :
```json
{
  "id": 1,
  "user_id": 1,
  "amount": 100000.00,
  "currency": "XOF",
  "status": "pending|approved|rejected",
  "reason": null,
  "created_at": "2025-01-15T10:30:00Z",
  "processed_at": null
}
```

#### Endpoints Retraits :
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/admin/withdrawals` | Liste retraits |
| POST | `/admin/withdrawals/{id}/approve` | Approuver |
| POST | `/admin/withdrawals/{id}/reject` | Rejeter |
| GET | `/admin/withdrawals/stats` | Statistiques |

---

### 11. Rapports (Reports)

#### Format Admin Report :
```json
{
  "id": 1,
  "type": "monthly|quarterly|annual",
  "title": "Rapport Mensuel",
  "data": {
    "total_revenue": 5000000,
    "total_transactions": 100,
    "new_users": 50,
    "properties_added": 25
  },
  "generated_at": "2025-01-31T23:59:59Z"
}
```

#### Endpoints Rapports :
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/admin/reports/{type}` | Générer rapport |
| GET | `/admin/reports/{id}` | Détails rapport |
| GET | `/admin/reports/user/{userId}` | Rapport utilisateur |

---

### 12. Utilisateurs - Administration

#### Endpoints Admin :
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/admin/users` | Liste utilisateurs |
| GET | `/admin/users/agents` | Liste agents validés |
| GET | `/admin/users/owners` | Liste propriétaires |
| PUT | `/admin/users/{id}/status` | Modifier statut |
| GET | `/admin/pending-validations` | Validations en attente |
| POST | `/admin/agents/{id}/validate` | Valider agent |
| POST | `/admin/agents/{id}/reject` | Rejeter agent |
| POST | `/admin/owners/{id}/validate` | Valider propriétaire |
| POST | `/admin/owners/{id}/reject` | Rejeter propriétaire |
| POST | `/admin/properties/{id}/validate` | Valider propriété |
| POST | `/admin/properties/{id}/reject` | Rejeter propriété |
| GET | `/admin/properties/all` | Toutes propriétés |
| GET | `/admin/properties/validated` | Propriétés validées |

---

## 🔐 Codes d'Erreur (error_type)

### Erreurs Authentification
| error_type | Message |
|------------|---------|
| `email_not_found` | Email non trouvé |
| `invalid_password` | Mot de passe incorrect |
| `validation_pending` | Compte en attente |
| `validation_rejected` | Compte rejeté |
| `account_inactive` | Compte inactif |
| `email_exists` | Email déjà utilisé |
| `phone_exists` | Téléphone déjà utilisé |
| `password_mismatch` | Mots de passe différents |

### Erreurs Propriété
| error_type | Message |
|------------|---------|
| `property_not_found` | Propriété non trouvée |
| `property_not_owned` | Pas propriétaire |
| `unauthorized_access` | Accès non autorisé |
| `title_required` | Le titre est requis |
| `price_required` | Le prix est requis |

### Erreurs Paiement
| error_type | Message |
|------------|---------|
| `payment_failed` | Paiement échoué |
| `invalid_amount` | Montant invalide |
| `invalid_phone_number` | Numéro invalide |
| `transaction_timeout` | Transaction expirée |
| `subscription_required` | Abonnement requis |

### Erreurs Validation
| error_type | Message |
|------------|---------|
| `document_required` | Document requis |
| `document_invalid` | Document invalide |
| `selfie_required` | Selfie requis |

---

## 📅 Format des Dates

- **Format API** : ISO 8601 (`2025-01-15T10:30:00Z`)
- **Format Frontend** : `DateTime.parse()`
- **Format Devise** : Franc CFA (XOF)
- **Séparateur décimal** : Point (`.`)
- **Booléens** : JSON `true`/`false` (PAS de strings "true"/"false")

---

## 🔑 Headers d'Authentification

```http
Authorization: Bearer {token}
Accept: application/json
Content-Type: application/json
```

---

## ✅ Checklist Backend

- [ ] Toutes les réponses incluent `success`
- [ ] Les erreurs incluent `error_type`, `message`, `hint`, `suggestion`
- [ ] Dates en format ISO 8601
- [ ] Booléens JSON (pas de strings)
- [ ] Pagination avec format `{ "current_page": 1, "data": [...], "total": 50 }`
- [ ] Authentification JWT fonctionne
- [ ] Permissions par type d'utilisateur
- [ ] Mobile Money (Toogocel, Moov)
- [ ] Upload de photos (max 5MB, max 20 photos)
- [ ] Upload de contrats PDF

---

*Document généré pour le projet ORIZON - Application Immobilière*

