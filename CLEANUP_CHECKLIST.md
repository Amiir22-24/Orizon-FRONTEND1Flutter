# 📋 Feuille de Contrôle - Fichiers Inutilisés

Imprimez cette page et cochez au fur et à mesure!

---

## 🔴 SECTION 1: SUPPRESSION IMMÉDIATE

### ☑️ Fichier Duplicate

```
☐ google_maps_location_picker.dart
  Chemin: lib/features/property/widgets/google_maps_location_picker.dart
  Status: UNUSED DUPLICATE
  Action: DELETE
  
  ☐ Vérifier: Aucun import externe trouvé
  ☐ Supprimer le fichier
  ☐ Exécuter: flutter analyze
  ☐ Vérifier: Pas d'erreurs
  ☐ Git commit: "Remove duplicate google_maps_location_picker.dart"
```

**Temps estimé:** 5 minutes

---

## 🟡 SECTION 2: ÉCRANS ORPHELINS - À DÉCIDER

### Pour CHAQUE écran orphelin:
```
DÉCISION: ☐ AJOUTER ROUTE    ☐ SUPPRIMER    ☐ LAISSER TEL QUEL
```

### Admin Screens (5 fichiers)

```
1. admin_activity_feed_screen.dart
   Chemin: lib/features/admin/screens/
   
   Analyse:
   ☐ Lire le contenu du fichier
   ☐ Vérifier s'il y a du code utile
   ☐ Chercher des TODO/commentaires
   
   Décision:
   ☐ AJOUTER ROUTE: '/admin/activity-feed'
   ☐ SUPPRIMER le fichier
   ☐ LAISSER (revenir plus tard)
   
   Si AJOUTER ROUTE:
   ☐ Ajouter route en main.dart
   ☐ Tester l'accès à l'écran
   ☐ Vérifier les imports
   
   Si SUPPRIMER:
   ☐ Supprimer le fichier
   ☐ flutter analyze
   ☐ Git commit
```

```
2. admin_agents_screen.dart
   Chemin: lib/features/admin/screens/
   
   ☐ Lire contenu
   ☐ Décision: ☐ ROUTE    ☐ DELETE    ☐ SKIP
   ☐ Exécuter action
   ☐ Vérifier
   ☐ Git commit (si change)
```

```
3. admin_owners_screen.dart
   Chemin: lib/features/admin/screens/
   
   ☐ Lire contenu
   ☐ Décision: ☐ ROUTE    ☐ DELETE    ☐ SKIP
   ☐ Exécuter action
   ☐ Vérifier
   ☐ Git commit (si change)
```

```
4. admin_user_detail_screen.dart
   Chemin: lib/features/admin/screens/
   
   ☐ Lire contenu
   ☐ Décision: ☐ ROUTE    ☐ DELETE    ☐ SKIP
   ☐ Exécuter action
   ☐ Vérifier
   ☐ Git commit (si change)
```

```
5. admin_conversation_search_screen.dart
   Chemin: lib/features/admin/screens/
   
   ☐ Lire contenu
   ☐ Décision: ☐ ROUTE    ☐ DELETE    ☐ SKIP
   ☐ Exécuter action
   ☐ Vérifier
   ☐ Git commit (si change)
```

### Owner Screens (5 fichiers)

```
6. owner_agents_screen.dart
   Chemin: lib/features/owner/screens/
   
   ☐ Lire contenu
   ☐ Décision: ☐ ROUTE    ☐ DELETE    ☐ SKIP
   ☐ Exécuter action
   ☐ Vérifier
   ☐ Git commit (si change)
```

```
7. owner_occupants_screen.dart
   Chemin: lib/features/owner/screens/
   
   ☐ Lire contenu
   ☐ Décision: ☐ ROUTE    ☐ DELETE    ☐ SKIP
   ☐ Exécuter action
   ☐ Vérifier
   ☐ Git commit (si change)
```

```
8. owner_transactions_screen.dart
   Chemin: lib/features/owner/screens/
   
   ☐ Lire contenu
   ☐ Décision: ☐ ROUTE    ☐ DELETE    ☐ SKIP
   ☐ Exécuter action
   ☐ Vérifier
   ☐ Git commit (si change)
```

```
9. owner_chat_list_screen.dart
   Chemin: lib/features/owner/screens/
   
   ☐ Lire contenu
   ☐ Décision: ☐ ROUTE    ☐ DELETE    ☐ SKIP
   ☐ Exécuter action
   ☐ Vérifier
   ☐ Git commit (si change)
```

```
10. owner_notifications_screen.dart
    Chemin: lib/features/owner/screens/
    
    ☐ Lire contenu
    ☐ Décision: ☐ ROUTE    ☐ DELETE    ☐ SKIP
    ☐ Exécuter action
    ☐ Vérifier
    ☐ Git commit (si change)
```

### Agent Screens (3 fichiers)

```
11. agent_chat_list_screen.dart
    Chemin: lib/features/agent/screens/
    
    ☐ Lire contenu
    ☐ Décision: ☐ ROUTE    ☐ DELETE    ☐ SKIP
    ☐ Exécuter action
    ☐ Vérifier
    ☐ Git commit (si change)
```

```
12. agent_notifications_screen.dart
    Chemin: lib/features/agent/screens/
    
    ☐ Lire contenu
    ☐ Décision: ☐ ROUTE    ☐ DELETE    ☐ SKIP
    ☐ Exécuter action
    ☐ Vérifier
    ☐ Git commit (si change)
```

---

## 🔵 SECTION 3: FICHIERS À DOCUMENTER

```
☐ notification_polling_service.dart
  Status: Self-referential only
  Chemin: lib/core/services/
  Action: DOCUMENT INTEGRATION
  
  ☐ Vérifier le code
  ☐ Comprendre son rôle
  ☐ Ajouter commentaire d'intégration
  ☐ Ou supprimer si inutilisé

☐ property_mapper.dart
  Status: Usage unclear
  Chemin: lib/core/utils/
  Action: CLARIFY USAGE
  
  ☐ Vérifier les usages
  ☐ Ajouter documentation
  ☐ Ou supprimer si inutilisé
```

---

## ✅ SECTION 4: VÉRIFICATIONS FINALES

### Après tous les changements:

```
☐ Exécuter: flutter pub get
☐ Exécuter: flutter analyze
☐ Résultat: 0 erreurs
☐ Exécuter: flutter test (si disponible)
☐ Tester l'app manuellement
☐ Vérifier les routes de navigation
☐ Git status: Voir tous les changements
☐ Git diff: Revue les changements
☐ Git commit: Message descriptif
☐ Git log: Vérifier les commits
```

---

## 📊 RÉSUMÉ DES ACTIONS

```
Suppression Immédiate:
- ☐ google_maps_location_picker.dart (1 fichier)

Screens à Décider:
- ☐ Admin (5 fichiers)
- ☐ Owner (5 fichiers)
- ☐ Agent (3 fichiers)

Files à Documenter:
- ☐ notification_polling_service.dart
- ☐ property_mapper.dart

TOTAL ACTIONS: 16 points de décision
```

---

## 📈 RÉSULTATS ATTENDUS

```
AVANT NETTOYAGE:
├── Total fichiers: 128
├── Fichiers inutilisés: 1
├── Écrans orphelins: 13
└── Lignes éliminables: 2,500

APRÈS NETTOYAGE (Scénario maximal):
├── Total fichiers: 114
├── Réduction: 11%
├── Lignes supprimées: 2,500
└── Code plus propre: ✅

Résultat final: flutter analyze réussit
```

---

## 🎯 DATES CIBLES

```
Jour 1 (Aujourd'hui):
  ☐ Supprimer google_maps_location_picker.dart
  ☐ flutter analyze réussit

Jour 2 (Demain):
  ☐ Décider pour 3-5 écrans
  ☐ Ajouter routes OU supprimer

Jour 3-4:
  ☐ Finir les 13 écrans
  ☐ Test complet

Semaine 2:
  ☐ Documenter les décisions
  ☐ Archiver les rapports
```

---

## 📞 CONTACT/SUPPORT

En cas de problème:
- Consulter: `UNUSED_FILES_ANALYSIS.md`
- Vérifier: `CLEANUP_ACTION_PLAN.md`
- Lire: `QUICK_START_CLEANUP.md`
- Référer: `UNUSED_FILES_DEPENDENCY_MAP.md`

---

## 🏁 SIGNATURE DE COMPLÉTION

```
Nettoyage commencé:     _______________  (Date)
Suppressions faites:    _______________  (Nombre fichiers)
Tests réussis:          _______________  (OUI/NON)
Nettoyage complété:     _______________  (Date)

Signé par: _______________
Approuvé par: _______________
```

---

*Feuille de contrôle générée le 27 janvier 2026*
*Imprimable et réutilisable*
