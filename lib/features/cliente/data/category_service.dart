import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/base_firestore_service.dart';
import '../../../core/services/logging_service.dart';
import 'category_model.dart';

/// Servicio para gestionar categorías de servicio
class CategoryService extends BaseFirestoreService<ServiceCategory> {
  @override
  String get collectionName => 'categories';

  @override
  ServiceCategory fromMap(Map<String, dynamic> map, String id) {
    return ServiceCategory.fromMap(map, id);
  }

  @override
  Map<String, dynamic> toMap(ServiceCategory model) {
    return model.toMap();
  }

  /// Obtener categorías activas ordenadas
  Future<List<ServiceCategory>> getActiveCategories() async {
    try {
      LoggingService.logFirestore('QUERY', collectionName, data: {'isActive': true});

      final snapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .where('isActive', isEqualTo: true)
          .orderBy('order')
          .get();

      final categories = snapshot.docs
          .map((doc) => ServiceCategory.fromFirestore(doc))
          .toList();

      LoggingService.debug(
        'Categorías activas obtenidas: ${categories.length}',
        tag: 'CategoryService',
      );

      return categories;
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error obteniendo categorías activas',
        tag: 'CategoryService',
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Buscar técnicos por categoría (usando specialties relacionadas)
  Future<List<Map<String, dynamic>>> searchTechniciansByCategory(
    String categoryId, {
    String? district,
    int limit = 20,
  }) async {
    try {
      // 1. Obtener categoría
      final category = await getById(categoryId);
      if (category == null) {
        LoggingService.warning('Categoría no encontrada: $categoryId');
        return [];
      }

      LoggingService.logFirestore(
        'QUERY',
        'technicians',
        data: {
          'category': category.name,
          'specialties': category.relatedSpecialties,
          'district': district,
        },
      );

      // 2. Buscar técnicos con cualquiera de las especialidades relacionadas
      Query query = FirebaseFirestore.instance
          .collection('technicians')
          .where('profileCompleted', isEqualTo: true)
          .where('availabilityStatus', isEqualTo: 'available');

      // Filtrar por distrito si se proporciona
      if (district != null && district.isNotEmpty) {
        query = query.where('serviceArea.districts', arrayContains: district);
      }

      final snapshot = await query.get();

      // 3. Filtrar técnicos que tengan al menos una especialidad relacionada
      final technicians = snapshot.docs.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final techSpecialties = data['specialties'] as List<dynamic>? ?? [];

        // Verificar si el técnico tiene alguna especialidad relacionada
        return category.relatedSpecialties.any(
          (relatedSpec) => techSpecialties.contains(relatedSpec),
        );
      }).map((doc) {
        return {'id': doc.id, ...doc.data() as Map<String, dynamic>};
      }).toList();

      // 4. Ordenar por calificación
      technicians.sort((a, b) {
        final ratingA = (a['rating']?['average'] as num?)?.toDouble() ?? 0.0;
        final ratingB = (b['rating']?['average'] as num?)?.toDouble() ?? 0.0;
        return ratingB.compareTo(ratingA);
      });

      final result = technicians.take(limit).toList();

      LoggingService.debug(
        'Técnicos encontrados para categoría "${category.name}": ${result.length}',
        tag: 'CategoryService',
      );

      return result;
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error buscando técnicos por categoría',
        tag: 'CategoryService',
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Obtener categoría por nombre
  Future<ServiceCategory?> getCategoryByName(String name) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .where('name', isEqualTo: name)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;

      return ServiceCategory.fromFirestore(snapshot.docs.first);
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error obteniendo categoría por nombre',
        tag: 'CategoryService',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Inicializar categorías por defecto (para seeder)
  Future<void> initializeDefaultCategories() async {
    try {
      LoggingService.info('Inicializando categorías por defecto');

      for (final categoryData in DefaultCategories.categories) {
        final categoryMap = Map<String, dynamic>.from(categoryData);
        categoryMap['createdAt'] = FieldValue.serverTimestamp();
        categoryMap['updatedAt'] = FieldValue.serverTimestamp();

        await FirebaseFirestore.instance
            .collection(collectionName)
            .add(categoryMap);

        LoggingService.debug(
          'Categoría creada: ${categoryData['name']}',
          tag: 'CategoryService',
        );
      }

      LoggingService.info('Categorías por defecto inicializadas correctamente');
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error inicializando categorías',
        tag: 'CategoryService',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Actualizar orden de categorías
  Future<void> reorderCategories(List<String> categoryIds) async {
    try {
      final batch = FirebaseFirestore.instance.batch();

      for (int i = 0; i < categoryIds.length; i++) {
        final ref = FirebaseFirestore.instance
            .collection(collectionName)
            .doc(categoryIds[i]);

        batch.update(ref, {
          'order': i + 1,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      LoggingService.debug(
        'Orden de categorías actualizado',
        tag: 'CategoryService',
      );
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error actualizando orden de categorías',
        tag: 'CategoryService',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
