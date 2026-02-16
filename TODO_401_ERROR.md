# TODO - Correction erreur 401 lors de la création d'une propriété

## Problème identifié
Le token JWT n'est pas sauvegardé après la connexion/inscription, ce qui cause l'erreur 401 (Unauthorized) lors des requêtes authentifiées.

## Causes racines
1. `AuthService.login()` - Ne sauvegarde pas le token après réception
2. `AuthService.register()` - Ne sauvegarde pas le token après réception
3. `StorageService.getUser()` - Parsing manuel incorrect qui échoue

## Étapes de correction

### Étape 1: Corriger AuthService.login()
- Ajouter la sauvegarde du token via StorageService
- Retourner le token dans la réponse

### Étape 2: Corriger AuthService.register()
- Ajouter la sauvegarde du token via StorageService
- Retourner le token dans la réponse

### Étape 3: Corriger StorageService
- Utiliser jsonDecode pour parser le JSON correctement
- Améliorer la méthode saveUser et getUser

## Fichiers à modifier
- lib/core/services/auth_service.dart
- lib/core/services/storage_service.dart

