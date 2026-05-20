import '../constants/app_constants.dart';

/// Utilidades de validación reutilizables
class ValidationUtils {
  ValidationUtils._(); // Constructor privado

  /// Validar email
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.errFieldRequired;
    }
    if (!AppConstants.emailPattern.hasMatch(value.trim())) {
      return AppConstants.errInvalidEmail;
    }
    return null;
  }

  /// Validar teléfono (9 dígitos, empieza con 9)
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.errFieldRequired;
    }
    if (!AppConstants.phonePattern.hasMatch(value.trim())) {
      return AppConstants.errInvalidPhone;
    }
    return null;
  }

  /// Validar DNI (8 dígitos)
  static String? validateDni(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.errFieldRequired;
    }
    if (!AppConstants.dniPattern.hasMatch(value.trim())) {
      return AppConstants.errInvalidDni;
    }
    return null;
  }

  /// Validar contraseña
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppConstants.errFieldRequired;
    }
    if (value.length < AppConstants.minPasswordLength) {
      return AppConstants.errPasswordTooShort;
    }
    return null;
  }

  /// Validar nombre completo
  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.errFieldRequired;
    }
    if (value.trim().length < AppConstants.minNameLength) {
      return 'El nombre debe tener al menos ${AppConstants.minNameLength} caracteres';
    }
    return null;
  }

  /// Validar campo obligatorio
  static String? validateRequired(String? value, {String fieldName = 'Este campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es obligatorio';
    }
    return null;
  }

  /// Validar precio
  static String? validatePrice(String? value, {double? min, double? max}) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.errFieldRequired;
    }
    
    final price = double.tryParse(value.trim());
    if (price == null) {
      return 'Ingresa un precio válido';
    }
    
    if (min != null && price < min) {
      return 'El precio mínimo es S/ ${min.toStringAsFixed(2)}';
    }
    
    if (max != null && price > max) {
      return 'El precio máximo es S/ ${max.toStringAsFixed(2)}';
    }
    
    return null;
  }

  /// Validar número entero
  static String? validateInteger(String? value, {int? min, int? max}) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.errFieldRequired;
    }
    
    final number = int.tryParse(value.trim());
    if (number == null) {
      return 'Ingresa un número válido';
    }
    
    if (min != null && number < min) {
      return 'El valor mínimo es $min';
    }
    
    if (max != null && number > max) {
      return 'El valor máximo es $max';
    }
    
    return null;
  }

  /// Validar descripción
  static String? validateDescription(String? value, {int? maxLength}) {
    if (value == null || value.trim().isEmpty) {
      return null; // Descripción es opcional
    }
    
    final limit = maxLength ?? AppConstants.maxDescriptionLength;
    if (value.trim().length > limit) {
      return 'La descripción no puede exceder $limit caracteres';
    }
    
    return null;
  }

  /// Verificar si es un email válido (bool)
  static bool isValidEmail(String email) {
    return AppConstants.emailPattern.hasMatch(email.trim());
  }

  /// Verificar si es un teléfono válido (bool)
  static bool isValidPhone(String phone) {
    return AppConstants.phonePattern.hasMatch(phone.trim());
  }

  /// Verificar si es un DNI válido (bool)
  static bool isValidDni(String dni) {
    return AppConstants.dniPattern.hasMatch(dni.trim());
  }
}
