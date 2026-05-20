import 'package:flutter/foundation.dart';

/// Niveles de logging
enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

/// Servicio centralizado de logging para debugging y producción
class LoggingService {
  LoggingService._();

  static final LoggingService _instance = LoggingService._();
  static LoggingService get instance => _instance;

  /// Flag para habilitar/deshabilitar logs
  bool _enabled = kDebugMode; // Solo en debug por defecto

  /// Nivel mínimo de log a mostrar
  LogLevel _minLevel = LogLevel.debug;

  /// Habilitar logging
  void enable() => _enabled = true;

  /// Deshabilitar logging
  void disable() => _enabled = false;

  /// Establecer nivel mínimo
  void setMinLevel(LogLevel level) => _minLevel = level;

  /// Log debug (para desarrollo)
  static void debug(String message, {String? tag, dynamic data}) {
    _instance._log(LogLevel.debug, message, tag: tag, data: data);
  }

  /// Log info (información general)
  static void info(String message, {String? tag, dynamic data}) {
    _instance._log(LogLevel.info, message, tag: tag, data: data);
  }

  /// Log warning (advertencias)
  static void warning(String message, {String? tag, dynamic data}) {
    _instance._log(LogLevel.warning, message, tag: tag, data: data);
  }

  /// Log error (errores recuperables)
  static void error(String message, {String? tag, dynamic error, StackTrace? stackTrace}) {
    _instance._log(
      LogLevel.error,
      message,
      tag: tag,
      data: error,
      stackTrace: stackTrace,
    );
  }

  /// Log critical (errores críticos)
  static void critical(String message, {String? tag, dynamic error, StackTrace? stackTrace}) {
    _instance._log(
      LogLevel.critical,
      message,
      tag: tag,
      data: error,
      stackTrace: stackTrace,
    );
  }

  /// Método interno de logging
  void _log(
    LogLevel level,
    String message, {
    String? tag,
    dynamic data,
    StackTrace? stackTrace,
  }) {
    if (!_enabled || level.index < _minLevel.index) return;

    final emoji = _getEmoji(level);
    final levelStr = _getLevelString(level);
    final tagStr = tag != null ? '[$tag] ' : '';
    final timestamp = DateTime.now().toIso8601String();

    // Log principal
    print('$emoji [$timestamp] $levelStr $tagStr$message');

    // Data adicional
    if (data != null) {
      print('   └─ Data: $data');
    }

    // Stack trace para errores
    if (stackTrace != null) {
      print('   └─ Stack trace:');
      final lines = stackTrace.toString().split('\n').take(5);
      for (final line in lines) {
        print('      $line');
      }
    }
  }

  /// Obtener emoji según nivel
  String _getEmoji(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return '🐛';
      case LogLevel.info:
        return 'ℹ️';
      case LogLevel.warning:
        return '⚠️';
      case LogLevel.error:
        return '❌';
      case LogLevel.critical:
        return '🔥';
    }
  }

  /// Obtener string de nivel
  String _getLevelString(LogLevel level) {
    return level.name.toUpperCase().padRight(8);
  }

  /// Medir tiempo de ejecución
  static Future<T> measureTime<T>(
    String operationName,
    Future<T> Function() operation, {
    String? tag,
  }) async {
    final stopwatch = Stopwatch()..start();
    try {
      final result = await operation();
      stopwatch.stop();
      debug(
        '$operationName completado en ${stopwatch.elapsedMilliseconds}ms',
        tag: tag ?? 'Performance',
      );
      return result;
    } catch (e, stackTrace) {
      stopwatch.stop();
      error(
        '$operationName falló después de ${stopwatch.elapsedMilliseconds}ms',
        tag: tag ?? 'Performance',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Log de autenticación
  static void logAuth(String action, {String? userId, dynamic data}) {
    info(
      action,
      tag: 'Auth',
      data: {
        'userId': userId,
        if (data != null) 'data': data,
      },
    );
  }

  /// Log de Firestore
  static void logFirestore(String operation, String collection, {String? docId, dynamic data}) {
    debug(
      '$operation en $collection${docId != null ? '/$docId' : ''}',
      tag: 'Firestore',
      data: data,
    );
  }

  /// Log de navegación
  static void logNavigation(String route, {dynamic arguments}) {
    debug(
      'Navegando a: $route',
      tag: 'Navigation',
      data: arguments,
    );
  }

  /// Log de API calls
  static void logApiCall(String endpoint, {String method = 'GET', dynamic payload}) {
    debug(
      '$method $endpoint',
      tag: 'API',
      data: payload,
    );
  }

  /// Log de eventos de usuario
  static void logUserEvent(String event, {Map<String, dynamic>? properties}) {
    info(
      event,
      tag: 'UserEvent',
      data: properties,
    );
  }

  /// Log de onboarding
  static void logOnboarding(String step, {String? userType, dynamic data}) {
    info(
      'Onboarding: $step',
      tag: userType ?? 'Onboarding',
      data: data,
    );
  }

  /// Log de upload/download
  static void logFileOperation(String operation, String filename, {int? sizeBytes}) {
    debug(
      '$operation: $filename${sizeBytes != null ? ' (${_formatBytes(sizeBytes)})' : ''}',
      tag: 'File',
    );
  }

  /// Formatear bytes
  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Extension para facilitar logging en widgets
extension LoggingExtension on Object {
  void logDebug(String message, {dynamic data}) {
    LoggingService.debug(message, tag: runtimeType.toString(), data: data);
  }

  void logInfo(String message, {dynamic data}) {
    LoggingService.info(message, tag: runtimeType.toString(), data: data);
  }

  void logWarning(String message, {dynamic data}) {
    LoggingService.warning(message, tag: runtimeType.toString(), data: data);
  }

  void logError(String message, {dynamic error, StackTrace? stackTrace}) {
    LoggingService.error(
      message,
      tag: runtimeType.toString(),
      error: error,
      stackTrace: stackTrace,
    );
  }
}
