import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firebase_config.dart';
import '../../../core/services/appwrite_storage_service.dart';
import '../../auth/data/technician_model.dart';

/// Repositorio para gestionar datos de técnicos
class TechnicianRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AppwriteStorageService _appwriteStorage = AppwriteStorageService();

  // ==================== PERFIL ====================

  /// Obtener técnico por ID
  Future<TechnicianModel?> getTechnicianById(String technicianId) async {
    final doc = await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .get();

    if (!doc.exists) return null;
    return TechnicianModel.fromFirestore(doc);
  }

  /// Actualizar perfil del técnico
  Future<void> updateTechnicianProfile(
    String technicianId,
    Map<String, dynamic> data,
  ) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Marcar perfil como completado
  Future<void> markProfileAsCompleted(String technicianId) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'profileCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== VERIFICACIÓN ====================

  // Nota: Los métodos de verificación (uploadDniFrontPhoto, uploadDniBackPhoto, uploadSelfiePhoto)
  // se manejan a través del TechnicianOnboardingService que usa AppwriteStorageService

  /// Guardar datos de verificación
  Future<void> saveVerificationData(
    String technicianId, {
    required String dniFrontUrl,
    required String dniBackUrl,
    required String selfieUrl,
    required String dniNumberHash,
  }) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'verification.dniFrontPhoto': dniFrontUrl,
      'verification.dniBackPhoto': dniBackUrl,
      'verification.selfiePhoto': selfieUrl,
      'verification.dniNumberHash': dniNumberHash,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== DATOS PROFESIONALES ====================

  /// Actualizar datos profesionales
  Future<void> updateProfessionalData(
    String technicianId, {
    required List<String> specialty,
    required int yearsExperience,
    required String description,
  }) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'specialty': specialty,
      'yearsExperience': yearsExperience,
      'description': description,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== ÁREA DE SERVICIO ====================

  /// Actualizar área de servicio
  Future<void> updateServiceArea(
    String technicianId,
    ServiceAreaData serviceArea,
  ) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'serviceArea': serviceArea.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== PRECIOS ====================

  /// Actualizar precios
  Future<void> updatePricing(
    String technicianId,
    PricingData pricing,
  ) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'pricing': pricing.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== DISPONIBILIDAD ====================

  /// Actualizar disponibilidad semanal
  Future<void> updateAvailability(
    String technicianId,
    Map<String, Map<String, dynamic>> availability,
  ) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'availability': availability,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== MÉTODOS DE PAGO ====================

  /// Actualizar métodos de pago
  Future<void> updatePaymentMethods(
    String technicianId,
    PaymentData payment,
  ) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'payment': payment.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== PORTAFOLIO ====================

  /// Subir foto de portafolio usando Appwrite Storage
  Future<String> uploadPortfolioPhoto(String technicianId, File photo) async {
    return await _appwriteStorage.uploadPortfolioImage(
      userId: technicianId,
      imageFile: photo,
    );
  }

  /// Agregar foto al portafolio
  Future<void> addToPortfolio(String technicianId, String photoUrl) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'portfolio': FieldValue.arrayUnion([photoUrl]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== ESTADO ====================

  /// Cambiar estado de disponibilidad
  Future<void> updateAvailabilityStatus(
    String technicianId,
    String status,
  ) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'availabilityStatus': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== UBICACIÓN ====================

  /// Actualizar ubicación actual
  Future<void> updateLocation(
    String technicianId, {
    required double lat,
    required double lng,
  }) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'location': GeoPoint(lat, lng),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
