// lib/core/utils/error_types.dart

/// Types d'erreurs centralisés pour toute l'application
/// Correspond aux error_type retournés par le backend Laravel

class AuthErrorTypes {
  // Erreurs d'authentification
  static const String emailNotFound = 'email_not_found';
  static const String invalidPassword = 'invalid_password';
  static const String validationPending = 'validation_pending';
  static const String validationRejected = 'validation_rejected';
  static const String accountInactive = 'account_inactive';
  static const String accountBanned = 'account_banned';
  static const String emailExists = 'email_exists';
  static const String phoneExists = 'phone_exists';
  static const String invalidEmail = 'invalid_email';
  static const String passwordMismatch = 'password_mismatch';
  static const String passwordTooShort = 'password_too_short';
  static const String invalidUserType = 'invalid_user_type';
  static const String ownerDetailsRequired = 'owner_details_required';
  static const String invalidToken = 'invalid_token';
  static const String tokenExpired = 'token_expired';
  static const String refreshTokenFailed = 'refresh_token_failed';

  /// Retourne le message d'erreur pour un type d'erreur d'authentification
  static String? getMessage(String errorType, {String? defaultMessage}) {
    final messages = {
      emailNotFound: 'Email non trouvé dans notre système',
      invalidPassword: 'Mot de passe incorrect',
      validationPending: 'Votre compte est en attente de validation par l\'administrateur.',
      validationRejected: 'Votre demande de validation a été rejetée. Veuillez contacter l\'administrateur.',
      accountInactive: 'Votre compte est inactif. Veuillez contacter l\'administrateur.',
      accountBanned: 'Votre compte a été suspendu. Veuillez contacter l\'administrateur.',
      emailExists: 'Cet email est déjà utilisé par un autre compte.',
      phoneExists: 'Ce numéro de téléphone est déjà utilisé.',
      invalidEmail: 'Le format de l\'email est invalide.',
      passwordMismatch: 'Les mots de passe ne correspondent pas.',
      passwordTooShort: 'Le mot de passe doit contenir au moins 8 caractères.',
      invalidUserType: 'Type d\'utilisateur invalide pour cette opération.',
      ownerDetailsRequired: 'Les détails du propriétaire sont requis pour cette opération.',
      invalidToken: 'Le lien de réinitialisation est invalide ou a expiré.',
      tokenExpired: 'Le lien de réinitialisation a expiré. Veuillez en demander un nouveau.',
      refreshTokenFailed: 'Impossible de rafraîchir la session. Veuillez vous reconnecter.',
    };
    return messages[errorType] ?? defaultMessage;
  }

  /// Vérifie si l'erreur empêche la connexion
  static bool blocksLogin(String errorType) {
    return [
      validationPending,
      validationRejected,
      accountInactive,
      accountBanned,
    ].contains(errorType);
  }
}

class PropertyErrorTypes {
  // Erreurs de propriété
  static const String titleRequired = 'title_required';
  static const String priceRequired = 'price_required';
  static const String addressRequired = 'address_required';
  static const String cityRequired = 'city_required';
  static const String invalidPrice = 'invalid_price';
  static const String tooManyPhotos = 'too_many_photos';
  static const String photoTooLarge = 'photo_too_large';
  static const String invalidPhotoFormat = 'invalid_photo_format';
  static const String propertyNotFound = 'property_not_found';
  static const String propertyNotOwned = 'property_not_owned';
  static const String propertyValidationPending = 'property_validation_pending';
  static const String invalidOperationType = 'invalid_operation_type';
  static const String invalidPropertyType = 'invalid_property_type';
  static const String unauthorizedAccess = 'unauthorized_access';

  /// Retourne le message d'erreur pour un type d'erreur de propriété
  static String? getMessage(String errorType, {String? defaultMessage}) {
    final messages = {
      titleRequired: 'Le titre de la propriété est requis.',
      priceRequired: 'Le prix est requis.',
      addressRequired: 'L\'adresse est requise.',
      cityRequired: 'La ville est requise.',
      invalidPrice: 'Le prix doit être un nombre valide.',
      tooManyPhotos: 'Vous ne pouvez pas joindre plus de 20 photos.',
      photoTooLarge: 'Chaque photo ne doit pas dépasser 5MB.',
      invalidPhotoFormat: 'Format de photo non supporté. Utilisez jpg, png ou gif.',
      propertyNotFound: 'La propriété n\'a pas été trouvée.',
      propertyNotOwned: 'Vous n\'êtes pas propriétaire de cette propriété.',
      propertyValidationPending: 'Cette propriété est en attente de validation.',
      invalidOperationType: 'Type d\'opération invalide.',
      invalidPropertyType: 'Type de propriété invalide.',
      unauthorizedAccess: 'Vous n\'avez pas l\'autorisation d\'accéder à cette propriété.',
    };
    return messages[errorType] ?? defaultMessage;
  }
}

class PaymentErrorTypes {
  // Erreurs de paiement
  static const String paymentFailed = 'payment_failed';
  static const String paymentNotFound = 'payment_not_found';
  static const String invalidAmount = 'invalid_amount';
  static const String invalidPhoneNumber = 'invalid_phone_number';
  static const String invalidOperator = 'invalid_operator';
  static const String transactionTimeout = 'transaction_timeout';
  static const String insufficientFunds = 'insufficient_funds';
  static const String operatorUnavailable = 'operator_unavailable';
  static const String subscriptionRequired = 'subscription_required';
  static const String subscriptionExpired = 'subscription_expired';
  static const String withdrawalFailed = 'withdrawal_failed';
  static const String withdrawalPending = 'withdrawal_pending';
  static const String withdrawalLimitExceeded = 'withdrawal_limit_exceeded';

  /// Retourne le message d'erreur pour un type d'erreur de paiement
  static String? getMessage(String errorType, {String? defaultMessage}) {
    final messages = {
      paymentFailed: 'Le paiement a échoué. Veuillez réessayer.',
      paymentNotFound: 'Paiement non trouvé.',
      invalidAmount: 'Le montant doit être supérieur à 0.',
      invalidPhoneNumber: 'Le numéro de téléphone est invalide.',
      invalidOperator: 'Opérateur non supporté. Utilisez toogocel ou moov.',
      transactionTimeout: 'La transaction a expiré. Veuillez réessayer.',
      insufficientFunds: 'Solde insuffisant.',
      operatorUnavailable: 'Le service de paiement est temporairement indisponible.',
      subscriptionRequired: 'Un abonnement actif est requis pour cette opération.',
      subscriptionExpired: 'Votre abonnement a expiré. Veuillez le renouveler.',
      withdrawalFailed: 'Le retrait a échoué. Veuillez réessayer.',
      withdrawalPending: 'Votre retrait est en cours de traitement.',
      withdrawalLimitExceeded: 'Vous avez atteint la limite de retrait.',
    };
    return messages[errorType] ?? defaultMessage;
  }
}

class ValidationErrorTypes {
  // Erreurs de validation
  static const String documentRequired = 'document_required';
  static const String documentInvalid = 'document_invalid';
  static const String documentExpired = 'document_expired';
  static const String selfieRequired = 'selfie_required';
  static const String missingInformation = 'missing_information';
  static const String invalidFormat = 'invalid_format';
  static const String duplicateEntry = 'duplicate_entry';

  /// Retourne le message d'erreur pour un type d'erreur de validation
  static String? getMessage(String errorType, {String? defaultMessage}) {
    final messages = {
      documentRequired: 'Un document d\'identification est requis.',
      documentInvalid: 'Le document d\'identification est invalide.',
      documentExpired: 'Le document d\'identification a expiré.',
      selfieRequired: 'Une photo selfie est requise pour vérification.',
      missingInformation: 'Des informations sont manquantes.',
      invalidFormat: 'Le format est invalide.',
      duplicateEntry: 'Cette entrée existe déjà.',
    };
    return messages[errorType] ?? defaultMessage;
  }
}

class CommonErrorTypes {
  // Erreurs communes
  static const String serverError = 'server_error';
  static const String networkError = 'network_error';
  static const String unknownError = 'unknown_error';
  static const String unauthorized = 'unauthorized';
  static const String forbidden = 'forbidden';
  static const String notFound = 'not_found';
  static const String rateLimited = 'rate_limited';
  static const String maintenance = 'maintenance';

  /// Retourne le message d'erreur pour un type d'erreur commun
  static String? getMessage(String errorType, {String? defaultMessage}) {
    final messages = {
      serverError: 'Erreur serveur. Veuillez réessayer plus tard.',
      networkError: 'Erreur de connexion. Vérifiez votre connexion internet.',
      unknownError: 'Une erreur inattendue s\'est produite.',
      unauthorized: 'Vous n\'êtes pas autorisé à effectuer cette opération.',
      forbidden: 'Accès interdit.',
      notFound: 'Ressource non trouvée.',
      rateLimited: 'Trop de requêtes. Veuillez patienter.',
      maintenance: 'L\'application est en maintenance.',
    };
    return messages[errorType] ?? defaultMessage;
  }
}

/// Classe utilitaire pour gérer les erreurs
class ErrorHandler {
  /// Extrait le type d'erreur d'une réponse API
  static String? extractErrorType(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response['error_type'] as String?;
    }
    return null;
  }

  /// Extrait le message d'erreur d'une réponse API
  static String? extractErrorMessage(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response['message'] as String?;
    }
    return null;
  }

  /// Extrait le hint d'une réponse API
  static String? extractHint(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response['hint'] as String? ?? response['help'] as String?;
    }
    return null;
  }

  /// Extrait la suggestion d'une réponse API
  static String? extractSuggestion(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response['suggestion'] as String?;
    }
    return null;
  }

  /// Formate un message d'erreur complet avec hint et suggestion
  static String formatErrorMessage({
    required String message,
    String? hint,
    String? suggestion,
  }) {
    final parts = <String>[message];
    if (hint != null && hint.isNotEmpty) {
      parts.add('Indice: $hint');
    }
    if (suggestion != null && suggestion.isNotEmpty) {
      parts.add('Suggestion: $suggestion');
    }
    return parts.join('\n');
  }

  /// Retourne le message approprié selon le type d'erreur
  static String getErrorMessage(String errorType, {String? defaultMessage}) {
    // Essayer chaque catégorie d'erreurs
    return AuthErrorTypes.getMessage(errorType) ??
           PropertyErrorTypes.getMessage(errorType) ??
           PaymentErrorTypes.getMessage(errorType) ??
           ValidationErrorTypes.getMessage(errorType) ??
           CommonErrorTypes.getMessage(errorType) ??
           defaultMessage ?? 'Une erreur est survenue.';
  }
}

