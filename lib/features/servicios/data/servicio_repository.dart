/*import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firebase_config.dart';
import 'servicio_model.dart';

/// Repositorio de servicios
/// Maneja CRUD de solicitudes de servicio
class ServicioRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==========================================
  // LECTURA DE DATOS
  // ==========================================

  /// Obtener servicio por ID
  Future<ServicioModel?> getServicioById(String servicioId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.serviciosCollection)
          .doc(servicioId)
          .get();

      if (!doc.exists) return null;
      return ServicioModel.fromFirestore(doc);
    } catch (e) {
      print('Error obteniendo servicio: $e');
      rethrow;
    }
  }

  /// Obtener servicios del cliente (Stream en tiempo real)
  Stream<List<ServicioModel>> getServiciosCliente(String clienteId) {
    return _firestore
        .collection(FirebaseConfig.serviciosCollection)
        .where('clienteId', isEqualTo: clienteId)
        .orderBy('fechaSolicitud', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ServicioModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Obtener servicios del técnico (Stream en tiempo real)
  Stream<List<ServicioModel>> getServiciosTecnico(String tecnicoId) {
    return _firestore
        .collection(FirebaseConfig.serviciosCollection)
        .where('tecnicoId', isEqualTo: tecnicoId)
        .orderBy('fechaSolicitud', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ServicioModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Obtener servicios por estado
  Future<List<ServicioModel>> getServiciosByEstado({
    required String userId,
    required String estado,
  }) async {
    try {
      // Buscar como cliente O como técnico
      final clienteQuery = await _firestore
          .collection(FirebaseConfig.serviciosCollection)
          .where('clienteId', isEqualTo: userId)
          .where('estado', isEqualTo: estado)
          .get();

      final tecnicoQuery = await _firestore
          .collection(FirebaseConfig.serviciosCollection)
          .where('tecnicoId', isEqualTo: userId)
          .where('estado', isEqualTo: estado)
          .get();

      final servicios = <ServicioModel>[];
      servicios.addAll(
        clienteQuery.docs.map((doc) => ServicioModel.fromFirestore(doc)),
      );
      servicios.addAll(
        tecnicoQuery.docs.map((doc) => ServicioModel.fromFirestore(doc)),
      );

      return servicios;
    } catch (e) {
      print('Error obteniendo servicios por estado: $e');
      rethrow;
    }
  }

  /// Obtener servicios pendientes cercanos (para técnicos)
  Stream<List<ServicioModel>> getServiciosPendientesCercanos() {
    return _firestore
        .collection(FirebaseConfig.serviciosCollection)
        .where('estado', isEqualTo: 'pendiente')
        .orderBy('fechaSolicitud', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ServicioModel.fromFirestore(doc))
          .toList();
    });
  }

  // ==========================================
  // ESCRITURA DE DATOS
  // ==========================================

  /// Crear nueva solicitud de servicio
  Future<String> createServicio(ServicioModel servicio) async {
    try {
      final docRef = await _firestore
          .collection(FirebaseConfig.serviciosCollection)
          .add(servicio.toFirestore());

      return docRef.id;
    } catch (e) {
      print('Error creando servicio: $e');
      rethrow;
    }
  }

  /// Técnico acepta el servicio
  Future<void> aceptarServicio({
    required String servicioId,
    required String tecnicoId,
  }) async {
    try {
      await _firestore
          .collection(FirebaseConfig.serviciosCollection)
          .doc(servicioId)
          .update({
        'tecnicoId': tecnicoId,
        'estado': 'aceptado',
      });
    } catch (e) {
      print('Error aceptando servicio: $e');
      rethrow;
    }
  }

  /// Cambiar estado del servicio
  Future<void> updateEstado({
    required String servicioId,
    required String nuevoEstado,
  }) async {
    try {
      final updates = <String, dynamic>{
        'estado': nuevoEstado,
      };

      // Si se completa, agregar fecha
      if (nuevoEstado == 'completado') {
        updates['fechaCompletado'] = Timestamp.now();
      }

      await _firestore
          .collection(FirebaseConfig.serviciosCollection)
          .doc(servicioId)
          .update(updates);
    } catch (e) {
      print('Error actualizando estado: $e');
      rethrow;
    }
  }

  /// Cancelar servicio
  Future<void> cancelarServicio(String servicioId) async {
    try {
      await updateEstado(
        servicioId: servicioId,
        nuevoEstado: 'cancelado',
      );
    } catch (e) {
      print('Error cancelando servicio: $e');
      rethrow;
    }
  }

  /// Agregar evidencia (fotos/videos)
  Future<void> addEvidencia({
    required String servicioId,
    required String evidenciaUrl,
  }) async {
    try {
      await _firestore
          .collection(FirebaseConfig.serviciosCollection)
          .doc(servicioId)
          .update({
        'evidenciasFotos': FieldValue.arrayUnion([evidenciaUrl]),
      });
    } catch (e) {
      print('Error agregando evidencia: $e');
      rethrow;
    }
  }
}

*/