import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'service_request_model.dart';
import '../../../core/services/appwrite_storage_service.dart';
import '../../../core/firebase/firebase_config.dart';

/// Servicio para gestionar solicitudes de servicio en Firebase
class ServiceRequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AppwriteStorageService _appwriteStorage = AppwriteStorageService();

  static const String _collection = 'service_requests';

  /// Crear una nueva solicitud de servicio
  Future<String> createServiceRequest({
    required String clientId,
    required String technicianId,
    required String subject,
    required String problemDescription,
    required AddressSnapshot address,
    required String serviceType, // 'emergency' | 'scheduled'
    required double baseReference,
    String? scheduledDate,
    String? scheduledTime,
    List<File>? photoFiles,
  }) async {
    try {
      // 1. Subir fotos de evidencia a Appwrite (si hay)
      List<String> photoUrls = [];
      if (photoFiles != null && photoFiles.isNotEmpty) {
        for (final photoFile in photoFiles) {
          final url = await _appwriteStorage.uploadEvidencePhoto(
            requestId: 'temp_${DateTime.now().millisecondsSinceEpoch}',
            photoFile: photoFile,
          );
          print('💾 [ServiceRequest] URL de evidencia generada: $url');
          photoUrls.add(url);
        }
      }

      // 2. Crear documento de solicitud
      final now = DateTime.now();
      final requestData = ServiceRequestModel(
        id: '', // Se asignará por Firestore
        clientId: clientId,
        technicianId: technicianId,
        subject: subject,
        status: 'request_sent', // Estado inicial según modelo TEKU
        serviceType: serviceType,
        problemDescription: problemDescription,
        photos: photoUrls,
        addressSnapshot: address,
        scheduledDate: scheduledDate,
        scheduledTime: scheduledTime,
        pricing: PricingInfo(
          baseReference: baseReference,
        ),
        createdAt: now,
        updatedAt: now,
      );

      // 3. Guardar en Firestore
      final docRef = await _firestore
          .collection(_collection)
          .add(requestData.toMap());

      return docRef.id;
    } catch (e) {
      print('Error creando solicitud de servicio: $e');
      rethrow;
    }
  }

  /// Obtener solicitud por ID
  Future<ServiceRequestModel?> getServiceRequest(String requestId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(requestId).get();
      if (!doc.exists) return null;
      return ServiceRequestModel.fromFirestore(doc);
    } catch (e) {
      print('Error obteniendo solicitud: $e');
      return null;
    }
  }

  /// Obtener solicitudes del cliente
  Stream<List<ServiceRequestModel>> getClientRequests(String clientId) {
    print('🔍 [ServiceRequestService] Obteniendo solicitudes para cliente: $clientId');
    return _firestore
        .collection(_collection)
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          print('📦 [ServiceRequestService] Documentos recibidos: ${snapshot.docs.length}');
          return snapshot.docs.map((doc) {
            try {
              final request = ServiceRequestModel.fromFirestore(doc);
              print('✅ [ServiceRequestService] Documento parseado: ${doc.id}');
              return request;
            } catch (e, stackTrace) {
              print('❌ [ServiceRequestService] Error parseando doc ${doc.id}: $e');
              print('Stack trace: $stackTrace');
              print('Data: ${doc.data()}');
              rethrow;
            }
          }).toList();
        })
        .handleError((error) {
          print('❌ [ServiceRequestService] Error en stream: $error');
          throw error;
        });
  }

  /// Obtener solicitudes del técnico
  Stream<List<ServiceRequestModel>> getTechnicianRequests(
    String technicianId, {
    List<String>? statusFilter,
  }) {
    print('🔍 [ServiceRequestService] Obteniendo solicitudes para técnico: $technicianId');
    Query query = _firestore
        .collection(_collection)
        .where('technicianId', isEqualTo: technicianId);

    if (statusFilter != null && statusFilter.isNotEmpty) {
      query = query.where('status', whereIn: statusFilter);
      print('🔍 [ServiceRequestService] Filtro de estados: $statusFilter');
    }

    return query
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          print('📦 [ServiceRequestService] Documentos recibidos: ${snapshot.docs.length}');
          return snapshot.docs.map((doc) {
            try {
              final request = ServiceRequestModel.fromFirestore(doc);
              print('✅ [ServiceRequestService] Documento parseado: ${doc.id}');
              return request;
            } catch (e, stackTrace) {
              print('❌ [ServiceRequestService] Error parseando doc ${doc.id}: $e');
              print('Stack trace: $stackTrace');
              print('Data: ${doc.data()}');
              rethrow;
            }
          }).toList();
        })
        .handleError((error) {
          print('❌ [ServiceRequestService] Error en stream: $error');
          throw error;
        });
  }

  /// Actualizar estado de la solicitud
  Future<void> updateRequestStatus(String requestId, String newStatus) async {
    print('🔄 [ServiceRequestService] Actualizando estado: $requestId -> $newStatus');
    await _firestore.collection(_collection).doc(requestId).update({
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    print('✅ [ServiceRequestService] Estado actualizado exitosamente');
  }

  /// Agregar cotización inicial del técnico
  Future<void> addInitialQuote({
    required String requestId,
    required double amount,
    required String message,
  }) async {
    print('💰 [ServiceRequestService] Agregando cotización: requestId=$requestId, amount=$amount');
    final quoteItem = QuoteHistoryItem(
      type: 'initial',
      amount: amount,
      message: message,
      createdAt: DateTime.now(),
    );

    await _firestore.collection(_collection).doc(requestId).update({
      'status': 'quoted',
      'pricing.initialQuote': amount,
      'quoteHistory': FieldValue.arrayUnion([quoteItem.toMap()]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    print('✅ [ServiceRequestService] Cotización agregada exitosamente');
  }

  /// Actualizar cotización
  Future<void> updateQuote({
    required String requestId,
    required double amount,
    required String message,
  }) async {
    final quoteItem = QuoteHistoryItem(
      type: 'updated',
      amount: amount,
      message: message,
      createdAt: DateTime.now(),
    );

    await _firestore.collection(_collection).doc(requestId).update({
      'status': 'price_updated',
      'pricing.updatedQuote': amount,
      'quoteHistory': FieldValue.arrayUnion([quoteItem.toMap()]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Cliente acepta la cotización inicial → FASE 3: Aceptación
  Future<void> acceptQuote(String requestId) async {
    await _firestore.collection(_collection).doc(requestId).update({
      'status': 'accepted',
      'acceptedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Técnico inicia diagnóstico en sitio → FASE 4: Diagnóstico
  Future<void> startDiagnosis(String requestId) async {
    await _firestore.collection(_collection).doc(requestId).update({
      'status': 'diagnosing',
      'startedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Técnico solicita ajuste de precio tras diagnóstico → FASE 5: Ajuste
  Future<void> requestPriceAdjustment({
    required String requestId,
    required double adjustedAmount,
    required String reason,
  }) async {
    final quoteItem = QuoteHistoryItem(
      type: 'adjustment',
      amount: adjustedAmount,
      message: reason,
      createdAt: DateTime.now(),
    );

    await _firestore.collection(_collection).doc(requestId).update({
      'status': 'price_adjustment_required',
      'pricing.updatedQuote': adjustedAmount,
      'quoteHistory': FieldValue.arrayUnion([quoteItem.toMap()]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Cliente acepta ajuste de precio → FASE 5: Ejecución confirmada
  Future<void> confirmExecution(String requestId) async {
    await _firestore.collection(_collection).doc(requestId).update({
      'status': 'execution_confirmed',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Cliente rechaza la cotización
  Future<void> rejectQuoteByClient({
    required String requestId,
    String? reason,
  }) async {
    await _firestore.collection(_collection).doc(requestId).update({
      'status': 'rejected_by_client',
      'cancellation': {
        'cancelledBy': 'client',
        'reason': reason ?? 'Cotización no aceptada',
        'penaltyApplied': false,
      },
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Técnico rechaza la solicitud
  Future<void> rejectQuoteByTechnician({
    required String requestId,
    String? reason,
  }) async {
    await _firestore.collection(_collection).doc(requestId).update({
      'status': 'rejected_by_technician',
      'cancellation': {
        'cancelledBy': 'technician',
        'reason': reason ?? 'No disponible',
        'penaltyApplied': false,
      },
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Técnico inicia el servicio
  Future<void> startService(String requestId) async {
    await _firestore.collection(_collection).doc(requestId).update({
      'status': 'in_progress',
      'startedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Completar servicio y establecer monto final
  Future<void> completeService({
    required String requestId,
    required double finalAmount,
    bool minimumChargeApplied = false,
  }) async {
    final quoteItem = QuoteHistoryItem(
      type: 'final',
      amount: finalAmount,
      message: 'Monto final del servicio',
      createdAt: DateTime.now(),
    );

    await _firestore.collection(_collection).doc(requestId).update({
      'status': 'completed',
      'pricing.finalAmount': finalAmount,
      'pricing.minimumChargeApplied': minimumChargeApplied,
      'quoteHistory': FieldValue.arrayUnion([quoteItem.toMap()]),
      'completedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Cancelar solicitud con estado diferenciado según fase TEKU
  Future<void> cancelRequest({
    required String requestId,
    required String cancelledBy, // 'client' | 'technician'
    required String reason,
    bool penaltyApplied = false,
    String? currentStatus, // Estado actual para determinar tipo de cancelación
  }) async {
    // Determinar el estado de cancelación según la fase
    String cancellationStatus;
    
    if (currentStatus != null) {
      if (currentStatus == 'request_sent' || currentStatus == 'quoted') {
        // FASE 1-2: Antes de aceptación - sin penalidad
        cancellationStatus = 'cancelled_before_acceptance';
        penaltyApplied = false;
      } else if (currentStatus == 'accepted') {
        // FASE 3: Después de aceptación - puede tener penalidad
        cancellationStatus = 'cancelled_after_acceptance';
      } else if (currentStatus == 'diagnosing' || currentStatus == 'price_adjustment_required') {
        // FASE 4-5: Después de diagnóstico - con penalidad de servicio mínimo
        cancellationStatus = 'cancelled_after_diagnosis';
        penaltyApplied = true; // Siempre aplica costo mínimo
      } else {
        // Default para estados no manejados
        cancellationStatus = 'cancelled_before_acceptance';
      }
    } else {
      cancellationStatus = 'cancelled_before_acceptance';
    }

    final cancellation = CancellationInfo(
      cancelledBy: cancelledBy,
      reason: reason,
      penaltyApplied: penaltyApplied,
    );

    await _firestore.collection(_collection).doc(requestId).update({
      'status': cancellationStatus,
      'cancellation': cancellation.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Agregar foto de evidencia adicional
  Future<void> addEvidencePhoto({
    required String requestId,
    required File photoFile,
  }) async {
    try {
      final url = await _appwriteStorage.uploadEvidencePhoto(
        requestId: requestId,
        photoFile: photoFile,
      );

      await _firestore.collection(_collection).doc(requestId).update({
        'photos': FieldValue.arrayUnion([url]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error agregando foto de evidencia: $e');
      rethrow;
    }
  }

  /// Eliminar foto de evidencia
  Future<void> removeEvidencePhoto({
    required String requestId,
    required String photoUrl,
  }) async {
    try {
      await _appwriteStorage.deleteEvidencePhoto(photoUrl);

      await _firestore.collection(_collection).doc(requestId).update({
        'photos': FieldValue.arrayRemove([photoUrl]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error eliminando foto de evidencia: $e');
      rethrow;
    }
  }

  /// Obtener estadísticas del cliente
  Future<Map<String, int>> getClientStats(String clientId) async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('clientId', isEqualTo: clientId)
        .get();

    final requests = snapshot.docs
        .map((doc) => ServiceRequestModel.fromFirestore(doc))
        .toList();

    return {
      'total': requests.length,
      'request_sent': requests.where((r) => r.isRequestSent).length,
      'in_progress': requests.where((r) => r.isInProgress).length,
      'completed': requests.where((r) => r.isCompleted).length,
      'cancelled': requests.where((r) => r.isCancelled).length,
    };
  }

  /// Obtener estadísticas del técnico
  Future<Map<String, int>> getTechnicianStats(String technicianId) async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('technicianId', isEqualTo: technicianId)
        .get();

    final requests = snapshot.docs
        .map((doc) => ServiceRequestModel.fromFirestore(doc))
        .toList();

    return {
      'total': requests.length,
      'request_sent': requests.where((r) => r.isRequestSent).length,
      'accepted': requests.where((r) => r.isAccepted).length,
      'in_progress': requests.where((r) => r.isInProgress).length,
      'completed': requests.where((r) => r.isCompleted).length,
    };
  }
}
