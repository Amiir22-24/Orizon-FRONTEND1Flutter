# PLAN: DISCUSSIONS & PAIEMENTS STRIPE

## PHASE 1: BOUTON "DISCUTER" SUR LES CARTES DE PROPRIÉTÉS
==========================================================

### Fichiers à modifier:
1. `lib/features/client/widgets/client_property_card.dart` - Ajouter bouton "Discuter"
2. `lib/features/home/widgets/property_card.dart` - Ajouter bouton "Discuter"
3. `lib/features/favorites/screens/favorites_screen.dart` - Ajouter bouton dans la grille
4. `lib/features/client/screens/client_favorites_screen.dart` - Ajouter bouton dans la grille

### Modifications:
- Bouton "Discuter" (Icon: Icons.chat) à côté du bouton "Voir"
- Navigation vers ChatDetailScreen avec la conversation

---

## PHASE 2: AMÉLIORATION INTERFACE DISCUSSIONS ( STYLE WHATSAPP )
===================================================================

### Fichiers à modifier:
1. `lib/features/client/screens/client_discussions_screen.dart`
2. `lib/features/chat/screens/chat_detail_screen.dart`

### Modifications:
- **Header avec photo de profil et nom de l'agent**
- **Propriété associée affichée clairement**
- **Bulles de messages style WhatsApp** (vert/gris)
- **Indicateur de statut en ligne**
- **Bouton d'appel rapide**

---

## PHASE 3: INTÉGRATION STRIPE - PAIEMENTS
============================================

### Fichiers à créer:
1. `lib/core/services/stripe_service.dart` - Service Stripe
2. `lib/core/models/payment_type.dart` - Modèle des types de paiement

### Fichiers à modifier:
1. `lib/core/providers/payment_provider.dart` - Ajouter méthodes Stripe
2. `lib/core/services/payment_service.dart` - Ajouter endpoints Stripe
3. `lib/features/client/screens/client_transactions_screen.dart` - Refonte complète

### Types de paiement à implémenter:
- **Loyer mensuel** (monthly_rent)
- **Caution** (security_deposit)  
- **Frais d'agence** (agency_fees)

### Flux de paiement:
1. Liste des propriétés occupées (dynamique depuis le backend)
2. Sélection de la propriété
3. Liste des types de paiement disponibles
4. Sélection du type + montant
5. Choix Stripe (Carte bancaire)
6. Paiement
7. Reçu

---

## PHASE 4: BACKEND - ENDPOINTS STRIPE
========================================

### Nouveaux endpoints à créer:
```
POST /api/stripe/create-payment-intent
POST /api/stripe/confirm-payment
GET /api/stripe/payment-status/{id}
POST /api/stripe/webhook

GET /api/occupations/client/{clientId} - Propriétés occupées
GET /api/payment-types - Types de paiement disponibles
```

---

## PROGRESS
===========

- [ ] Phase 1: Bouton "Discuter" sur les cartes
- [ ] Phase 2: Amélioration interface discussions
- [ ] Phase 3: Intégration Stripe frontend
- [ ] Phase 4: Backend endpoints Stripe

