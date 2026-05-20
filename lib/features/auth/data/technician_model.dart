import 'package:cloud_firestore/cloud_firestore.dart';
import 'client_model.dart';

/// Modelo de Técnico (colección technicians/)
class TechnicianModel {
  final String uid;
  final String userRef; // Referencia a users/{uid}
  final bool profileCompleted; // ⭐ NUEVO: indica si completó onboarding
  final List<String> specialty; // Especialidades (puede tener varias)
  final int yearsExperience;
  final String description;
  final VerificationData verification;
  final ServiceAreaData serviceArea; // ⭐ NUEVO: datos de área de servicio
  final PricingData pricing; // ⭐ NUEVO: tarifas
  final List<String> badges;
  final List<String> portfolio; // URLs de imágenes del portafolio
  final RatingData rating;
  final String availabilityStatus; // 'available', 'busy', 'offline'
  final List<AddressData> addresses; // ⭐ Direcciones del técnico (taller, oficina, etc.)
  final PaymentData payment; // ⭐ NUEVO: métodos de cobro
  final EarningsData earnings;
  final DateTime createdAt;
  final DateTime updatedAt;

  TechnicianModel({
    required this.uid,
    required this.userRef,
    this.profileCompleted = false,
    required this.specialty,
    required this.yearsExperience,
    required this.description,
    required this.verification,
    required this.serviceArea,
    required this.pricing,
    required this.badges,
    required this.portfolio,
    required this.rating,
    required this.availabilityStatus,
    required this.addresses,
    required this.payment,
    required this.earnings,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Crear desde Firestore
  factory TechnicianModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Helper para convertir valores que pueden ser String o List a String
    String parseStringField(dynamic value, String defaultValue) {
      if (value == null) return defaultValue;
      if (value is String) return value;
      if (value is List && value.isNotEmpty) {
        return value.first.toString();
      }
      return defaultValue;
    }
    
    return TechnicianModel(
      uid: doc.id,
      userRef: data['userRef'] ?? 'users/${doc.id}',
      profileCompleted: data['profileCompleted'] ?? false,
      specialty: List<String>.from(data['specialty'] ?? []),
      yearsExperience: data['yearsExperience'] ?? 0,
      description: parseStringField(data['description'], ''),
      verification: VerificationData.fromMap(data['verification'] ?? {}),
      serviceArea: ServiceAreaData.fromMap(data['serviceArea'] ?? {}),
      pricing: PricingData.fromMap(data['pricing'] ?? {}),
      badges: List<String>.from(data['badges'] ?? []),
      portfolio: List<String>.from(data['portfolio'] ?? []),
      rating: RatingData.fromMap(data['rating'] ?? {}),
      availabilityStatus: parseStringField(data['availabilityStatus'], 'offline'),
      addresses: (data['addresses'] as List<dynamic>?)
              ?.map((item) => AddressData.fromMap(item))
              .toList() ??
          [],
      payment: PaymentData.fromMap(data['payment'] ?? {}),
      earnings: EarningsData.fromMap(data['earnings'] ?? {}),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convertir a Map
  Map<String, dynamic> toMap() {
    return {
      'userRef': userRef,
      'profileCompleted': profileCompleted,
      'specialty': specialty,
      'yearsExperience': yearsExperience,
      'description': description,
      'verification': verification.toMap(),
      'serviceArea': serviceArea.toMap(),
      'pricing': pricing.toMap(),
      'badges': badges,
      'portfolio': portfolio,
      'rating': rating.toMap(),
      'availabilityStatus': availabilityStatus,
      'addresses': addresses.map((a) => a.toMap()).toList(),
      'payment': payment.toMap(),
      'earnings': earnings.toMap(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Helpers
  bool get isVerified => verification.dniVerified;
  bool get isAvailable => availabilityStatus == 'available';
  bool get hasCleanRecord => verification.criminalRecord == 'clean';
  double get ratingAverage => rating.average;
  int get totalReviews => rating.totalReviews;
  bool get hasAddresses => addresses.isNotEmpty;
  AddressData? get primaryAddress => addresses.isEmpty 
      ? null 
      : addresses.firstWhere(
          (a) => a.alias == 'Taller' || a.alias == 'Oficina', 
          orElse: () => addresses.first
        );

  /// CopyWith
  TechnicianModel copyWith({
    bool? profileCompleted,
    List<String>? specialty,
    int? yearsExperience,
    String? description,
    VerificationData? verification,
    ServiceAreaData? serviceArea,
    PricingData? pricing,
    String? availabilityStatus,
    List<AddressData>? addresses,
    PaymentData? payment,
  }) {
    return TechnicianModel(
      uid: uid,
      userRef: userRef,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      specialty: specialty ?? this.specialty,
      yearsExperience: yearsExperience ?? this.yearsExperience,
      description: description ?? this.description,
      verification: verification ?? this.verification,
      serviceArea: serviceArea ?? this.serviceArea,
      pricing: pricing ?? this.pricing,
      badges: badges,
      portfolio: portfolio,
      rating: rating,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      addresses: addresses ?? this.addresses,
      payment: payment ?? this.payment,
      earnings: earnings,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

/// Datos de verificación
class VerificationData {
  final bool dniVerified;
  final String? dniNumber;
  final String? dniNumberHash;
  final DniPhotosData? dniPhotos; // Fotos del DNI
  final String? selfiePhoto; // Selfie para validación
  final String criminalRecord; // 'clean', 'pending', 'failed'
  final DateTime? verifiedAt;
  final DateTime? dniSubmittedAt;

  VerificationData({
    required this.dniVerified,
    this.dniNumber,
    this.dniNumberHash,
    this.dniPhotos,
    this.selfiePhoto,
    required this.criminalRecord,
    this.verifiedAt,
    this.dniSubmittedAt,
  });

  factory VerificationData.fromMap(Map<String, dynamic> data) {
    return VerificationData(
      dniVerified: data['dniVerified'] ?? false,
      dniNumber: data['dniNumber'],
      dniNumberHash: data['dniNumberHash'],
      dniPhotos: data['dniPhotos'] != null ? DniPhotosData.fromMap(data['dniPhotos']) : null,
      selfiePhoto: data['selfiePhoto'],
      criminalRecord: data['criminalRecord'] ?? 'pending',
      verifiedAt: (data['verifiedAt'] as Timestamp?)?.toDate(),
      dniSubmittedAt: (data['dniSubmittedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dniVerified': dniVerified,
      'dniNumber': dniNumber,
      'dniNumberHash': dniNumberHash,
      'dniPhotos': dniPhotos?.toMap(),
      'selfiePhoto': selfiePhoto,
      'criminalRecord': criminalRecord,
      'verifiedAt': verifiedAt != null ? Timestamp.fromDate(verifiedAt!) : null,
      'dniSubmittedAt': dniSubmittedAt != null ? Timestamp.fromDate(dniSubmittedAt!) : null,
    };
  }
}

/// Datos de fotos del DNI
class DniPhotosData {
  final String? front;
  final String? back;

  DniPhotosData({
    this.front,
    this.back,
  });

  factory DniPhotosData.fromMap(Map<String, dynamic> data) {
    return DniPhotosData(
      front: data['front'],
      back: data['back'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'front': front,
      'back': back,
    };
  }
}

/// ⭐ NUEVO: Datos de área de servicio
class ServiceAreaData {
  final List<String> districts; // Distritos donde trabaja
  final double maxDistanceKm; // Distancia máxima en km
  final bool acceptsEmergencies; // Acepta emergencias
  final bool acceptsRemote; // Acepta trabajos remotos
  final Map<String, DayScheduleData>? schedule; // Horario por día

  ServiceAreaData({
    this.districts = const [],
    this.maxDistanceKm = 15.0,
    this.acceptsEmergencies = false,
    this.acceptsRemote = false,
    this.schedule,
  });

  factory ServiceAreaData.fromMap(Map<String, dynamic> data) {
    Map<String, DayScheduleData>? scheduleMap;
    if (data['schedule'] != null) {
      final scheduleData = data['schedule'] as Map<String, dynamic>;
      scheduleMap = scheduleData.map(
        (key, value) => MapEntry(key, DayScheduleData.fromMap(value)),
      );
    }

    return ServiceAreaData(
      districts: List<String>.from(data['districts'] ?? []),
      maxDistanceKm: (data['maxDistanceKm'] ?? 15.0).toDouble(),
      acceptsEmergencies: data['acceptsEmergencies'] ?? false,
      acceptsRemote: data['acceptsRemote'] ?? false,
      schedule: scheduleMap,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'districts': districts,
      'maxDistanceKm': maxDistanceKm,
      'acceptsEmergencies': acceptsEmergencies,
      'acceptsRemote': acceptsRemote,
      'schedule': schedule?.map((key, value) => MapEntry(key, value.toMap())),
    };
  }
}

/// Datos de horario por día
class DayScheduleData {
  final bool available;
  final String start; // Formato: "HH:mm"
  final String end; // Formato: "HH:mm"

  DayScheduleData({
    required this.available,
    required this.start,
    required this.end,
  });

  factory DayScheduleData.fromMap(Map<String, dynamic> data) {
    return DayScheduleData(
      available: data['available'] ?? false,
      start: data['start'] ?? '08:00',
      end: data['end'] ?? '18:00',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'available': available,
      'start': start,
      'end': end,
    };
  }
}

/// ⭐ NUEVO: Datos de tarifas
class PricingData {
  final double baseRate; // Tarifa base
  final double emergencyRate; // Tarifa de emergencia

  PricingData({
    required this.baseRate,
    required this.emergencyRate,
  });

  factory PricingData.fromMap(Map<String, dynamic> data) {
    return PricingData(
      baseRate: (data['baseRate'] ?? 0.0).toDouble(),
      emergencyRate: (data['emergencyRate'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'baseRate': baseRate,
      'emergencyRate': emergencyRate,
    };
  }
}

/// ⭐ NUEVO: Datos de métodos de cobro
class PaymentData {
  final List<String> acceptedMethods; // ['efectivo', 'yape', 'plin']
  final String? phoneNumber; // Número asociado para Yape/Plin
  final String? bankAccount;
  final String? bankName;

  PaymentData({
    this.acceptedMethods = const [],
    this.phoneNumber,
    this.bankAccount,
    this.bankName,
  });

  factory PaymentData.fromMap(Map<String, dynamic> data) {
    return PaymentData(
      acceptedMethods: List<String>.from(data['acceptedMethods'] ?? []),
      phoneNumber: data['phoneNumber'],
      bankAccount: data['bankAccount'],
      bankName: data['bankName'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'acceptedMethods': acceptedMethods,
      'phoneNumber': phoneNumber,
      'bankAccount': bankAccount,
      'bankName': bankName,
    };
  }

  /// Tiene al menos un método de pago configurado
  bool get hasPaymentMethod => acceptedMethods.isNotEmpty;
  
  /// Acepta efectivo
  bool get acceptsCash => acceptedMethods.contains('efectivo');
  
  /// Acepta Yape
  bool get acceptsYape => acceptedMethods.contains('yape');
  
  /// Acepta Plin
  bool get acceptsPlin => acceptedMethods.contains('plin');
}

// NOTA: PortfolioItem no se usa actualmente
// El portfolio se maneja como List<String> (URLs de imágenes)
// Esta clase queda documentada para futuras implementaciones
/*
/// Item de portafolio (NO EN USO - para futuras mejoras)
class PortfolioItem {
  final String beforeImage;
  final String afterImage;
  final String description;
  final DateTime? date;

  PortfolioItem({
    required this.beforeImage,
    required this.afterImage,
    required this.description,
    this.date,
  });

  factory PortfolioItem.fromMap(Map<String, dynamic> data) {
    return PortfolioItem(
      beforeImage: data['beforeImage'] ?? '',
      afterImage: data['afterImage'] ?? '',
      description: data['description'] ?? '',
      date: (data['date'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'beforeImage': beforeImage,
      'afterImage': afterImage,
      'description': description,
      'date': date != null ? Timestamp.fromDate(date!) : null,
    };
  }
}
*/

/// Datos de calificación
class RatingData {
  final double average;
  final int totalReviews;

  RatingData({
    required this.average,
    required this.totalReviews,
  });

  factory RatingData.fromMap(Map<String, dynamic> data) {
    return RatingData(
      average: (data['average'] ?? 0.0).toDouble(),
      totalReviews: data['totalReviews'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'average': average,
      'totalReviews': totalReviews,
    };
  }
}

/// Datos de ganancias
class EarningsData {
  final double today;
  final double week;
  final double month;
  final double total;

  EarningsData({
    this.today = 0.0,
    this.week = 0.0,
    this.month = 0.0,
    this.total = 0.0,
  });

  factory EarningsData.fromMap(Map<String, dynamic> data) {
    return EarningsData(
      today: (data['today'] ?? 0.0).toDouble(),
      week: (data['week'] ?? 0.0).toDouble(),
      month: (data['month'] ?? 0.0).toDouble(),
      total: (data['total'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'today': today,
      'week': week,
      'month': month,
      'total': total,
    };
  }
}
