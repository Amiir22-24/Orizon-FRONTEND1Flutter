# Action Plan - Unused Files Cleanup

**Generated:** 27 janvier 2026  
**Target:** Remove unused/orphaned files from Orizon Mobile

---

## 🎯 Priorité 1: Suppression Immédiate (5 min)

### Action 1.1: Supprimer le widget duplicate
```powershell
# Supprimer google_maps_location_picker.dart (c'est un duplicate)
Remove-Item -Path "c:\project\mobile\flutter\orizon_mobile\lib\features\property\widgets\google_maps_location_picker.dart" -Force

# Vérifier la suppression
Get-Item -Path "c:\project\mobile\flutter\orizon_mobile\lib\features\property\widgets\google_maps_location_picker.dart" -ErrorAction SilentlyContinue
```

---

## 🔶 Priorité 2: Ajouter les Routes Manquantes dans main.dart

Si ces écrans **DOIVENT** être accessibles, ajouter leurs routes dans `main.dart`:

### Routes à Ajouter - Admin Screens

```dart
// Dans la section admin routes de main.dart, ajouter:

'/admin/activity-feed': (context) => const AdminActivityFeedScreen(),
'/admin/agents': (context) => const AdminAgentsScreen(),
'/admin/owners': (context) => const AdminOwnersScreen(),
'/admin/user/:id': (context) {
  final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
  return AdminUserDetailScreen(userId: args?['userId'] ?? 0);
},
'/admin/conversation-search': (context) => const AdminConversationSearchScreen(),
```

### Routes à Ajouter - Owner Screens

```dart
// Dans la section owner routes de main.dart, ajouter:

'/owner/agents': (context) => const OwnerAgentsScreen(),
'/owner/occupants': (context) => const OwnerOccupantsScreen(),
'/owner/transactions': (context) => const OwnerTransactionsScreen(),
'/owner/chat': (context) => const OwnerChatListScreen(),
'/owner/notifications': (context) => const OwnerNotificationsScreen(),
```

### Routes à Ajouter - Agent Screens

```dart
// Dans la section agent routes de main.dart, ajouter:

'/agent/chat': (context) => const AgentChatListScreen(),
'/agent/notifications': (context) => const AgentNotificationsScreen(),
```

---

## 🔴 Priorité 3: Suppression (Si pas de routes ajoutées)

Si les écrans orphelins ne doivent **PAS** être accessibles, les supprimer:

### Admin Screens à Supprimer
```powershell
# Supprimer les écrans admin orphelins
$adminOrphanFiles = @(
    "admin_activity_feed_screen.dart",
    "admin_agents_screen.dart",
    "admin_owners_screen.dart",
    "admin_user_detail_screen.dart",
    "admin_conversation_search_screen.dart"
)

foreach ($file in $adminOrphanFiles) {
    $path = "c:\project\mobile\flutter\orizon_mobile\lib\features\admin\screens\$file"
    if (Test-Path $path) {
        Remove-Item -Path $path -Force
        Write-Host "Supprimé: $file"
    }
}
```

### Owner Screens à Supprimer
```powershell
# Supprimer les écrans owner orphelins
$ownerOrphanFiles = @(
    "owner_agents_screen.dart",
    "owner_occupants_screen.dart",
    "owner_transactions_screen.dart",
    "owner_chat_list_screen.dart",
    "owner_notifications_screen.dart"
)

foreach ($file in $ownerOrphanFiles) {
    $path = "c:\project\mobile\flutter\orizon_mobile\lib\features\owner\screens\$file"
    if (Test-Path $path) {
        Remove-Item -Path $path -Force
        Write-Host "Supprimé: $file"
    }
}
```

### Agent Screens à Supprimer
```powershell
# Supprimer les écrans agent orphelins
$agentOrphanFiles = @(
    "agent_chat_list_screen.dart",
    "agent_notifications_screen.dart"
)

foreach ($file in $agentOrphanFiles) {
    $path = "c:\project\mobile\flutter\orizon_mobile\lib\features\agent\screens\$file"
    if (Test-Path $path) {
        Remove-Item -Path $path -Force
        Write-Host "Supprimé: $file"
    }
}
```

---

## 📋 Vérification Post-Nettoyage

### Étape 1: Vérifier l'absence d'erreurs de compilation
```bash
cd c:\project\mobile\flutter\orizon_mobile
flutter pub get
flutter analyze
```

### Étape 2: Vérifier que les fichiers importants ne sont pas importés ailleurs
```bash
# Avant suppression, chercher les références
grep -r "admin_activity_feed_screen" lib/
grep -r "owner_agents_screen" lib/
grep -r "agent_chat_list_screen" lib/
```

### Étape 3: Lancer les tests (si disponibles)
```bash
flutter test
```

---

## 📊 Résultats Attendus

### Avant Nettoyage
- Total fichiers .dart: 128
- Fichiers orphelins: 13
- Vrais inutilisés: 1
- Lignes supprimables: ~2500

### Après Nettoyage (Scénario maximal)
- Total fichiers .dart: 114
- Réduction: 11%
- Lignes supprimées: ~2500
- Impact: Aucun impact fonctionnel si les routes sont bien versionnées

---

## ⚠️ Checkpoints Critiques

### Avant toute suppression:
- [ ] Backup du projet
- [ ] Git commit des changements actuels
- [ ] Vérifier qu'aucun lien externe ne pointe vers ces fichiers
- [ ] Documenter pourquoi vous supprimez (si demande future)

### Après suppression:
- [ ] `flutter analyze` doit être clean
- [ ] `flutter pub get` doit réussir
- [ ] Les imports non trouvés doivent être corrigés
- [ ] Tester les écrans existants

---

## 🔍 Filtre de Recherche pour Vérifier les Références

Avant de supprimer un fichier, cherchez toutes les références:

```bash
# Exemple pour admin_activity_feed_screen.dart
grep -r "admin_activity_feed_screen" c:\project\mobile\flutter\orizon_mobile\lib\

# Exemple pour owner_agents_screen.dart
grep -r "owner_agents_screen" c:\project\mobile\flutter\orizon_mobile\lib\
```

Si le résultat est vide ou ne montre que le fichier lui-même, c'est sûr de supprimer.

---

## 📝 Recommandation Finale

### Option A: Minimal (Recommandé)
1. ✅ Supprimer `google_maps_location_picker.dart` (100% duplicate)
2. ✅ Vérifier les services/providers (tous utilisés, NE PAS TOUCHER)
3. ✅ Documenter les écrans orphelins pour décision ultérieure

**Temps estimé:** 10 min  
**Risque:** ZÉRO  
**Impact:** +5% clarté du code

### Option B: Agressif
1. ✅ Supprimer les 14 fichiers inutilisés
2. ✅ Vérifier et corriger les imports rompus
3. ✅ Tester entièrement l'application

**Temps estimé:** 2 heures  
**Risque:** FAIBLE (si tests complets)  
**Impact:** +11% clarté du code

### Option C: Conservative (Ajouter les routes)
1. ✅ Ajouter toutes les routes manquantes dans main.dart
2. ✅ Garder tous les fichiers
3. ✅ Documenter les nouvelles routes

**Temps estimé:** 30 min  
**Risque:** ZÉRO  
**Impact:** +0% clarté, mais +100% accessibilité

---

*Plan d'action généré le 27 janvier 2026 par AI Code Analysis*
