# Plan de Modification - Section Admin

## Résumé de l'Analyse

### ✅ Déjà Implémenté:
1. **admin_notifications_screen.dart** - Écran avec 6 sous-sections
2. **admin_validations_screen.dart** - Validation/réjection avec motif
3. **admin_transactions_screen.dart** - Transactions avec filtres complets

### ❌ À Faire:

#### 1. Mettre à jour main.dart
- Ajouter la route `/admin/notifications`
- Remplacer `/admin/withdrawals` par `/admin/transactions` dans le menu
- Ajouter l'accès aux notifications depuis le dashboard admin

#### 2. Mettre à jour admin_dashboard_screen.dart
- Remplacer "Retraits" par "Transactions" dans la sidebar
- Ajouter un bouton/badge pour les notifications

#### 3. Backend (Requis)
- Envoi d'email lors de la validation/rejection d'agent/propriétaire
- Génération du matricule pour les propriétaires validés
- Création de notifications pour les événements

---

## Détails des Modifications

### Fichier 1: main.dart
```dart
// Ajouter cette route
'/admin/notifications': (context) => const AdminNotificationsScreen(),
```

### Fichier 2: admin_dashboard_screen.dart
- Changer "Retraits" → "Transactions" dans la navigation
- Ajouter un indicateur pour les notifications en attente

