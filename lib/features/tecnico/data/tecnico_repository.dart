/*
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firebase_config.dart';
import 'tecnico_model.dart';

/// Repositorio de técnicos
/// Maneja lectura/escritura de perfiles de técnicos
class TecnicoRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==========================================
  // LECTURA DE DATOS
  // ==========================================

  /// Obtener perfil de técnico por ID
  Future<TecnicoModel?> getTecnicoById(String tecnicoId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.tecnicosCollection)
          .doc(tecnicoId)
          .get();

      if (!doc.exists) return null;
      return TecnicoModel.fromFirestore(doc);
    } catch (e) {
      print('Error obteniendo técnico: $e');
      rethrow;
    }
  }

  /// Stream en tiempo real del técnico
  Stream<TecnicoModel?> getTecnicoStream(String tecnicoId) {
    return _firestore
        .collection(FirebaseConfig.tecnicosCollection)
        .doc(tecnicoId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return TecnicoModel.fromFirestore(doc);
    });
  }

  /// Buscar técnicos por especialidad
  Future<List<TecnicoModel>> getTecnicosByEspecialidad(
    String especialidad,
  ) async {
    try {
      final query = await _firestore
          .collection(FirebaseConfig.tecnicosCollection)
          .where('especialidad', isEqualTo: especialidad)
          .where('disponible', isEqualTo: true)
          .orderBy('calificacionPromedio', descending: true)
          .get();

      return query.docs
          .map((doc) => TecnicoModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error buscando técnicos: $e');
      rethrow;
    }
  }

  /// Buscar técnicos cercanos (requiere geoflutterfire en el futuro)
  Future<List<TecnicoModel>> getTecnicosCercanos({
    required double lat,
    required double lng,
    double radiusKm = 5.0,
  }) async {
    try {
      // Por ahora: consulta simple
      // TODO: Implementar con geoflutterfire o geohash
      final query = await _firestore
          .collection(FirebaseConfig.tecnicosCollection)
          .where('disponible', isEqualTo: true)
          .limit(20)
          .get();

      return query.docs
          .map((doc) => TecnicoModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error buscando técnicos cercanos: $e');
      rethrow;
    }
  }

  /// Obtener técnicos mejor calificados
  Future<List<TecnicoModel>> getTopTecnicos({int limit = 10}) async {
    try {
      final query = await _firestore
          .collection(FirebaseConfig.tecnicosCollection)
          .where('calificacionPromedio', isGreaterThanOrEqualTo: 4.0)
          .orderBy('calificacionPromedio', descending: true)
          .orderBy('totalTrabajos', descending: true)
          .limit(limit)
          .get();

      return query.docs
          .map((doc) => TecnicoModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error obteniendo top técnicos: $e');
      rethrow;
    }
  }

  // ==========================================
  // ESCRITURA DE DATOS
  // ==========================================

  /// Crear perfil de técnico
  Future<void> createTecnico(TecnicoModel tecnico) async {
    try {
      await _firestore
          .collection(FirebaseConfig.tecnicosCollection)
          .doc(tecnico.id)
          .set(tecnico.toFirestore());
    } catch (e) {
      print('Error creando técnico: $e');
      rethrow;
    }
  }

  /// Actualizar perfil de técnico
  Future<void> updateTecnico({
    required String tecnicoId,
    String? especialidad,
    int? anosExperiencia,
    String? descripcion,
    bool? disponible,
    GeoPoint? ubicacion,
  }) async {
    try {
      final updates = <String, dynamic>{};

      if (especialidad != null) updates['especialidad'] = especialidad;
      if (anosExperiencia != null) {
        updates['anosExperiencia'] = anosExperiencia;
      }
      if (descripcion != null) updates['descripcion'] = descripcion;
      if (disponible != null) updates['disponible'] = disponible;
      if (ubicacion != null) updates['ubicacion'] = ubicacion;

      await _firestore
          .collection(FirebaseConfig.tecnicosCollection)
          .doc(tecnicoId)
          .update(updates);
    } catch (e) {
      print('Error actualizando técnico: $e');
      rethrow;
    }
  }

  /// Agregar foto al portafolio
  Future<void> addFotoPortafolio({
    required String tecnicoId,
    required String fotoUrl,
  }) async {
    try {
      await _firestore
          .collection(FirebaseConfig.tecnicosCollection)
          .doc(tecnicoId)
          .update({
        'fotosPortafolio': FieldValue.arrayUnion([fotoUrl]),
      });
    } catch (e) {
      print('Error agregando foto: $e');
      rethrow;
    }
  }

  /// Eliminar foto del portafolio
  Future<void> removeFotoPortafolio({
    required String tecnicoId,
    required String fotoUrl,
  }) async {
    try {
      await _firestore
          .collection(FirebaseConfig.tecnicosCollection)
          .doc(tecnicoId)
          .update({
        'fotosPortafolio': FieldValue.arrayRemove([fotoUrl]),
      });
    } catch (e) {
      print('Error eliminando foto: $e');
      rethrow;
    }
  }

  /// Cambiar disponibilidad (Agenda "Un Toque")
  Future<void> toggleDisponibilidad(String tecnicoId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.tecnicosCollection)
          .doc(tecnicoId)
          .get();

      final disponible = doc.data()?['disponible'] ?? true;

      await _firestore
          .collection(FirebaseConfig.tecnicosCollection)
          .doc(tecnicoId)
          .update({'disponible': !disponible});
    } catch (e) {
      print('Error cambiando disponibilidad: $e');
      rethrow;
    }
  }

  /// Actualizar calificación promedio
  Future<void> updateCalificacion({
    required String tecnicoId,
    required double nuevaCalificacion,
  }) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.tecnicosCollection)
          .doc(tecnicoId)
          .get();

      final data = doc.data();
      final totalTrabajos = (data?['totalTrabajos'] ?? 0) + 1;
      final calificacionActual = (data?['calificacionPromedio'] ?? 0.0);

      // Calcular nuevo promedio
      final nuevoPromedio =
          ((calificacionActual * (totalTrabajos - 1)) + nuevaCalificacion) /
              totalTrabajos;

      await _firestore
          .collection(FirebaseConfig.tecnicosCollection)
          .doc(tecnicoId)
          .update({
        'calificacionPromedio': nuevoPromedio,
        'totalTrabajos': totalTrabajos,
      });
    } catch (e) {
      print('Error actualizando calificación: $e');
      rethrow;
    }
  }
}

*/