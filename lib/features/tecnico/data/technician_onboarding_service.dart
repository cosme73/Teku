import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firebase_config.dart';
import '../../../core/services/appwrite_storage_service.dart';
import '../../auth/data/technician_model.dart';
import 'technician_repository.dart';

/// Servicio para completar el onboarding del técnico
class TechnicianOnboardingService {
  final TechnicianRepository _repository = TechnicianRepository();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AppwriteStorageService _appwriteStorage = AppwriteStorageService();

  // ==================== PASO 0: FOTO DE PERFIL ====================
  
  /// Guardar foto de perfil en Appwrite (con compresión)
  Future<String> uploadProfilePhoto({
    required String userId,
    required File photoFile,
  }) async {
    try {
      final photoUrl = await _appwriteStorage.uploadProfileImage(
        userId: userId,
        imageFile: photoFile,
      );
      
      return photoUrl;
    } catch (e) {
      throw Exception('Error al subir foto de perfil: $e');
    }
  }

  // ==================== PASO 1: DNI (SIMULADO) ====================
  
  /// Guardar datos de DNI (SIN subir fotos reales, solo simular)
  Future<void> saveDniData({
    required String technicianId,
    required String dniNumber,
    required String photoUrl, // URL de Appwrite de la foto de perfil
    File? dniFrontPhoto,
    File? dniBackPhoto,
  }) async {
    print('💾 [TechnicianOnboarding] Guardando photoUrl en Firestore: $photoUrl');
    
    // Simulamos que las fotos fueron subidas y guardamos la foto de perfil
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'photoUrl': photoUrl, // URL de Appwrite
      'verification.dniNumber': dniNumber,
      'verification.dniPhotos': {
        'front': 'simulado_dni_front',
        'back': 'simulado_dni_back',
      },
      'verification.dniSubmittedAt': FieldValue.serverTimestamp(),
      'verification.dniVerified': false, // Pendiente de verificación manual
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Actualizar también la colección users para que aparezca en AuthProvider
    await _firestore
        .collection(FirebaseConfig.usersCollection)
        .doc(technicianId)
        .update({'photoUrl': photoUrl});
  }

  // ==================== PASO 2: DATOS PROFESIONALES ====================

  /// Guardar datos profesionales
  Future<void> saveProfessionalData({
    required String technicianId,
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

  // ==================== PASO 3: ÁREA DE SERVICIO ====================

  /// Guardar área de servicio y ubicación base
  Future<void> saveServiceArea({
    required String technicianId,
    required List<String> districts,
    required double maxDistance,
    required bool acceptsRemote,
    required double lat,
    required double lng,
    required String address,
  }) async {
    // Crear dirección del taller/base
    final Map<String, dynamic> addressData = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'alias': 'Taller',
      'street': address,
      'city': 'Lima',
      'district': districts.isNotEmpty ? districts.first : '',
      'reference': '',
      'lat': lat,
      'lng': lng,
      'isDefault': true,
    };

    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'serviceArea.districts': districts,
      'serviceArea.maxDistanceKm': maxDistance,
      'serviceArea.acceptsRemote': acceptsRemote,
      'addresses': [addressData], // Guardar ubicación en addresses
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== PASO 4: PRECIOS ====================

  /// Guardar tarifas de servicio
  Future<void> savePricing({
    required String technicianId,
    required double baseRate,
    required double emergencyRate,
  }) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'pricing.baseRate': baseRate,
      'pricing.emergencyRate': emergencyRate,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== PASO 5: DISPONIBILIDAD ====================

  /// Guardar horarios de disponibilidad
  Future<void> saveAvailability({
    required String technicianId,
    required Map<String, dynamic> schedule,
    required bool acceptsEmergencies,
  }) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'serviceArea.schedule': schedule,
      'serviceArea.acceptsEmergencies': acceptsEmergencies,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== PASO 6: MÉTODOS DE COBRO ====================

  /// Guardar métodos de cobro
  Future<void> savePaymentMethods({
    required String technicianId,
    required List<String> acceptedMethods,
    String? phoneNumber,
    String? bankAccount,
    String? bankName,
  }) async {
    final paymentData = <String, dynamic>{
      'payment.acceptedMethods': acceptedMethods,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      paymentData['payment.phoneNumber'] = phoneNumber;
    }
    if (bankAccount != null) {
      paymentData['payment.bankAccount'] = bankAccount;
    }
    if (bankName != null) {
      paymentData['payment.bankName'] = bankName;
    }

    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update(paymentData);
  }

  // ==================== PASO 7: COMPLETAR ONBOARDING ====================

  /// Marcar onboarding como completado
  Future<void> completeOnboarding(String technicianId) async {
    await _repository.markProfileAsCompleted(technicianId);

    // Activar el técnico
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .update({
      'availabilityStatus': 'available',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==================== HELPERS ====================

  /// Obtener técnico actual
  Future<TechnicianModel?> getTechnician(String technicianId) async {
    return await _repository.getTechnicianById(technicianId);
  }

  /// Verificar si ya completó el onboarding
  Future<bool> hasCompletedOnboarding(String technicianId) async {
    final tech = await getTechnician(technicianId);
    return tech?.profileCompleted ?? false;
  }
}
