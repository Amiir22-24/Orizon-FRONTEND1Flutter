# TODO_BACKEND_CONFORMITY - Modifications Backend PHP pour Frontend Flutter

Status: 🔄 **EN COURS** - Plan Approuvé

## Étapes Logiques (Breakdown du Plan):

### **PHASE 1: Endpoints Agent Critiques (Priorité 1)**
- [✅ x] 1.1 Ajouter auth simple (parse token → user_id) dans server.php **✓ Complète**
- [ ] 1.2 Implémenter `/api/agent/properties` GET/POST/PUT/DELETE (CRUD paginé, photos)
- [ ] 1.3 Implémenter `/api/agent/commissions` + `/summary` (queries SUM/count)
- [ ] 1.4 Implémenter `/api/agent/territories` CRUD complet
- [ ] 1.5 Implémenter `/api/agent/performance` (stats joins)
- [ ] 1.6 Implémenter `/api/agent/owners/*` (check/register/by-matricule/for-selection, gén matricule PROP-*)
- [ ] 1.7 Tester Phase 1: curl endpoints, flutter agent properties/dashboard

### **PHASE 2: Améliorations Admin (Priorité 2)**
- [ ] 2.1 Fixer `/api/admin/dashboard/stats` (queries réelles, no mocks)
- [ ] 2.2 Implémenter `/api/admin/users|agents|owners` GET/POST (paginé, matricule AGT-*, email)
- [ ] 2.3 Ajouter validations/rejets properties/users (`/validate|/reject`)
- [ ] 2.4 Implémenter `/api/admin/withdrawals` CRUD/stats
- [ ] 2.5 Merger/fixer AdminController.php TODOs (real Transaction queries)
- [ ] 2.6 Tester Phase 2: Admin Flutter screens (create agent/owner, dashboard)

### **PHASE 3: Vérification & Final**
- [ ] 3.1 Tester intégration Flutter complète (`flutter run -d chrome`, no 404s)
- [ ] 3.2 `search_files` TODOs/404 restants → 0
- [ ] 3.3 DB verification (inserts/updates matricules/commissions)
- [ ] 3.4 ✅ **COMPLET** - Update status, attempt_completion

**Progress: Phase 1.1 OK. Prochaine: 1.2 Properties CRUD → Confirmer pour implémenter.**
