import '../../../core/services/base_firestore_service.dart';
import '../../auth/data/technician_model.dart';
import '../../auth/data/client_model.dart'; // Para AddressData
import 'package:cloud_firestore/cloud_firestore.dart';

/// Servicio para la colección de técnicos usando patrón Repository
class TechnicianFirestoreService extends BaseFirestoreService<TechnicianModel> {
  @override
  String get collectionName => 'technicians';

  @override
  TechnicianModel fromMap(Map<String, dynamic> map, String id) {
    return TechnicianModel(
      uid: id,
      userRef: map['userRef'] ?? 'users/$id',
      profileCompleted: map['profileCompleted'] ?? false,
      specialty: map['specialty'] ?? '',
      yearsExperience: map['yearsExperience'] ?? 0,
      description: map['description'] ?? '',
      verification: VerificationData.fromMap(map['verification'] ?? {}),
      serviceArea: ServiceAreaData.fromMap(map['serviceArea'] ?? {}),
      pricing: PricingData.fromMap(map['pricing'] ?? {}),
      badges: List<String>.from(map['badges'] ?? []),
      portfolio: List<String>.from(map['portfolio'] ?? []),
      rating: RatingData.fromMap(map['rating'] ?? {}),
      availabilityStatus: map['availabilityStatus'] ?? 'offline',
      addresses: (map['addresses'] as List<dynamic>?)
              ?.map((item) => AddressData.fromMap(item))
              .toList() ??
          [],
      payment: PaymentData.fromMap(map['payment'] ?? {}),
      earnings: EarningsData.fromMap(map['earnings'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  @override
  Map<String, dynamic> toMap(TechnicianModel model) {
    return model.toMap();
  }

  // Métodos específicos para técnicos

  /// Obtener técnicos por especialidad
  Future<List<TechnicianModel>> getBySpecialty(String specialty, {int? limit}) async {
    return getWhere(field: 'specialty', isEqualTo: specialty, limit: limit);
  }

  /// Obtener técnicos disponibles
  Future<List<TechnicianModel>> getAvailable({int? limit}) async {
    return getWhere(
      field: 'availabilityStatus',
      isEqualTo: 'available',
      limit: limit,
    );
  }

  /// Obtener técnicos con perfil completo
  Future<List<TechnicianModel>> getWithCompleteProfile({int? limit}) async {
    return getWhere(field: 'profileCompleted', isEqualTo: true, limit: limit);
  }

  /// Actualizar disponibilidad
  Future<void> updateAvailability(String technicianId, String status) async {
    return updateFields(technicianId, {'availabilityStatus': status});
  }

  /// Actualizar ubicación
  Future<void> updateLocation(
    String technicianId,
    double latitude,
    double longitude,
  ) async {
    return updateFields(technicianId, {
      'location': {
        'latitude': latitude,
        'longitude': longitude,
        'lastUpdate': FieldValue.serverTimestamp(),
      }
    });
  }

  /// Agregar foto al portfolio (URL)
  Future<void> addPortfolioItem(String technicianId, String photoUrl) async {
    return updateFields(technicianId, {
      'portfolio': FieldValue.arrayUnion([photoUrl])
    });
  }

  /// Actualizar calificación
  Future<void> updateRating(
    String technicianId,
    double newRating,
    int newCount,
  ) async {
    return updateFields(technicianId, {
      'rating.average': newRating,
      'rating.count': newCount,
    });
  }

  /// Marcar perfil como completado
  Future<void> markProfileAsCompleted(String technicianId) async {
    return updateFields(technicianId, {'profileCompleted': true});
  }

  /// Buscar técnicos por distrito
  Future<List<Map<String, dynamic>>> searchByDistrict(
    String district, {
    int limit = 10,
  }) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .where('serviceArea.districts', arrayContains: district)
          .where('profileCompleted', isEqualTo: true)
          .where('availabilityStatus', isEqualTo: 'available')
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      throw Exception('Error buscando técnicos por distrito: $e');
    }
  }

  /// Obtener técnicos recomendados por calificación
  Future<List<Map<String, dynamic>>> getRecommended({
    String? district,
    int limit = 10,
  }) async {
    try {
      Query query = FirebaseFirestore.instance
          .collection(collectionName)
          .where('profileCompleted', isEqualTo: true)
          .orderBy('rating.average', descending: true);

      if (district != null) {
        query = query.where('serviceArea.districts', arrayContains: district);
      }

      final snapshot = await query.limit(limit).get();

      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      throw Exception('Error obteniendo técnicos recomendados: $e');
    }
  }

  /// Obtener técnicos por múltiples especialidades
  Future<List<Map<String, dynamic>>> getBySpecialties(
    List<String> specialties, {
    int limit = 20,
  }) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .where('specialty', whereIn: specialties)
          .where('profileCompleted', isEqualTo: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      throw Exception('Error obteniendo técnicos por especialidades: $e');
    }
  }

  /// Incrementar visitas al perfil
  Future<void> incrementProfileViews(String technicianId) async {
    return updateFields(technicianId, {
      'stats.profileViews': FieldValue.increment(1),
    });
  }
}
