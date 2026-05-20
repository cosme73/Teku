import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de Solicitud de Servicio (colección service_requests/)
class ServiceRequestModel {
  final String id;
  final String clientId;
  final String technicianId;
  final String subject; // ⭐ Título/asunto del problema
  final String status;
  final String serviceType; // 'emergency' | 'scheduled'
  final String problemDescription;
  final List<String> photos; // URLs de fotos de evidencia
  final AddressSnapshot addressSnapshot;
  final String? scheduledDate; // Formato: "2026-02-10"
  final String? scheduledTime; // Formato: "10:00"
  final PricingInfo pricing;
  final List<QuoteHistoryItem> quoteHistory;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final CancellationInfo? cancellation;
  final DateTime createdAt;
  final DateTime updatedAt;

  ServiceRequestModel({
    required this.id,
    required this.clientId,
    required this.technicianId,
    required this.subject,
    required this.status,
    required this.serviceType,
    required this.problemDescription,
    this.photos = const [],
    required this.addressSnapshot,
    this.scheduledDate,
    this.scheduledTime,
    required this.pricing,
    this.quoteHistory = const [],
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
    this.cancellation,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Crear desde Firestore
  factory ServiceRequestModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ServiceRequestModel(
      id: doc.id,
      clientId: data['clientId'] ?? '',
      technicianId: data['technicianId'] ?? '',
      subject: data['subject'] ?? '',
      status: data['status'] ?? 'pending',
      serviceType: data['serviceType'] ?? 'scheduled',
      problemDescription: data['problemDescription'] ?? '',
      photos: List<String>.from(data['photos'] ?? []),
      addressSnapshot: AddressSnapshot.fromMap(data['addressSnapshot'] ?? {}),
      scheduledDate: data['scheduledDate'],
      scheduledTime: data['scheduledTime'],
      pricing: PricingInfo.fromMap(data['pricing'] ?? {}),
      quoteHistory: (data['quoteHistory'] as List<dynamic>?)
              ?.map((item) => QuoteHistoryItem.fromMap(item))
              .toList() ??
          [],
      acceptedAt: (data['acceptedAt'] as Timestamp?)?.toDate(),
      startedAt: (data['startedAt'] as Timestamp?)?.toDate(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      cancellation: data['cancellation'] != null
          ? CancellationInfo.fromMap(data['cancellation'])
          : null,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convertir a Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'clientId': clientId,
      'technicianId': technicianId,
      'subject': subject,
      'status': status,
      'serviceType': serviceType,
      'problemDescription': problemDescription,
      'photos': photos,
      'addressSnapshot': addressSnapshot.toMap(),
      'scheduledDate': scheduledDate,
      'scheduledTime': scheduledTime,
      'pricing': pricing.toMap(),
      'quoteHistory': quoteHistory.map((q) => q.toMap()).toList(),
      'acceptedAt': acceptedAt != null ? Timestamp.fromDate(acceptedAt!) : null,
      'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'cancellation': cancellation?.toMap(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // ==========================================
  // 🔹 ESTADOS TEKU (13 estados oficiales)
  // ==========================================
  
  /// FASE 1 - INTENCIÓN
  bool get isRequestSent => status == 'request_sent' || status == 'pending'; // pending es alias
  bool get isRejectedByTechnician => status == 'rejected_by_technician';
  bool get isExpired => status == 'expired';
  
  /// FASE 2 - PROPUESTA
  bool get isQuoted => status == 'quoted';
  bool get isRejectedByClient => status == 'rejected_by_client';
  
  /// FASE 3 - ACEPTACIÓN
  bool get isAccepted => status == 'accepted';
  
  /// FASE 4 - DIAGNÓSTICO
  bool get isDiagnosing => status == 'diagnosing';
  
  /// FASE 5 - AJUSTE Y EJECUCIÓN
  bool get isPriceAdjustmentRequired => status == 'price_adjustment_required';
  bool get isExecutionConfirmed => status == 'execution_confirmed';
  
  /// FASE 6 - FINALIZACIÓN
  bool get isCompleted => status == 'completed';
  
  /// FASE 7 - CANCELACIONES
  bool get isCancelledBeforeAcceptance => status == 'cancelled_before_acceptance';
  bool get isCancelledAfterAcceptance => status == 'cancelled_after_acceptance';
  bool get isCancelledAfterDiagnosis => status == 'cancelled_after_diagnosis';
  
  // Helpers generales
  bool get isCancelled => 
      isCancelledBeforeAcceptance || 
      isCancelledAfterAcceptance || 
      isCancelledAfterDiagnosis;
  
  bool get isActive => 
      isRequestSent || 
      isQuoted || 
      isAccepted || 
      isDiagnosing || 
      isPriceAdjustmentRequired || 
      isExecutionConfirmed;
  
  bool get isFinished => 
      isCompleted || 
      isCancelled || 
      isRejectedByTechnician || 
      isRejectedByClient || 
      isExpired;
  
  bool get isInProgress => isDiagnosing || isExecutionConfirmed;
  
  bool get isEmergency => serviceType == 'emergency';
  bool get isScheduled => serviceType == 'scheduled';
  bool get hasPhotos => photos.isNotEmpty;
  
  /// Obtener icono según tipo de servicio
  String get serviceTypeIcon => isEmergency ? '🚨' : '📅';
  
  /// Obtener label legible del estado (genérico - deprecated)
  @Deprecated('Usa getStatusLabelForClient() o getStatusLabelForTechnician()')
  String getStatusLabel() {
    return getStatusLabelForClient();
  }
  
  /// 🔹 PERSPECTIVA DEL CLIENTE
  /// El cliente ve los estados desde SU punto de vista
  String getStatusLabelForClient() {
    switch (status) {
      case 'request_sent':
      case 'pending':
        return 'Solicitud enviada'; // YO envié la solicitud
      case 'quoted':
        return 'Cotización recibida'; // EL TÉCNICO me envió cotización
      case 'accepted':
        return 'Cotización aceptada'; // YO acepté
      case 'diagnosing':
        return 'Técnico evaluando'; // EL TÉCNICO está evaluando
      case 'price_adjustment_required':
        return 'Nuevo presupuesto recibido'; // EL TÉCNICO solicita ajuste
      case 'execution_confirmed':
        return 'Servicio en ejecución'; // Ambos confirmaron
      case 'completed':
        return 'Servicio completado';
      case 'cancelled_before_acceptance':
        return 'Cancelado';
      case 'cancelled_after_acceptance':
        return 'Cancelado (con cargo)';
      case 'cancelled_after_diagnosis':
        return 'Cancelado (ajuste rechazado)';
      case 'rejected_by_technician':
        return 'Rechazado por técnico';
      case 'rejected_by_client':
        return 'Cotización rechazada';
      case 'expired':
        return 'Expirado (sin respuesta)';
      default:
        return 'Desconocido';
    }
  }
  
  /// 🔧 PERSPECTIVA DEL TÉCNICO
  /// El técnico ve los estados desde SU punto de vista
  String getStatusLabelForTechnician() {
    switch (status) {
      case 'request_sent':
      case 'pending':
        return 'Nueva solicitud'; // EL CLIENTE me envió solicitud
      case 'quoted':
        return 'Cotización enviada'; // YO envié cotización
      case 'accepted':
        return 'Cliente aceptó'; // EL CLIENTE aceptó mi cotización
      case 'diagnosing':
        return 'Evaluando en sitio'; // YO estoy evaluando
      case 'price_adjustment_required':
        return 'Ajuste enviado'; // YO envié nuevo presupuesto
      case 'execution_confirmed':
        return 'Ejecución confirmada'; // Ambos confirmaron
      case 'completed':
        return 'Servicio completado';
      case 'cancelled_before_acceptance':
        return 'Cancelado';
      case 'cancelled_after_acceptance':
        return 'Cliente canceló (cargo aplicado)';
      case 'cancelled_after_diagnosis':
        return 'Cliente rechazó ajuste';
      case 'rejected_by_technician':
        return 'Rechazado por mí';
      case 'rejected_by_client':
        return 'Cliente rechazó cotización';
      case 'expired':
        return 'Expirado';
      default:
        return 'Desconocido';
    }
  }
  
  /// Obtener color según estado (para UI)
  String getStatusColor() {
    switch (status) {
      case 'request_sent':
      case 'pending':
        return 'blue';
      case 'quoted':
      case 'accepted':
        return 'info';
      case 'diagnosing':
      case 'execution_confirmed':
        return 'primary';
      case 'price_adjustment_required':
        return 'warning';
      case 'completed':
        return 'success';
      case 'cancelled_before_acceptance':
      case 'cancelled_after_acceptance':
      case 'cancelled_after_diagnosis':
      case 'rejected_by_technician':
      case 'rejected_by_client':
      case 'expired':
        return 'error';
      default:
        return 'default';
    }
  }

  /// CopyWith
  ServiceRequestModel copyWith({
    String? status,
    String? problemDescription,
    List<String>? photos,
    String? scheduledDate,
    String? scheduledTime,
    PricingInfo? pricing,
    List<QuoteHistoryItem>? quoteHistory,
    DateTime? acceptedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    CancellationInfo? cancellation,
  }) {
    return ServiceRequestModel(
      id: id,
      clientId: clientId,
      technicianId: technicianId,
      subject: subject,
      status: status ?? this.status,
      serviceType: serviceType,
      problemDescription: problemDescription ?? this.problemDescription,
      photos: photos ?? this.photos,
      addressSnapshot: addressSnapshot,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      pricing: pricing ?? this.pricing,
      quoteHistory: quoteHistory ?? this.quoteHistory,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      cancellation: cancellation ?? this.cancellation,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

/// Snapshot de la dirección donde se realizará el servicio
class AddressSnapshot {
  final String alias; // "Casa", "Trabajo", etc.
  final String street;
  final String district;
  final CoordinatesData coordinates;

  AddressSnapshot({
    required this.alias,
    required this.street,
    required this.district,
    required this.coordinates,
  });

  factory AddressSnapshot.fromMap(Map<String, dynamic> data) {
    return AddressSnapshot(
      alias: data['alias'] ?? '',
      street: data['street'] ?? '',
      district: data['district'] ?? '',
      coordinates: CoordinatesData.fromMap(data['coordinates'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'alias': alias,
      'street': street,
      'district': district,
      'coordinates': coordinates.toMap(),
    };
  }

  /// Dirección completa
  String get fullAddress => '$street, $district';
}

/// Coordenadas geográficas
class CoordinatesData {
  final double latitude;
  final double longitude;

  CoordinatesData({
    required this.latitude,
    required this.longitude,
  });

  factory CoordinatesData.fromMap(Map<String, dynamic> data) {
    return CoordinatesData(
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

/// Información de precios y cotizaciones
class PricingInfo {
  final double baseReference; // Tarifa base (editada por el cliente)
  final double? initialQuote; // Primera cotización del técnico
  final double? updatedQuote; // Cotización actualizada
  final double? finalAmount; // Monto final cobrado
  final bool minimumChargeApplied; // Si se aplicó cargo mínimo

  PricingInfo({
    required this.baseReference,
    this.initialQuote,
    this.updatedQuote,
    this.finalAmount,
    this.minimumChargeApplied = false,
  });

  factory PricingInfo.fromMap(Map<String, dynamic> data) {
    return PricingInfo(
      baseReference: (data['baseReference'] ?? 0.0).toDouble(),
      initialQuote: data['initialQuote'] != null
          ? (data['initialQuote'] as num).toDouble()
          : null,
      updatedQuote: data['updatedQuote'] != null
          ? (data['updatedQuote'] as num).toDouble()
          : null,
      finalAmount: data['finalAmount'] != null
          ? (data['finalAmount'] as num).toDouble()
          : null,
      minimumChargeApplied: data['minimumChargeApplied'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'baseReference': baseReference,
      'initialQuote': initialQuote,
      'updatedQuote': updatedQuote,
      'finalAmount': finalAmount,
      'minimumChargeApplied': minimumChargeApplied,
    };
  }

  /// Obtener precio actual a mostrar
  double get currentPrice {
    if (finalAmount != null) return finalAmount!;
    if (updatedQuote != null) return updatedQuote!;
    if (initialQuote != null) return initialQuote!;
    return baseReference;
  }
}

/// Historial de cotizaciones
class QuoteHistoryItem {
  final String type; // 'initial', 'updated', 'final'
  final double amount;
  final String message; // Descripción/justificación
  final DateTime createdAt;

  QuoteHistoryItem({
    required this.type,
    required this.amount,
    required this.message,
    required this.createdAt,
  });

  factory QuoteHistoryItem.fromMap(Map<String, dynamic> data) {
    return QuoteHistoryItem(
      type: data['type'] ?? 'initial',
      amount: (data['amount'] ?? 0.0).toDouble(),
      message: data['message'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'amount': amount,
      'message': message,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

/// Información de cancelación
class CancellationInfo {
  final String? cancelledBy; // 'client' | 'technician'
  final String? reason;
  final bool penaltyApplied;

  CancellationInfo({
    this.cancelledBy,
    this.reason,
    this.penaltyApplied = false,
  });

  factory CancellationInfo.fromMap(Map<String, dynamic> data) {
    return CancellationInfo(
      cancelledBy: data['cancelledBy'],
      reason: data['reason'],
      penaltyApplied: data['penaltyApplied'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cancelledBy': cancelledBy,
      'reason': reason,
      'penaltyApplied': penaltyApplied,
    };
  }
}
