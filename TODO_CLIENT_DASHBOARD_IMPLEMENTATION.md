# Plan d'Implémentation - Tableau de Bord Client Complet

## Sections à Implémenter

### 1. Propriétés Disponibles
- [ ] Afficher toutes les propriétés non occupées (triées du plus récent au plus ancien)
- [ ] Filtres par structures/équipements disponibles
- [ ] Barre de recherche par nom de lieu ou localisation Google Maps (5-10km radius)
- [ ] Bouton de discussion sur chaque propriété pour chatter avec l'agent
- [ ] Système de notation étoilée (5 étoiles) basé sur les structures
- [ ] Galerie d'images avec défilement automatique si > 1 photo
- [ ] Bouton "Mettre en favori"

### 2. Favoris
- [ ] Section dédiée aux propriétés mises en favori
- [ ] Afficher uniquement les propriétés non encore occupées
- [ ] Accès rapide aux détails et discussion

### 3. Notifications Client
- [ ] Réception de messages chat
- [ ] Validation d'occupation de propriété
- [ ] Propriété favorite occupée par quelqu'un d'autre
- [ ] Transaction réussie vers le propriétaire

### 4. Transactions
- [ ] Effectuer paiements Flooz/Tmoney vers propriétaire
- [ ] Génération automatique des reçus après transaction
- [ ] Liste des reçus (du plus récent au plus ancien)
- [ ] Détails de chaque transaction

### 5. Chat Client
- [ ] Discussion avec agents (avec info propriété dans le header)
- [ ] Discussion avec propriétaire (après occupation validée)
- [ ] Discussion avec admin
- [ ] Bouton de redirection vers les différents chats après validation

### 6. Aide/Support
- [ ] Chat direct avec admin
- [ ] Bouton WhatsApp pour contact direct

## Structure du Nouveau Dashboard

### Navigation Bottom avec 6 onglets:
1. **🏠 Propriétés** - Liste filtrable des propriétés disponibles
2. **❤️ Favoris** - Propriétés mises en favori
3. **🔔 Notifications** - Centre de notifications
4. **💳 Transactions** - Paiements et reçus
5. **💬 Messages** - Chat avec agents/propriétaires/admin
6. **🆘 Aide** - Support et aide

### État des Écrans Existants:
- ✅ client_properties_filter_screen.dart - Existe et fonctionnel
- ✅ client_favorites_screen.dart - Existe et fonctionnel
- ✅ client_notifications_screen.dart - Existe
- ✅ client_transactions_screen.dart - Existe
- ✅ client_receipts_screen.dart - Existe
- ✅ client_help_screen.dart - Existe
- ✅ client_chat_list_screen.dart - Existe

## Plan d'Implémentation

### Phase 1: Restructuration du Dashboard
1. **Modifier client_dashboard_screen.dart**
   - Remplacer les tabs par un BottomNavigationBar
   - Créer 6 sections principales
   - Implémenter la navigation entre sections

### Phase 2: Intégration des Écrans Existants
1. **Vérifier et corriger les imports**
2. **Ajouter la navigation depuis le dashboard**
3. **S'assurer que tous les écrans sont accessibles**

### Phase 3: Améliorations Fonctionnelles
1. **Ajouter les boutons de chat sur les propriétés**
2. **Implémenter le système de favoris**
3. **Améliorer les notifications**
4. **Finaliser les transactions et reçus**

## Fichiers à Modifier

### Principal:
- `lib/features/client/screens/client_dashboard_screen.dart` - Refonte complète

### Secondaires:
- Vérifier tous les écrans client pour cohérence
- Mettre à jour les routes si nécessaire

## Tests Requís

- [ ] Navigation entre toutes les sections
- [ ] Accès aux filtres de propriétés
- [ ] Système de favoris fonctionnel
- [ ] Notifications reçues
- [ ] Transactions et génération de reçus
- [ ] Chat avec agents/propriétaires/admin
- [ ] Bouton WhatsApp dans l'aide
