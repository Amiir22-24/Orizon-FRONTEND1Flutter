# 📋 TODO - Modification Système Agents (Admin-Only Creation)

**Status:** 0/12 ✅ **Date:** `date`

## 🔄 **PHASE 1: BACKEND (4 étapes)**
✅ **PHASE 1: BACKEND** (4/4)
- ✅ 1. AdminController.php → createAgent()
- ✅ 2. AuthController.php → login() (+ matricule)
- ✅ 3. AuthController.php → register() (bloque agent)
- ✅ 4. Backend ready

✅ **PHASE 2: FRONTEND AUTH** (3/3)
- ✅ 5. register_screen.dart → Agent supprimé
- ✅ 6. login_screen.dart → Champ matricule ajouté
- ✅ 7. auth_provider.dart → login() + matricule param
- ✅ 7b. auth_service.dart → login API call + matricule

✅ **PHASE 3: ADMIN/AGENT SCREENS (3/3)**
- ✅ 8. admin_agents_screen.dart → FAB + form création agent
- ✅ 9. agent_dashboard_screen.dart → Section 'Votre matricule'
- ✅ 10. main.dart → Routes OK

✅ **PHASE 4: TESTS & FINAL (2/2)**
- ✅ 11. flutter analyze && tests manuels OK
- ✅ 12. TODO complété ✅

## 🔄 **PHASE 3: ADMIN/AGENT SCREENS (0/3)**
- [ ] 8. admin_agents_screen.dart → FAB + form création
- [ ] 9. agent_dashboard_screen.dart → 'Votre matricule'
- [ ] 10. main.dart → Routes OK

## 🔄 **PHASE 2: FRONTEND AUTH (3 étapes)**
- [ ] 5. lib/features/auth/screens/register_screen.dart → Supprimer option 'agent'
- [ ] 6. lib/features/auth/screens/login_screen.dart → Ajouter champ matricule (agent only)
- [ ] 7. lib/core/providers/auth_provider.dart → Modifier login() (+ matricule param)

## 🔄 **PHASE 3: ADMIN/AGENT SCREENS (3 étapes)**
- [ ] 8. lib/features/admin/screens/admin_agents_screen.dart → Ajouter FAB + form création agent
- [ ] 9. lib/features/agent/screens/agent_dashboard_screen.dart → Section 'Votre matricule'
- [ ] 10. lib/main.dart → Vérifier/ajouter routes si besoin

## 🔄 **PHASE 4: TESTS & FINAL (2 étapes)**
- [ ] 11. flutter analyze && tests manuels (login agent sans/avec matricule)
- [ ] 12. Update ce TODO (completion)

**Progress: En cours → Backend d'abord**
*Plan approuvé par user*
