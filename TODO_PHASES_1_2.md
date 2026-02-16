# 📋 TODO - Phases 1 & 2: Upload Photo & Update Property

## 🎯 Objectif
Compléter les tâches prioritaires:
1. **uploadPhoto** dans AuthService
2. **updateProperty** dans PropertyService

---

## 📝 TÂCHES

### ✅ TÂCHE 0: Préparation
- [x] Analyser auth_service.dart existant
- [x] Analyser property_service.dart existant
- [x] Analyser api_service.dart pour upload multipart

### ✅ TÂCHE 1: uploadPhoto dans AuthService
- [x] 1.1 Ajouter méthode uploadProfilePhoto() avec multipart/form-data
- [x] 1.2 Endpoint: POST /auth/upload-photo
- [x] 1.3 Retourner URL de la photo uploadée
- [x] 1.4 Gérer les erreurs (fichier trop grand, format invalide)

### ✅ TÂCHE 2: updateProperty dans PropertyService
- [x] 2.1 Ajouter méthode updateProperty(int id, Map<String, dynamic> data)
- [x] 2.2 Endpoint: PUT /properties/{id}
- [x] 2.3 Retourner Property mise à jour
- [x] 2.4 Gérer les erreurs (propriété non trouvée, permission refusée)

---

## 📁 Fichiers à modifier

### Fichier 1: lib/core/services/auth_service.dart
```dart
// AJOUTER après changePassword():
Future<Map<String, dynamic>> uploadPhoto(File imageFile) async {
  try {
    final response = await ApiService.upload(
      '/auth/upload-photo',
      file: imageFile,
    );
    
    if (response.statusCode == 200) {
      final data = response.data;
      return {
        'success': data['success'] ?? false,
        'photoUrl': data['data']['photo_url'] ?? '',
      };
    }
    
    return {'success': false, 'message': 'Erreur upload'};
  } catch (e) {
    return {'success': false, 'message': e.toString()};
  }
}
```

### Fichier 2: lib/core/services/property_service.dart
```dart
// AJOUTER après createProperty():
Future<Property> updateProperty(int id, Map<String, dynamic> data) async {
  try {
    final response = await ApiService.put('/properties/$id', data: data);
    
    if (response.statusCode == 200) {
      final responseData = response.data;
      if (responseData['success']) {
        return Property.fromJson(responseData['data']);
      }
    }
    
    throw Exception('Erreur de mise à jour');
  } catch (e) {
    throw Exception(e.toString());
  }
}
```

---

## 🔧 Vérifications Post-Implémentation

- [ ] Compiler le projet: `flutter pub get && flutter analyze`
- [ ] Vérifier que les imports sont corrects
- [ ] Tester la cohérence avec les autres fichiers

---

## 📊 Progression

```
TÂCHE 1: uploadPhoto     [00/04]
TÂCHE 2: updateProperty  [00/04]

Total: 2 tâches, 8 sous-tâches
```

---

*Créé le: $(date)*
*Statut: EN COURS*

