import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de Cliente (colección clients/)
class ClientModel {
  final String uid;
  final String userRef; // Referencia a users/{uid}
  final bool profileCompleted; // ⭐ NUEVO: indica si completó onboarding
  final List<AddressData> addresses;
  final List<PaymentMethodData> paymentMethods; // ⭐ NUEVO
  final List<String> favoritesTechnicians;
  final int totalRequests;
  final DateTime createdAt;
  final DateTime updatedAt;

  ClientModel({
    required this.uid,
    required this.userRef,
    this.profileCompleted = false,
    required this.addresses,
    required this.paymentMethods,
    required this.favoritesTechnicians,
    required this.totalRequests,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Crear desde Firestore
  factory ClientModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ClientModel(
      uid: doc.id,
      userRef: data['userRef'] ?? 'users/${doc.id}',
      profileCompleted: data['profileCompleted'] ?? false,
      addresses: (data['addresses'] as List<dynamic>?)
              ?.map((item) => AddressData.fromMap(item))
              .toList() ??
          [],
      paymentMethods: (data['paymentMethods'] as List<dynamic>?)
              ?.map((item) => PaymentMethodData.fromMap(item))
              .toList() ??
          [],
      favoritesTechnicians:
          List<String>.from(data['favoritesTechnicians'] ?? []),
      totalRequests: data['totalRequests'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convertir a Map
  Map<String, dynamic> toMap() {
    return {
      'userRef': userRef,
      'profileCompleted': profileCompleted,
      'addresses': addresses.map((addr) => addr.toMap()).toList(),
      'paymentMethods': paymentMethods.map((pm) => pm.toMap()).toList(),
      'favoritesTechnicians': favoritesTechnicians,
      'totalRequests': totalRequests,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Helpers
  bool get hasAddresses => addresses.isNotEmpty;
  bool get hasFavorites => favoritesTechnicians.isNotEmpty;
  bool get hasPaymentMethods => paymentMethods.isNotEmpty;
  AddressData? get defaultAddress =>
      addresses.isEmpty ? null : addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first);
  PaymentMethodData? get defaultPaymentMethod =>
      paymentMethods.isEmpty ? null : paymentMethods.firstWhere((p) => p.isDefault, orElse: () => paymentMethods.first);

  /// CopyWith
  ClientModel copyWith({
    bool? profileCompleted,
    List<AddressData>? addresses,
    List<PaymentMethodData>? paymentMethods,
    List<String>? favoritesTechnicians,
    int? totalRequests,
  }) {
    return ClientModel(
      uid: uid,
      userRef: userRef,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      addresses: addresses ?? this.addresses,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      favoritesTechnicians: favoritesTechnicians ?? this.favoritesTechnicians,
      totalRequests: totalRequests ?? this.totalRequests,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

/// Datos de dirección
class AddressData {
  final String id;
  final String? alias; // ⭐ NUEVO: "Casa", "Trabajo", etc.
  final String street;
  final String city;
  final String? district;
  final String? reference;
  final double lat; // ⭐ AHORA OBLIGATORIO
  final double lng; // ⭐ AHORA OBLIGATORIO
  final bool isDefault;

  AddressData({
    required this.id,
    this.alias,
    required this.street,
    required this.city,
    this.district,
    this.reference,
    required this.lat,
    required this.lng,
    this.isDefault = false,
  });

  factory AddressData.fromMap(Map<String, dynamic> data) {
    return AddressData(
      id: data['id'] ?? '',
      alias: data['alias'],
      street: data['street'] ?? '',
      city: data['city'] ?? '',
      district: data['district'],
      reference: data['reference'],
      lat: (data['lat'] ?? 0.0).toDouble(),
      lng: (data['lng'] ?? 0.0).toDouble(),
      isDefault: data['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alias': alias,
      'street': street,
      'city': city,
      'district': district,
      'reference': reference,
      'lat': lat,
      'lng': lng,
      'isDefault': isDefault,
    };
  }

  /// Dirección completa como string
  String get fullAddress {
    final parts = <String>[];
    if (alias != null) parts.add(alias!);
    parts.add(street);
    if (district != null) parts.add(district!);
    parts.add(city);
    return parts.join(', ');
  }
}

/// Datos de método de pago
class PaymentMethodData {
  final String id;
  final String type; // 'yape', 'plin', 'card'
  final String? number; // Número de Yape/Plin o últimos 4 dígitos de tarjeta
  final String? cardToken; // Token de tarjeta (si es tarjeta)
  final bool isDefault;

  PaymentMethodData({
    required this.id,
    required this.type,
    this.number,
    this.cardToken,
    this.isDefault = false,
  });

  factory PaymentMethodData.fromMap(Map<String, dynamic> data) {
    return PaymentMethodData(
      id: data['id'] ?? '',
      type: data['type'] ?? 'yape',
      number: data['number'],
      cardToken: data['cardToken'],
      isDefault: data['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'number': number,
      'cardToken': cardToken,
      'isDefault': isDefault,
    };
  }

  /// Nombre visual del método
  String get displayName {
    switch (type) {
      case 'yape':
        return 'Yape ${number ?? ''}';
      case 'plin':
        return 'Plin ${number ?? ''}';
      case 'card':
        return 'Tarjeta **** ${number ?? ''}';
      default:
        return type;
    }
  }
}
