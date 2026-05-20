import 'package:cloud_firestore/cloud_firestore.dart';

/// Servicio base para operaciones CRUD reutilizables en Firestore
/// Implementa el patrón Repository con genéricos
abstract class BaseFirestoreService<T> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Nombre de la colección en Firestore
  String get collectionName;

  /// Convertir Map a modelo
  T fromMap(Map<String, dynamic> map, String id);

  /// Convertir modelo a Map
  Map<String, dynamic> toMap(T model);

  /// Referencia a la colección
  CollectionReference get _collection =>
      _firestore.collection(collectionName);

  /// Obtener por ID
  Future<T?> getById(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      if (!doc.exists) return null;
      return fromMap(doc.data() as Map<String, dynamic>, doc.id);
    } catch (e) {
      throw _handleError('getById', e);
    }
  }

  /// Obtener todos
  Future<List<T>> getAll({int? limit}) async {
    try {
      Query query = _collection;
      if (limit != null) {
        query = query.limit(limit);
      }
      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw _handleError('getAll', e);
    }
  }

  /// Obtener con filtro
  Future<List<T>> getWhere({
    required String field,
    required dynamic isEqualTo,
    int? limit,
  }) async {
    try {
      Query query = _collection.where(field, isEqualTo: isEqualTo);
      if (limit != null) {
        query = query.limit(limit);
      }
      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw _handleError('getWhere', e);
    }
  }

  /// Crear documento
  Future<String> create(T model, {String? id}) async {
    try {
      final data = toMap(model);
      data['createdAt'] = FieldValue.serverTimestamp();
      data['updatedAt'] = FieldValue.serverTimestamp();

      if (id != null) {
        await _collection.doc(id).set(data);
        return id;
      } else {
        final docRef = await _collection.add(data);
        return docRef.id;
      }
    } catch (e) {
      throw _handleError('create', e);
    }
  }

  /// Actualizar documento
  Future<void> update(String id, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _collection.doc(id).update(data);
    } catch (e) {
      throw _handleError('update', e);
    }
  }

  /// Actualizar campos específicos
  Future<void> updateFields(String id, Map<String, dynamic> fields) async {
    try {
      fields['updatedAt'] = FieldValue.serverTimestamp();
      await _collection.doc(id).update(fields);
    } catch (e) {
      throw _handleError('updateFields', e);
    }
  }

  /// Eliminar documento
  Future<void> delete(String id) async {
    try {
      await _collection.doc(id).delete();
    } catch (e) {
      throw _handleError('delete', e);
    }
  }

  /// Verificar si existe
  Future<bool> exists(String id) async {
    try {
      final doc = await _collection.doc(id).get();
      return doc.exists;
    } catch (e) {
      throw _handleError('exists', e);
    }
  }

  /// Escuchar cambios en un documento
  Stream<T?> watchById(String id) {
    return _collection.doc(id).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return fromMap(snapshot.data() as Map<String, dynamic>, snapshot.id);
    });
  }

  /// Escuchar cambios en la colección
  Stream<List<T>> watchAll({int? limit}) {
    Query query = _collection;
    if (limit != null) {
      query = query.limit(limit);
    }
    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  /// Manejo de errores centralizado
  Exception _handleError(String operation, dynamic error) {
    final message = 'Error en $operation de $collectionName: ${error.toString()}';
    print(message);
    return Exception(message);
  }

  /// Batch operations
  Future<void> batchUpdate(List<MapEntry<String, Map<String, dynamic>>> updates) async {
    try {
      final batch = _firestore.batch();
      for (final entry in updates) {
        final ref = _collection.doc(entry.key);
        final data = entry.value;
        data['updatedAt'] = FieldValue.serverTimestamp();
        batch.update(ref, data);
      }
      await batch.commit();
    } catch (e) {
      throw _handleError('batchUpdate', e);
    }
  }

  /// Transacciones
  Future<T> runTransaction<T>(
    Future<T> Function(Transaction transaction) updateFunction,
  ) async {
    try {
      return await _firestore.runTransaction(updateFunction);
    } catch (e) {
      throw _handleError('runTransaction', e);
    }
  }
}
