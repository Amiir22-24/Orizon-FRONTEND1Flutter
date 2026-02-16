# Résumé des Exigences de Conformité Backend - ORIZON

## 📋 Vue d'Ensemble

Ce document présente un résumé complet de tout ce que le backend Laravel doit respecter pour être conforme avec l'application Flutter frontend.

---

## 1. Structure des Réponses API

### 1.1 Format Standard de Réponse

```json
{
  "success": true|false,
  "message": "Message descriptif",
  "data": { ... },
  "error_type": "validation_pending",
  "hint": "Indice pour l'utilisateur",
  "suggestion": "Suggestion pour l'utilisateur"
}
```

### 1.2 Format d'Erreur avec Détails

```json
{
  "success": false,
  "message": "Connexion échouée",
  "error_type": "validation_pending",
  "hint": "Votre compte est en cours de vérification",
  "suggestion": "Veuillez patienter ou contacter le support"
}
```

---

## 2. Types d'Utilisateurs et Statuts

### 2.1 Statuts de Validation

| Statut | Signification | Accès |
|--------|---------------|-------|
| `pending` | En attente | Connexion refusée |
| `validated` | Validé | Accès complet |
| `rejected` | Rejeté | Connexion refusée |

### 2.2 Types d'Utilisateurs

| Type | Description |
|------|-------------|
| `admin` | Administrateur |
| `agent` | Agent immobilier |
| `owner` | Propriétaire |
| `client` | Client standard |

---

## 3. Types d'Erreurs (error_type)

### 3.1 Erreurs d'Authentification

| error_type | Message | Action |
|------------|---------|--------|
| `email_not_found` | Email non trouvé | Suggestion: Vérifier l'email |
| `invalid_password` | Mot de passe incorrect | Suggestion: Réessayer |
| `validation_pending` | Compte en attente | Afficher informations |
| `validation_rejected` | Compte rejeté | Afficher motif |
| `account_inactive` | Compte inactif | Contacter admin |
| `account_banned` | Compte suspendu | Contacter admin |
| `email_exists` | Email déjà utilisé | Changer d'email |
| `phone_exists` | Téléphone déjà utilisé | Changer de numéro |
| `password_mismatch` | Mots de passe différents | Vérifier |
| `token_expired` | Token expiré | Nouveau lien |

### 3.2 Erreurs de Propriété

| error_type | Message |
|------------|---------|
| `title_required` | Le titre est requis |
| `price_required` | Le prix est requis |
| `address_required` | L'adresse est requise |
| `city_required` | La ville est requise |
| `too_many_photos` | Max 20 photos |
| `photo_too_large` | Photo max 5MB |
| `property_not_found` | Propriété non trouvée |
| `property_not_owned` | Pas propriétaire |
| `unauthorized_access` | Accès non autorisé |

### 3.3 Erreurs de Paiement

| error_type | Message |
|------------|---------|
| `payment_failed` | Paiement échoué |
| `invalid_amount` | Montant invalide |
| `invalid_phone_number` | Numéro invalide |
| `invalid_operator` | Opérateur non supporté |
| `transaction_timeout` | Transaction expirée |
| `insufficient_funds` | Solde insuffisant |
| `subscription_required` | Abonnement requis |
| `subscription_expired` | Abonnement expiré |
| `withdrawal_failed` | Retrait échoué |

### 3.4 Erreurs de Validation

| error_type | Message |
|------------|---------|
| `document_required` | Document requis |
| `document_invalid` | Document invalide |
| `document_expired` | Document expiré |
| `selfie_required` | Selfie requis |

### 3.5 Erreurs Communes

| error_type | Message |
|------------|---------|
| `server_error` | Erreur serveur |
| `network_error` | Erreur de connexion |
| `unauthorized` | Non autorisé |
| `forbidden` | Accès interdit |
| `not_found` | Non trouvé |
| `rate_limited` | Trop de requêtes |
| `maintenance` | Maintenance en cours |

---

## 4. Formats de Données

### 4.1 Format des Dates

- **Backend**: ISO 8601 (`2025-01-15T10:30:00Z`)
- **Frontend**: `DateTime.parse()`

### 4.2 Format des Nombres

- **Prix**: `double` (ex: `150000.00`)
- **Commission rate**: `double` (ex: `75.00`)

### 4.3 Format des Booléens

- **API**: `true`/`false` (JSON booléen)
- **NE PAS UTILISER**: `"true"`/`"false"` (string)

### 4.4 Format de l'Argent

- **Devise**: Franc CFA (XOF)
- **Séparateur**: Point (`.`)
- **Exemple**: `1500000` pour 1,500,000 XOF

---

## 5. Mappages de Valeurs

### 5.1 Property Condition (FR → EN)

| Frontend (FR) | Backend (EN) |
|---------------|--------------|
| Neuf | new |
| Excellent | excellent |
| Bon | good |
| Moyen | fair |
| À rénover | poor |

### 5.2 Property Type (FR → EN)

| Frontend (FR) | Backend (EN) |
|---------------|--------------|
| Appartement | apartment |
| Maison | house |
| Villa | villa |
| Terrain | land |
| Bureau | office |
| Commerce | commercial |
| Garage | garage |

### 5.3 Price Period (FR → EN)

| Frontend (FR) | Backend (EN) |
|---------------|--------------|
| Par mois | monthly |
| Par an | yearly |
| Prix global | fixed |

### 5.4 Amenities

- **Format Backend**: `["wifi", "parking", "pool"]`

---

## 6. Notifications

### 6.1 Types et Routes

| Type | actionRoute | Icône |
|------|-------------|-------|
| `PropertyValidated` | `/properties/{id}` | home |
| `PropertyRejected` | `/properties/{id}` | home |
| `AgentValidated` | /profile | person |
| `OwnerValidated` | /profile | person |
| `NewInquiry` | /chat | question_answer |
| `NewViewing` | - | event |
| `PaymentReceived` | /payments | attach_money |
| `AgentCommission` | /agent/commissions | attach_money |
| `NewMessage` | /chat/{id} | chat |
| `OccupancyReminder` | /owner/occupancy | event_note |

---

## 7. Endpoints et Format

### 7.1 Authentification

```
POST /api/login
Body: { "email": "...", "password": "..." }
Response: { success, user, token, error_type?, hint?, suggestion? }

POST /api/register
Body: { "email", "password", "name", "phone", "userType" }
Response: { success, user, token, error_type?, hint?, suggestion? }
```

### 7.2 Propriétés

```
GET /api/properties
Response: { success, data: [...], pagination }

POST /api/properties
Body: { title, price, type, condition, address, city, photos[], amenities[] }
Response: { success, property, error_type? }

GET /api/properties/validated
Response: { success, data: [...] }
```

### 7.3 Paiements Mobile Money

```
POST /api/payments/mobile-money
Body: { amount, phone, operator, property_id?, subscription_id? }
Response: { success, transaction_id, message }

GET /api/payments/verify/{transaction_id}
Response: { success, status, transaction }
```

### 7.4 Agents et Propriétaires

```
GET /api/agent/owners/by-matricule/{matricule}
Response: { success, owner, error_type? }

GET /api/admin/pending-validations
Response: { success, data: [...] }
```

---

## 8. Permissions par Type d'Utilisateur

| Permission | Admin | Agent | Owner | Client |
|------------|-------|-------|-------|--------|
| Créer propriété | ✅ | ✅ | ✅ | ❌ |
| Modifier propriété | ✅ | ✅ (ses) | ✅ (ses) | ❌ |
| Voir commissions | ✅ | ✅ (ses) | ❌ | ❌ |
| Effectuer retrait | ✅ | ❌ | ✅ | ❌ |
| Valider utilisateurs | ✅ | ❌ | ❌ | ❌ |
| Tableaux de bord | ✅ | ✅ | ✅ | ✅ |
| Messagerie | ✅ | ✅ | ✅ | ✅ |

---

## 9. Codes HTTP

| Code | Signification | Action Frontend |
|------|---------------|-----------------|
| 200 | Succès | Afficher données |
| 201 | Créé | Confirmer |
| 400 | Mauvaise requête | Erreur spécifique |
| 401 | Non autorisé | Login |
| 403 | Interdit | Message permission |
| 404 | Non trouvé | Afficher non trouvé |
| 422 | Erreur validation | Erreurs formulaire |
| 429 | Rate limited | Patienter |
| 500 | Erreur serveur | Message générique |

---

## 10. Champs Obligatoires

### 10.1 Utilisateur

```json
{
  "name": "string",
  "email": "email@valid.com",
  "phone": "+225XXXXXXXX",
  "password": "min 8 caractères",
  "userType": "admin|agent|owner|client"
}
```

### 10.2 Propriété

```json
{
  "title": "string",
  "price": number,
  "property_type": "apartment|house|villa|land|...",
  "operation_type": "rent|sell",
  "condition": "new|excellent|good|fair|poor",
  "address": "string",
  "city": "string"
}
```

### 10.3 Paiement

```json
{
  "amount": number,
  "phone": "+225XXXXXXXX",
  "operator": "toogocel|moov",
  "type": "subscription|property|deposit"
}
```

---

## 11. Messages d'Aide

### 11.1 Hint (Indice)

| Scénario | Hint |
|----------|------|
| Email non trouvé | Vérifiez que vous avez utilisé la bonne adresse |
| Mot de passe incorrect | Vous pouvez réinitialiser via "Mot de passe oublié" |
| Validation en attente | Votre dossier est en cours de vérification |

### 11.2 Suggestion

| Scénario | Suggestion |
|----------|------------|
| Email non trouvé | Veuillez vous inscrire ou vérifier l'orthographe |
| Paiement échoué | Vérifiez votre solde Mobile Money |
| Validation en attente | Vous recevrez une notification dès validation |

---

## 12. Checklist de Conformité

### Backend

- [ ] Toutes les réponses incluent `success`
- [ ] Les erreurs incluent `error_type`
- [ ] Les erreurs incluent `message`
- [ ] Les erreurs incluent `hint` si applicable
- [ ] Les erreurs incluent `suggestion` si applicable
- [ ] Dates en format ISO 8601
- [ ] Booléens JSON booléens
- [ ] Endpoints pagination fonctionnent
- [ ] Authentification JWT fonctionne
- [ ] Permissions respectées

### Frontend

- [ ] Extraction de `error_type`
- [ ] Affichage de `message`
- [ ] Affichage de `hint` si présent
- [ ] Affichage de `suggestion` si présent
- [ ] Gestion des statuts utilisateur
- [ ] Navigation via `actionRoute`
- [ ] Utilisation de `PropertyMapper`
- [ ] Utilisation de `ErrorHandler`

---

*Document généré pour le projet ORIZON*

