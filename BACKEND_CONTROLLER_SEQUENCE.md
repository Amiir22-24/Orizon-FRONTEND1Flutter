# Guide de Séquence des Controllers Backend - ORIZON

Ce document décrit la séquence exacte d'implémentation pour chaque controller Laravel, avec l'ordre des méthodes et les dépendances.

---

## 📋 ORDRE DE PRIORITÉ D'IMPÉMENTATION

1. **AuthController** (Base - requis par tous)
2. **UserController** (Données utilisateurs)
3. **PropertyController** (Core business)
4. **PaymentController** (Monétisation)
5. **SubscriptionController** (Abonnements)
6. **ContractController** (Contrats)
7. **ChatController** (Messagerie)
8. **NotificationController** (Notifications)
9. **AdminController** (Administration)
10. **DashboardController** (Tableaux de bord)

---

## 1️⃣ AUTHCONTROLLER - Séquence d'Implémentation

### Méthodes dans l'ordre :

```
🔹 Méthode 1: register(Request $request)
   └── Valider les données
   └── Vérifier email unique
   └── Vérifier téléphone unique
   └── Hasher mot de passe
   └── Créer utilisateur
   └── Générer token JWT
   └── Retourner: { success, data: { user, token } }

🔹 Méthode 2: login(Request $request)
   └── Valider credentials
   └── Vérifier utilisateur existe
   └── Vérifier mot de passe
   └── Vérifier statut (pas banned/inactive)
   └── Vérifier validation (agents/owners)
   └── Générer token JWT
   └── Retourner: { success, data: { user, token } }

🔹 Méthode 3: logout(Request $request)
   └── Révoquer token (JWT blacklist)
   └── Retourner: { success, message }

🔹 Méthode 4: me(Request $request)
   └── Récupérer utilisateur via token
   └── Retourner: { success, data: user }

🔹 Méthode 5: refreshToken(Request $request)
   └── Valider refresh token
   └── Générer nouveau access token
   └── Retourner: { success, data: { token } }

🔹 Méthode 6: updateProfile(Request $request)
   └── Valider données
   └── Mettre à jour utilisateur
   └── Retourner: { success, data: user }

🔹 Méthode 7: changePassword(Request $request)
   └── Valider mot de passe actuel
   └── Vérifier mot de passe actuel
   └── Hasher nouveau mot de passe
   └── Sauvegarder
   └── Retourner: { success, message }

🔹 Méthode 8: forgotPassword(Request $request)
   └── Valider email
   └── Générer reset token
   └── Envoyer email
   └── Retourner: { success, message }

🔹 Méthode 9: resetPassword(Request $request)
   └── Valider token et nouveau mot de passe
   └── Mettre à jour mot de passe
   └── Retourner: { success, message }

🔹 Méthode 10: uploadPhoto(Request $request)
   └── Valider fichier photo
   └── Stocker sur serveur/cloud
   └── Mettre à jour avatar utilisateur
   └── Retourner: { success, data: { photo_url } }
```

### Routes对应的Controller方法映射：

| HTTP | URI | Méthode | Description |
|------|-----|---------|-------------|
| POST | `/api/v1/auth/register` | register | Inscription |
| POST | `/api/v1/auth/login` | login | Connexion |
| POST | `/api/v1/auth/logout` | logout | Déconnexion |
| GET | `/api/v1/auth/user` | me | Utilisateur actuel |
| POST | `/api/v1/auth/refresh` | refreshToken | Rafraîchir token |
| PUT | `/api/v1/auth/profile` | updateProfile | Modifier profil |
| POST | `/api/v1/profile/password` | changePassword | Changer mot de passe |
| POST | `/api/v1/password/reset` | forgotPassword | Mot de passe oublié |
| POST | `/api/v1/password/reset/confirm` | resetPassword | Réinitialiser mot de passe |
| POST | `/api/v1/auth/upload-photo` | uploadPhoto | Uploader photo profil |

---

## 2️⃣ USERCONTROLLER - Séquence d'Implémentation

```
🔹 Méthode 1: index(Request $request)
   └── Vérifier permission admin
   └── Appliquer filtres (type, status)
   └── Paginer résultats
   └── Retourner: { success, data: { users: { data, meta } } }

🔹 Méthode 2: show($id)
   └── Récupérer utilisateur
   └── Vérifier permission (admin ou proprio)
   └── Retourner: { success, data: user }

🔹 Méthode 3: update(Request $request, $id)
   └── Vérifier permission
   └── Valider données
   └── Mettre à jour
   └── Retourner: { success, data: user }

🔹 Méthode 4: updateStatus(Request $request, $id)
   └── Vérifier permission admin
   └── Valider nouveau statut
   └── Mettre à jour statut
   └── Retourner: { success, message }

🔹 Méthode 5: getAgents()
   └── Récupérer tous les agents validés
   └── Paginer
   └── Retourner: { success, data: { agents: {...} } }

🔹 Méthode 6: getOwners()
   └── Récupérer tous les propriétaires validés
   └── Paginer
   └── Retourner: { success, data: { owners: {...} } }

🔹 Méthode 7: getSimpleUsers()
   └── Récupérer utilisateurs simples (type 'user')
   └── Paginer
   └── Retourner: { success, data: { users: {...} } }

🔹 Méthode 8: validateAgent(Request $request, $id)
   └── Vérifier permission admin
   └── Récupérer agent
   └── Valider documents
   └── Changer statut validation
   └── Mettre à jour validation_status
   └── Notifier agent
   └── Retourner: { success, message }

🔹 Méthode 9: rejectAgent(Request $request, $id)
   └── Vérifier permission admin
   └── Récupérer agent
   └── Enregistrer motif rejet
   └── Changer statut validation
   └── Notifier agent
   └── Retourner: { success, message }

🔹 Méthode 10: validateOwner(Request $request, $id)
   └── Même que validateAgent mais pour owner

🔹 Méthode 11: rejectOwner(Request $request, $id)
   └── Même que rejectAgent mais pour owner
```

---

## 3️⃣ PROPERTYCONTROLLER - Séquence d'Implémentation

### A. Lecture des Propriétés

```
🔹 Méthode 1: index(Request $request)
   └── Récupérer paramètres de filtrage
   └── catalog_type, property_type, operation_type
   └── city, min_price, max_price
   └── star_rating, exclude_occupied
   └── Appliquer filtres
   └── Paginer (15 par page)
   └── Retourner: { success, data: { properties: { data, meta } } }

🔹 Méthode 2: show($id)
   └── Récupérer propriété par ID
   └── Incrémenter vues
   └── Retourner: { success, data: property }

🔹 Méthode 3: search(Request $request)
   └── Récupérer query 'q'
   └── Rechercher dans titre, description, ville
   └── Retourner: { success, data: { properties: [...] } }

🔹 Méthode 4: featured()
   └── Récupérer propriétés en vedette (is_featured)
   └── Retourner: { success, data: { properties: [...] } }

🔹 Méthode 5: nearby(Request $request)
   └── Récupérer latitude, longitude, radius
   └── Calculer proximité
   └── Retourner: { success, data: { properties: [...] } }
```

### B. Opérations CRUD

```
🔹 Méthode 6: store(Request $request)
   └── Valider données (title, price, type, etc.)
   └── Gérer upload photos (max 20, max 5MB)
   └── Calculer star_rating automatique
   └── Créer propriété
   └── Lier owner/agent
   └── Retourner: { success, data: property, status: 201 }

🔹 Méthode 7: update(Request $request, $id)
   └── Vérifier propriété existe
   └── Vérifier permission (owner/agent/admin)
   └── Valider données
   └── Mettre à jour
   └── Retourner: { success, data: property }

🔹 Méthode 8: destroy($id)
   └── Vérifier permission
   └── Supprimer (ou soft delete)
   └── Supprimer photos associées
   └── Retourner: { success, message }
```

### C. Validation Admin

```
🔹 Méthode 9: validate(Request $request, $id)
   └── Vérifier permission admin
   └── Récupérer propriété
   └── Valider nombre étoiles (1-5)
   └── Changer status en 'validated'
   └── Notifier propriétaire/agent
   └── Retourner: { success, message }

🔹 Méthode 10: reject(Request $request, $id)
   └── Vérifier permission admin
   └── Récupérer propriété
   └── Enregistrer motif rejet
   └── Changer status en 'rejected'
   └── Notifier propriétaire/agent
   └── Retourner: { success, message }
```

### D. Fonctionnalités Spéciales

```
🔹 Méthode 11: getFavorites(Request $request)
   └── Récupérer favoris de l'utilisateur
   └── Retourner: { success, data: { properties: [...] } }

🔹 Méthode 12: addToFavorites(Request $request)
   └── Valider property_id
   └── Ajouter aux favoris
   └── Retourner: { success, message }

🔹 Méthode 13: removeFromFavorites($id)
   └── Supprimer des favoris
   └── Retourner: { success, message }

🔹 Méthode 14: occupy(Request $request, $id)
   └── Vérifier permission (owner/admin)
   └── Valider user_id (locataire)
   └── Marquer comme occupée
   └── Enregistrer URL contrat si fourni
   └── Retourner: { success, message }

🔹 Méthode 15: uploadContract(Request $request, $id)
   └── Valider fichier PDF
   └── Stocker contrat
   └── Mettre à jour contract_url
   └── Retourner: { success, message }

🔹 Méthode 16: createInquiry(Request $request)
   └── Valider property_id, message
   └── Créer demande de renseignements
   └── Notifier propriétaire/agent
   └── Retourner: { success, message }
```

---

## 4️⃣ PAYMENTCONTROLLER - Séquence d'Implémentation

```
🔹 Méthode 1: index(Request $request)
   └── Récupérer filtres (status, type)
   └── Paginer
   └── Retourner: { success, data: { payments: {...} } }

🔹 Méthode 2: show($id)
   └── Récupérer paiement
   └── Retourner: { success, data: payment }

🔹 Méthode 3: store(Request $request)
   └── Valider données paiement
   └── Créer enregistrement paiement
   └── Retourner: { success, data: payment, status: 201 }

🔹 Méthode 4: initiateMobileMoney(Request $request)
   └── Valider: amount, phone_number, operator, payment_type
   └── operator doit être: 'toogocel' ou 'moov'
   └── payment_type: 'rent', 'deposit', 'commission', 'subscription'
   └── Créer transaction
   └── Appeler API Mobile Money (Toogocel/Moov)
   └── Stocker transaction_id
   └── Retourner: { success, data: { transaction_id, status } }

🔹 Méthode 5: verifyMobileMoney(Request $request)
   └── Valider transaction_id
   └── Appeler API pour vérifier statut
   └── Mettre à jour statut paiement
   └── Si réussi: créditer destinataire
   └── Retourner: { success, data: { status, payment } }

🔹 Méthode 6: callbackMobileMoney(Request $request)
   └── Réception webhook du opérateur
   └── Vérifier signature
   └── Mettre à jour transaction
   └── Déclencher actions post-paiement
   └── Retourner: OK pour operator

🔹 Méthode 7: getMethods()
   └── Récupérer méthodes de paiement disponibles
   └── Retourner: { success, data: { methods: [...] } }

🔹 Méthode 8: getPropertyPayments($propertyId)
   └── Récupérer paiements liés à une propriété
   └── Retourner: { success, data: { payments: [...] } }

🔹 Méthode 9: getContractPayments($contractId)
   └── Récupérer paiements liés à un contrat
   └── Retourner: { success, data: { payments: [...] } }
```

---

## 5️⃣ SUBSCRIPTIONCONTROLLER - Séquence d'Implémentation

```
🔹 Méthode 1: index(Request $request)
   └── Récupérer abonnements utilisateur
   └── Filtrer par status si spécifié
   └── Paginer
   └── Retourner: { success, data: { subscriptions: {...} } }

🔹 Méthode 2: show($id)
   └── Récupérer abonnement
   └── Vérifier permission
   └── Retourner: { success, data: subscription }

🔹 Méthode 3: getPlans()
   └── Récupérer tous les plans disponibles
   └── Retourner: { success, data: { plans: [...] } }

   Plan format:
   {
     "id": 1,
     "name": "Premium",
     "price": 50000,
     "duration_days": 30,
     "features": ["propriétés illimitées", "stats avancées"]
   }

🔹 Méthode 4: store(Request $request)
   └── Valider plan_id
   └── Créer abonnement
   └── Status: 'pending'
   └── Initier paiement
   └── Retourner: { success, data: subscription }

🔹 Méthode 5: renew(Request $request, $id)
   └── Vérifier abonnement existe
   └── Créer nouveau période
   └── Initier paiement
   └── Retourner: { success, message }

🔹 Méthode 6: cancel(Request $request, $id)
   └── Vérifier permission (propriétaire admin)
   └── Changer status en 'cancelled'
   └── Pas de remboursement
   └── Retourner: { success, message }

🔹 Méthode 7: getStatistics($id)
   └── Récupérer stats abonnement
   └── Nombre propriétés publiées
   └── Nombre vues
   └── Nombre contacts
   └── Retourner: { success, data: { stats } }

🔹 Méthode 8: handlePaymentSuccess($subscriptionId)
   └── Called after payment callback
   └── Changer status en 'active'
   └── Définir dates début et fin
   └── Retourner: { success }
```

---

## 6️⃣ CONTRACTCONTROLLER - Séquence d'Implémentation

```
🔹 Méthode 1: index(Request $request)
   └── Récupérer contrats utilisateur
   └── Filtrer par status
   └── Paginer
   └── Retourner: { success, data: { contracts: {...} } }

🔹 Méthode 2: show($id)
   └── Récupérer contrat
   └── Vérifier permission
   └── Retourner: { success, data: contract }

🔹 Méthode 3: getTemplates()
   └── Récupérer modèles de contrats
   └── Retourner: { success, data: { templates: [...] } }

🔹 Méthode 4: store(Request $request)
   └── Valider: property_id, type, amount, dates
   └── Créer contrat (status: 'draft')
   └── Générer PDF si template
   └── Retourner: { success, data: contract, status: 201 }

🔹 Méthode 5: update(Request $request, $id)
   └── Vérifier permission
   └── Mettre à jour données
   └── Regenerate PDF si nécessaire
   └── Retourner: { success, data: contract }

🔹 Méthode 6: sign(Request $request, $id)
   └── Vérifier contrat existe
   └── Vérifier permission signer
   └── Enregistrer signature (base64 ou image)
   └── Changer status en 'signed' ou 'active'
   └── Notifier autres parties
   └── Retourner: { success, message }

🔹 Méthode 7: terminate(Request $request, $id)
   └── Vérifier permission
   └── Valider raison (optionnel)
   └── Changer status en 'terminated'
   └── Notifier parties
   └── Retourner: { success, message }

🔹 Méthode 8: getPayments($id)
   └── Récupérer paiements liés au contrat
   └── Retourner: { success, data: { payments: [...] } }

🔹 Méthode 9: download($id)
   └── Générer/generate PDF
   └── Retourner download file ou URL

🔹 Méthode 10: calculateCommission(Request $request)
   └── Valider amount, commission_rate
   └── Calculer commission
   └── Retourner: {
     "total_amount": 1500000,
     "commission_rate": 75,
     "commission_amount": 112500,
     "owner_amount": 1387500
   }
```

---

## 7️⃣ CHATCONTROLLER (Conversations & Messages) - Séquence

### A. Conversations

```
🔹 Méthode 1: index(Request $request)
   └── Récupérer conversations utilisateur
   └── Filtrer par status (open/closed)
   └── Paginer
   └── Pour agents: conversations assignées
   └── Pour admin: toutes conversations
   └── Retourner: { success, data: { conversations: {...} } }

🔹 Méthode 2: show($id)
   └── Récupérer conversation
   └── Vérifier permission
   └── Marquer comme lu
   └── Retourner: { success, data: conversation }

🔹 Méthode 3: store(Request $request)
   └── Valider: property_id, client_id (optionnel)
   └── Créer conversation
   └── Assigner agent automatiquement
   └── Retourner: { success, data: conversation, status: 201 }

🔹 Méthode 4: getOrCreate(Request $request)
   └── Vérifier si conversation existe déjà
   └── Si oui: retourner conversation existante
   └── Sinon: créer nouvelle
   └── Retourner: { success, data: conversation }

🔹 Méthode 5: close($id)
   └── Vérifier permission
   └── Changer status en 'closed'
   └── Retourner: { success, message }

🔹 Méthode 6: markAsRead($id)
   └── Marquer tous messages comme lus
   └── Retourner: { success, message }
```

### B. Messages

```
🔹 Méthode 7: getMessages(Request $request, $conversationId)
   └── Récupérer messages conversation
   └── Paginer (50 par page)
   └── Marquer lus automatiquement
   └── Retourner: { success, data: { messages: {...} } }

🔹 Méthode 8: sendMessage(Request $request, $conversationId)
   └── Valider: message, type (text/visit_request/property_confirmed)
   └── Créer message
   └── Marquer sender comme lecteur
   ++ Déclencher notification au destinataire
   ++ WebSocket broadcast si disponible
   └── Retourner: { success, data: message, status: 201 }

🔹 Méthode 9: sendVisitRequest(Request $request, $conversationId)
   ++ Utiliser template visit_request
   ++ Inclure propriété
   ++ Créer message type 'visit_request'
   └── Retourner: { success, data: message }

🔹 Méthode 10: sendPropertyConfirmation(Request $request, $conversationId)
   ++ Utiliser template property_confirmed
   ++ Créer message type 'property_confirmed'
   └── Retourner: { success, data: message }

🔹 Méthode 11: markMessageAsRead($messageId)
   ++ Marquer message individuel comme lu
   └── Retourner: { success }
```

---

## 8️⃣ NOTIFICATIONCONTROLLER - Séquence d'Implémentation

```
🔹 Méthode 1: index(Request $request)
   └── Récupérer notifications utilisateur
   └── Paginer
   └── Retourner: { success, data: { notifications: {...} } }

🔹 Méthode 2: unread(Request $request)
   └── Récupérer notifications non lues
   └── Retourner: { success, data: { notifications: [...] } }

🔹 Méthode 3: markAsRead($id)
   └── Marquer notification comme lue
   └── Retourner: { success }

🔹 Méthode 4: markAllAsRead(Request $request)
   └── Marquer toutes comme lues
   └── Retourner: { success }

🔹 Méthode 5: destroy($id)
   ++ Supprimer notification
   └── Retourner: { success }

🔹 Méthode 6: create(Request $request) [Interne/Admin]
   ++ Créer notification manuellement
   ++ Valider: user_id, type, title, message
   ++ Stocker
   ++ Déclencher push notification si activée
   └── Retourner: { success, data: notification }

🔹 Méthode 7: sendBulk(Request $request) [Admin]
   ++ Envoyer à plusieurs utilisateurs
   ++ Valider: user_ids, type, title, message
   ++ Créer pour chaque
   ++ Retourner: { success, count: X }
```

### Types de Notifications à Implémenter :

```php
const TYPES = [
    'property_validated' => '/properties/{id}',
    'property_rejected' => '/properties/{id}',
    'agent_validated' => '/profile',
    'owner_validated' => '/profile',
    'new_inquiry' => '/chat',
    'new_message' => '/chat/{id}',
    'payment_received' => '/payments',
    'agent_commission' => '/agent/commissions',
    'new_viewing' => '/owner/viewings',
    'subscription_expiring' => '/subscription',
    'contract_ending' => '/contracts/{id}',
];
```

---

## 9️⃣ ADMINCONTROLLER - Séquence d'Implémentation

### A. Dashboard & Stats

```
🔹 Méthode 1: dashboard()
   ++ Calculer statistiques globales
   ++ total_users, total_properties, total_transactions
   ++ pending_validations, revenue
   ++ properties_by_type
   ++ recent_activity
   ++ Retourner: { success, data: { stats } }

🔹 Méthode 2: getPendingValidations()
   ++ Récupérer agents en attente
   ++ Récupérer propriétaires en attente
   ++ Récupérer propriétés en attente
   ++ Retourner: { success, data: { agents, owners, properties } }

🔹 Méthode 3: getMonthlyGrowth(Request $request)
   ++ Valider months (défaut: 12)
   ++ Calculer croissance mensuelle
   ++ new_users, new_properties, new_transactions
   ++ Retourner: { success, data: { growth: [...] } }
```

### B. Gestion Propriétés Admin

```
🔹 Méthode 4: getAllProperties(Request $request)
   ++ Récupérer toutes propriétés (admin)
   ++ Filtres: status, type, city
   ++ Paginer
   ++ Retourner: { success, data: { properties, statistics } }

🔹 Méthode 5: getValidatedProperties(Request $request)
   ++ Propriétés validées seulement
   ++ Retourner: { success, data: { properties: {...} } }

🔹 Méthode 6: validateProperty(Request $request, $id)
   ++ Valider nombre étoiles
   ++ Changer status en 'validated'
   ++ Notifier propriétaire
   ++ Retourner: { success, message }

🔹 Méthode 7: rejectProperty(Request $request, $id)
   ++ Valider reason
   ++ Changer status en 'rejected'
   ++ Notifier propriétaire
   ++ Retourner: { success, message }

🔹 Méthode 8: createProperty(Request $request)
   ++ Admin peut créer sans validation
   ++ Status auto: 'validated'
   ++ Gérer photos upload
   ++ Retourner: { success, data: property, status: 201 }

🔹 Méthode 9: deleteProperty($id)
   ++ Supprimer propriété
   ++ Retourner: { success, message }
```

### C. Gestion Retraits

```
🔹 Méthode 10: getWithdrawals(Request $request)
   ++ Récupérer demandes de retrait
   ++ Filtrer par status (pending/approved/rejected)
   ++ Paginer
   ++ Retourner: { success, data: { withdrawals: {...} } }

🔹 Méthode 11: approveWithdrawal(Request $request, $id)
   ++ Vérifier solde suffisant
   ++ Traiter paiement
   ++ Changer status en 'approved'
   ++ Notifier demandeur
   ++ Retourner: { success, message }

🔹 Méthode 12: rejectWithdrawal(Request $request, $id)
   ++ Valider reason
   ++ Rembourser si nécessaire
   ++ Changer status en 'rejected'
   ++ Notifier demandeur
   ++ Retourner: { success, message }

🔹 Méthode 13: getWithdrawalStats()
   ++ Total pending, approved, rejected
   ++ Montants par période
   ++ Retourner: { success, data: { stats } }
```

### D. Rapports

```
🔹 Méthode 14: getReport(Request $request, $type)
   ++ Type: 'monthly', 'quarterly', 'annual', 'custom'
   ++ Valider dates si custom
   ++ Générer rapport
   ++ Retourner: { success, data: report }

🔹 Méthode 15: getUserReport($userId)
   ++ Générer rapport pour un utilisateur
   ++ Activités, transactions, propriétés
   ++ Retourner: { success, data: report }

🔹 Méthode 16: getPropertyInquiries($propertyId)
   ++ Récupérer demandes pour propriété
   ++ Retourner: { success, data: { inquiries: [...] } }

🔹 Méthode 17: getPropertyViewings($propertyId)
   ++ Récupérer visites programmées/réalisées
   ++ Retourner: { success, data: { viewings: [...] } }
```

---

## 🔟 DASHBOARDCONTROLLER - Séquence d'Implémentation

```
🔹 Méthode 1: admin()
   ++ Statistiques admin (voir AdminController.dashboard)
   ++ Retourner: { success, data: stats }

🔹 Méthode 2: agent()
   ++ Récupérer stats agent:
   ++ total_properties, total_commissions
   ++ pending_commissions, completed_sales
   ++ recent_properties, performance_metrics
   ++ Retourner: { success, data: stats }

🔹 Méthode 3: owner()
   ++ Récupérer stats propriétaire:
   ++ total_properties, occupied_properties
   ++ pending_requests, total_earnings
   ++ recent_inquiries, upcoming_viewings
   ++ Retourner: { success, data: stats }

🔹 Méthode 4: client()
   ++ Récupérer stats client:
   ++ saved_properties_count
   ++ recent_searches
   ++ viewed_properties
   ++ recommended_properties
   ++ Retourner: { success, data: stats }
```

---

## 📊 MATRICE DES DÉPENDANCES ENTRE CONTROLLERS

```
AuthController
    │
    ├──► UserController (besoin token auth)
    │       │
    │       ├──► PropertyController (propriétés liées user)
    │       │       │
    │       │       ├──► PaymentController (paiements biens)
    │       │       ├──► ContractController (contrats biens)
    │       │       └──► SubscriptionController (abonnements)
    │       │
    │       ├──► ChatController (conversations liées user)
    │       │       │
    │       │       └──► NotificationController (notifications messages)
    │       │
    │       └──► AdminController (si user est admin)
    │               │
    │               ├──► DashboardController (stats admin)
    │               └──► [tous les autres controllers avec permissions admin]
    │
    └──► NotificationController (notifications auth)
```

---

## 🔄 FLUX DE DONNÉES TYPiques

### Inscription → Validation → Connexion

```
1. POST /auth/register
   └── Crée user avec status: 'pending'
   └── agent_profile: validation_status: 'pending'
   
2. GET /admin/pending-validations (Admin)
   
3. POST /admin/agents/{id}/validate (Admin)
   └── Change validation_status: 'validated'
   └── Envoie notification
   
4. POST /auth/login
   └── Vérifie validation_status
   └── Retourne token si validé
```

### Création Propriété → Validation → Publication

```
1. POST /properties (Agent/Owner)
   └── Crée avec status: 'pending'
   
2. GET /admin/pending-validations (Admin)
   
3. POST /admin/properties/{id}/validate (Admin)
   └── Change status: 'validated'
   └── Change star_rating
   └── Envoie notification
   
4. GET /properties (Clients)
   └── Propriété visible si status: 'validated'
```

### Paiement → Contrat → Occupation

```
1. POST /payments/mobile-money/initiate
   └── Crée transaction pending
   
2. Webhook callback
   └── Change transaction status: 'completed'
   
3. POST /contracts
   └── Crée contrat si paiement réussi
   
4. POST /properties/{id}/occupy
   └── Marque propriété comme occupée
```

---

## ✅ CHECKLIST CONTRÔLEURS

### AuthController
- [ ] register avec validation email/phone unique
- [ ] login avec vérification validation_status
- [ ] logout avec blacklist token
- [ ] refresh token avec JWT
- [ ] forgot/reset password

### UserController
- [ ] CRUD complet avec permissions
- [ ] Validation agents/owners
- [ ] Filtrage par type et status

### PropertyController
- [ ] CRUD complet
- [ ] Système de filtrage
- [ ] Upload photos (max 20, 5MB)
- [ ] Calcul automatique star_rating
- [ ] Favoris
- [ ] Occupation

### PaymentController
- [ ] Mobile Money Toogocel
- [ ] Mobile Money Moov
- [ ] Webhook callback
- [ ] Vérification transactions

### SubscriptionController
- [ ] Plans multiples
- [ ] Renouvellement automatique
- [ ] Statistiques

### ContractController
- [ ] CRUD contrats
- [ ] Signature électronique
- [ ] Génération PDF
- [ ] Calcul commission

### ChatController
- [ ] Conversations
- [ ] Messages temps réel (WebSocket optionnel)
- [ ] Types messages spéciaux

### NotificationController
- [ ] CRUD notifications
- [ ] Types multiples
- [ ] Push notifications (Firebase optionnel)

### AdminController
- [ ] Dashboard complet
- [ ] Validation en masse
- [ ] Retraits
- [ ] Rapports

---

*Document généré pour le projet ORIZON - Guide Controllers Backend*

