/// Constantes globales de la aplicación TEKU
class AppConstants {
  AppConstants._(); // Constructor privado

  // ==================== ROLES ====================
  static const String rolTecnico = 'technician';
  static const String rolCliente = 'client';
  static const String roleAdmin = 'admin';
  static const String roleBoth = 'both';

  // ==================== ESTADOS DE SERVICIO ====================
  static const String estadoPendiente = 'pending';
  static const String estadoAceptado = 'accepted';
  static const String estadoEnProgreso = 'in_progress';
  static const String estadoCompletado = 'completed';
  static const String estadoCancelado = 'cancelled';

  // ==================== ESTADOS DE PAGO ====================
  static const String pagoRetenido = 'retenido';
  static const String pagoLiberado = 'liberado';
  static const String pagoReembolsado = 'reembolsado';

  // ==================== DISPONIBILIDAD ====================
  static const String availabilityAvailable = 'available';
  static const String availabilityBusy = 'busy';
  static const String availabilityOffline = 'offline';

  // ==================== ESPECIALIDADES TÉCNICAS ====================
  static const List<String> especialidades = [
    'Electricista',
    'Plomería',
    'Carpintería',
    'Gasfitería',
    'Pintura',
    'Cerrajería',
    'Refrigeración',
    'Aire Acondicionado',
    'Electrónica',
    'Jardinería',
    'Albañilería',
  ];

  // ==================== VALIDACIONES ====================
  static const int dniLength = 8;
  static const int phoneLength = 9;
  static const int minPasswordLength = 6;
  static const int minNameLength = 3;
  static const int maxDescriptionLength = 500;

  // ==================== LÍMITES DE ARCHIVOS ====================
  static const int maxVideoSegundos = 15;
  static const int maxFotosPortafolio = 10;
  static const int maxImagenSizeMB = 5;
  static const int maxImageSizeBytes = 500 * 1024; // 500 KB
  static const int imageQuality = 70;
  static const int maxImageWidth = 600;
  static const int maxImageHeight = 600;

  // ==================== VALORES DE CALIFICACIÓN ====================
  static const double calificacionMinima = 1.0;
  static const double calificacionMaxima = 5.0;

  // ==================== RADIO DE BÚSQUEDA (KM) ====================
  static const double radioBusquedaDefault = 5.0;
  static const double radioBusquedaMax = 20.0;
  static const double radioBusquedaMin = 1.0;

  // ==================== PRECIOS ====================
  static const double minHourlyRate = 10.0;
  static const double maxHourlyRate = 500.0;
  static const double defaultEmergencyMultiplier = 1.5;

  // ==================== PAGINACIÓN ====================
  static const int defaultPageSize = 20;
  static const int homeRecommendedTechnicians = 10;

  // ==================== MÉTODOS DE PAGO ====================
  static const List<String> paymentMethods = [
    'yape',
    'plin',
    'efectivo',
    'transferencia',
  ];

  static const Map<String, String> paymentMethodNames = {
    'yape': 'Yape',
    'plin': 'Plin',
    'efectivo': 'Efectivo',
    'transferencia': 'Transferencia Bancaria',
  };

  // ==================== DÍAS DE LA SEMANA ====================
  static const List<String> weekDays = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  // ==================== HORARIOS ====================
  static const String defaultStartTime = '08:00';
  static const String defaultEndTime = '18:00';

  // ==================== MENSAJES DE ÉXITO ====================
  static const String msgDataSaved = '✓ Datos guardados correctamente';
  static const String msgLocationSaved = '✓ Ubicación guardada';
  static const String msgProfileImageUploaded = '✓ Foto de perfil guardada';

  // ==================== MENSAJES DE ERROR ====================
  static const String errInvalidEmail = 'Correo electrónico inválido';
  static const String errInvalidPhone = 'Número de teléfono inválido (9 dígitos)';
  static const String errInvalidDni = 'DNI inválido (8 dígitos)';
  static const String errPasswordTooShort = 'La contraseña debe tener al menos 6 caracteres';
  static const String errFieldRequired = 'Este campo es obligatorio';

  // ==================== REGEX PATTERNS ====================
  static final RegExp emailPattern = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp phonePattern = RegExp(r'^9\d{8}$');
  static final RegExp dniPattern = RegExp(r'^\d{8}$');
  static final RegExp numbersOnly = RegExp(r'^\d+$');
  static final RegExp pricePattern = RegExp(r'^\d+(\.\d{1,2})?$');
}
