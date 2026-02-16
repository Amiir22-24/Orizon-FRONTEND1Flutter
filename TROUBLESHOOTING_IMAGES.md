# Dépannage - Les images ne s'affichent pas

## 🔍 Diagnostic du Problème

Si les images ne s'affichent pas dans l'application Orizon, voici les causes possibles et leurs solutions:

---

## Causes Courantes

### 1. URL de l'image vide ou incorrecte

**Symptôme**: Les propriétés s'affichent mais avec une icône d'image par défaut (pas de photo)

**Cause**: Le champ `main_photo_url` est vide ou mal formaté dans la réponse API

**Solution**:
```dart
// Vérifier la structure de la réponse API
// Le backend doit retourner:
{
  "id": 1,
  "title": "Appartement T3 Lomé",
  "main_photo_url": "https://api.orizon.com/uploads/properties/123/photo1.jpg",
  // ou
  "photos": [
    {"photo_url": "https://...", "is_main": true},
    {"photo_url": "https://...", "is_main": false}
  ]
}
```

---

### 2. URL relative au lieu d'URL absolue

**Symptôme**: L'image ne charge pas, erreur dans la console

**Cause**: Le backend retourne une URL relative comme `/uploads/properties/1.jpg` au lieu de `https://api.orizon.com/uploads/properties/1.jpg`

**Solution** - Modifier le modèle Property pour ajouter l'URL de base:

```dart
// lib/core/models/property.dart

class Property {
  // ... autres champs
  
  // Ajouter une constante pour l'URL de base
  static const String _baseUrl = 'https://api.orizon.com'; // À remplacer par votre URL
  
  // Modifier la méthode de parsing
  String _parseMainPhotoUrl(Map<String, dynamic> json) {
    // Essayer le champ direct avec URL complète
    if (json['main_photo_url'] != null && json['main_photo_url'] is String) {
      String url = json['main_photo_url'] as String;
      // Si URL relative, ajouter l'URL de base
      if (!url.startsWith('http')) {
        url = '$_baseUrl$url';
      }
      return url;
    }
    
    // Parser depuis la liste des photos
    try {
      final photosList = json['photos'] as List?;
      if (photosList != null && photosList.isNotEmpty) {
        final mainPhoto = photosList.firstWhere(
          (p) => p != null && p is Map<String, dynamic> && p['is_main'] == true,
          orElse: () => photosList[0],
        );
        if (mainPhoto != null && mainPhoto is Map<String, dynamic>) {
          String url = mainPhoto['photo_url'] as String? ?? '';
          if (url.isNotEmpty && !url.startsWith('http')) {
            url = '$_baseUrl$url';
          }
          return url;
        }
      }
    } catch (e) {
      // Ignorer les erreurs de parsing
    }
    
    return '';
  }
}
```

---

### 3. Problème de CORS (Cross-Origin Resource Sharing)

**Symptôme**: L'erreur "Network image" dans la console Flutter

**Cause**: Le serveur backend n'autorise pas les requêtes depuis l'application mobile

**Solution** - Configurer CORS sur le backend (PHP):

```php
// Dans votre fichier index.php ou .htaccess
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
```

---

### 4. Permissions Android manquantes

**Symptôme**: Les images ne chargent pas sur Android,尤其是在使用移动数据时

**Cause**: Permission INTERNET manquante ou incorrecte

**Solution** - Vérifier `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- ✅ Ces permissions sont présentes -->
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
    
    <application
        android:usesCleartextTraffic="true"  <!-- ✅ Ajouter pour HTTP (non HTTPS) -->
        ...>
```

> **Note**: Si les images utilisent HTTP au lieu de HTTPS, ajouter `android:usesCleartextTraffic="true"`

---

### 5. Image trop volumineuse

**Symptôme**: L'image montre un placeholder mais ne charge jamais

**Cause**: L'image est trop grande (> 2MB) ou la résolution est trop élevée

**Solution** - Backend: Redimensionner les images à l'upload

```php
// Exemple PHP - Réduire la taille de l'image
function resizeImage($sourcePath, $maxWidth, $maxHeight) {
    $info = getimagesize($sourcePath);
    $width = $info[0];
    $height = $info[1];
    
    // Calculer les nouvelles dimensions
    $ratio = min($maxWidth / $width, $maxHeight / $height);
    $newWidth = (int)($width * $ratio);
    $newHeight = (int)($height * $ratio);
    
    // Créer la nouvelle image
    $newImage = imagecreatetruecolor($newWidth, $newHeight);
    $source = imagecreatefromjpeg($sourcePath); // ou imagecreatefrompng
    
    imagecopyresampled($newImage, $source, 0, 0, 0, 0, $newWidth, $newHeight, $width, $height);
    
    // Sauvegarder avec compression
    imagejpeg($newImage, $sourcePath, 80); // 80% qualité
}
```

---

## 🧪 Tests de Diagnostic

### Test 1: Vérifier l'URL de l'image

```dart
// Ajouter ce code dans PropertyCard pour le debug
Text(
  property.mainPhotoUrl.isEmpty 
    ? 'URL VIDE' 
    : 'URL: ${property.mainPhotoUrl}',
  style: TextStyle(fontSize: 10, color: Colors.red),
),
```

### Test 2: Ouvrir l'URL directement

Copier l'URL de l'image et l'ouvrir dans un navigateur pour vérifier:
- Si l'image charge → Problème frontend
- Si l'image ne charge pas → Problème backend

### Test 3: Vérifier la réponse API

```bash
# curl pour tester l'API
curl https://api.orizon.com/api/properties
```

---

## 📋 Checklist de Vérification

| Vérification | Statut |
|-------------|--------|
| L'URL de l'image commence par `http://` ou `https://` | ⬜ |
| Le serveur backend répond correctement | ⬜ |
| Les permissions Android sont configurées | ⬜ |
| CORS est configuré sur le backend | ⬜ |
| L'image n'est pas trop volumineuse | ⬜ |
| L'image existe sur le serveur | ⬜ |

---

## 🔧 Solutions Rapides

### Solution 1: Image par défaut

Si l'API ne retourne pas d'URL, afficher une image par défaut:

```dart
// Dans PropertyCard
child: property.mainPhotoUrl.isNotEmpty
    ? CachedNetworkImage(
        imageUrl: property.mainPhotoUrl,
        // ...
      )
    : Image.asset(
        'assets/images/default_property.png',  // ✅ Image par défaut
        fit: BoxFit.cover,
      ),
```

### Solution 2: Ajouter un placeholder personnalisé

```dart
CachedNetworkImage(
  imageUrl: property.mainPhotoUrl,
  placeholder: (context, url) => Shimmer.fromColors(
    baseColor: Colors.grey[300]!,
    highlightColor: Colors.grey[100]!,
    child: Container(
      color: Colors.white,
      height: 200,
    ),
  ),
  errorWidget: (context, url, error) => Icon(Icons.broken_image),
),
```

### Solution 3: Vérifier la configuration network

```dart
// Dans main.dart ou le provider
final Dio dio = Dio();
dio.options.connectTimeout = 5000; // 5 secondes
dio.options.receiveTimeout = 5000;
```

---

## 📞 Si le problème persiste

1. **Vérifier les logs** de la console Flutter pour les erreurs
2. **Tester avec curl** l'URL de l'image directement
3. **Vérifier le backend** - l'image existe-t-elle sur le serveur?
4. **Contacter le support** avec:
   - Capture d'écran du problème
   - URL de l'image qui ne charge pas
   - Logs de la console Flutter

---

*Document de dépannage - Janvier 2025*
*Application: Orizon Mobile*

