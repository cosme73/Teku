import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Manejador centralizado de errores para toda la aplicación
class ErrorHandler {
  ErrorHandler._();

  /// Convierte excepciones de Firebase Auth a mensajes legibles
  static String getAuthErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No existe una cuenta con este correo electrónico';
        case 'wrong-password':
          return 'Contraseña incorrecta';
        case 'email-already-in-use':
          return 'Este correo ya está registrado';
        case 'invalid-email':
          return 'Correo electrónico inválido';
        case 'weak-password':
          return 'La contraseña debe tener al menos 6 caracteres';
        case 'user-disabled':
          return 'Esta cuenta ha sido deshabilitada';
        case 'too-many-requests':
          return 'Demasiados intentos. Intenta más tarde';
        case 'network-request-failed':
          return 'Sin conexión a internet';
        default:
          return 'Error de autenticación: ${error.message}';
      }
    }
    return 'Error inesperado: ${error.toString()}';
  }

  /// Convierte excepciones de Firestore a mensajes legibles
  static String getFirestoreErrorMessage(dynamic error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'No tienes permiso para realizar esta acción';
        case 'not-found':
          return 'Documento no encontrado';
        case 'already-exists':
          return 'El documento ya existe';
        case 'cancelled':
          return 'Operación cancelada';
        case 'unavailable':
          return 'Servicio temporalmente no disponible';
        case 'deadline-exceeded':
          return 'La operación tardó demasiado';
        case 'network-request-failed':
          return 'Sin conexión a internet';
        default:
          return 'Error de base de datos: ${error.message}';
      }
    }
    return 'Error inesperado: ${error.toString()}';
  }

  /// Convierte excepciones de Appwrite a mensajes legibles
  static String getAppwriteErrorMessage(dynamic error) {
    final errorString = error.toString();
    
    if (errorString.contains('network')) {
      return 'Sin conexión a internet';
    }
    if (errorString.contains('unauthorized') || errorString.contains('401')) {
      return 'No autorizado. Verifica tu sesión';
    }
    if (errorString.contains('not found') || errorString.contains('404')) {
      return 'Archivo no encontrado';
    }
    if (errorString.contains('file too large')) {
      return 'El archivo es demasiado grande';
    }
    if (errorString.contains('invalid file type')) {
      return 'Tipo de archivo no permitido';
    }
    
    return 'Error al subir archivo: ${error.toString()}';
  }

  /// Maneja errores generales y retorna mensaje apropiado
  static String handleError(dynamic error, {String? context}) {
    if (error is FirebaseAuthException) {
      return getAuthErrorMessage(error);
    }
    if (error is FirebaseException) {
      return getFirestoreErrorMessage(error);
    }
    
    final errorString = error.toString();
    if (errorString.contains('Appwrite')) {
      return getAppwriteErrorMessage(error);
    }
    
    final prefix = context != null ? '$context: ' : '';
    return '${prefix}Error inesperado: ${error.toString()}';
  }

  /// Muestra un SnackBar con el mensaje de error
  static void showErrorSnackBar(BuildContext context, dynamic error, {String? customMessage}) {
    final message = customMessage ?? handleError(error);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  /// Muestra un SnackBar de éxito
  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green[700],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Muestra un SnackBar de información
  static void showInfoSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.blue[700],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Muestra un diálogo de error
  static Future<void> showErrorDialog(
    BuildContext context,
    dynamic error, {
    String title = 'Error',
    String? customMessage,
  }) async {
    final message = customMessage ?? handleError(error);
    
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red[700]),
            const SizedBox(width: 12),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Log de errores (para debugging)
  static void logError(dynamic error, {String? context, StackTrace? stackTrace}) {
    final contextStr = context != null ? '[$context] ' : '';
    print('❌ ${contextStr}${error.toString()}');
    if (stackTrace != null) {
      print('Stack trace:\n$stackTrace');
    }
  }

  /// Validación de conexión a internet
  static String getNetworkErrorMessage() {
    return 'Sin conexión a internet. Verifica tu conexión y vuelve a intentar.';
  }

  /// Mensaje de timeout
  static String getTimeoutErrorMessage() {
    return 'La operación tardó demasiado. Verifica tu conexión.';
  }

  /// Mensaje de error genérico
  static String getGenericErrorMessage() {
    return 'Ocurrió un error inesperado. Por favor, intenta nuevamente.';
  }
}
