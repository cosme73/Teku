import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firebase_config.dart';
import '../../../core/services/logging_service.dart';

/// Servicio de búsqueda dinámica de técnicos
class ClientSearchService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Normalizar texto: elimina tildes y convierte a minúsculas
  String _normalizeText(String text) {
    const withAccents = 'áéíóúÁÉÍÓÚñÑüÜ';
    const withoutAccents = 'aeiouAEIOUnNuU';
    
    String normalized = text.toLowerCase();
    for (int i = 0; i < withAccents.length; i++) {
      normalized = normalized.replaceAll(withAccents[i], withoutAccents[i]);
    }
    return normalized;
  }

  /// Búsqueda dinámica de técnicos por query de texto
  /// Busca coincidencias en: specialty, description, fullName
  /// Si query está vacío, retorna TODOS los técnicos
  Future<List<Map<String, dynamic>>> searchTechnicians({
    required String query,
    String? sortBy, // 'distance', 'rating', 'price'
    bool? availableOnly,
    int limit = 50,
  }) async {
    try {
      final hasQuery = query.trim().isNotEmpty;

      LoggingService.debug(
        hasQuery ? '🔍 Buscando técnicos: "$query"' : '🔍 Obteniendo TODOS los técnicos',
        tag: 'ClientSearchService',
      );

      // Obtener TODOS los técnicos (Firebase no soporta búsqueda de texto completo)
      final snapshot = await _firestore
          .collection(FirebaseConfig.techniciansCollection)
          .where('profileCompleted', isEqualTo: true)
          .get();

      LoggingService.debug(
        '📊 Total técnicos con perfil completo: ${snapshot.docs.length}',
        tag: 'ClientSearchService',
      );

      // Combinar con datos de usuario (fullName, photoUrl)
      final technicians = await Future.wait(
        snapshot.docs.map((techDoc) async {
          final techData = techDoc.data();

          // Obtener datos del usuario
          final userDoc = await _firestore
              .collection(FirebaseConfig.usersCollection)
              .doc(techDoc.id)
              .get();

          final userData = userDoc.data() ?? {};

          return {
            'id': techDoc.id,
            'uid': techDoc.id,
            ...techData,
            'fullName': userData['fullName'] ?? 'Técnico',
            'photoUrl': userData['photoUrl'],
          };
        }),
      );

      // Si no hay query, retornar todos los técnicos (sin filtrado)
      List<Map<String, dynamic>> filteredTechnicians;
      
      if (!hasQuery) {
        LoggingService.debug(
          '📋 Retornando todos los técnicos sin filtrar',
          tag: 'ClientSearchService',
        );
        filteredTechnicians = technicians;
      } else {
        // Filtrar por coincidencias de texto (en memoria, SIN importar mayúsculas/minúsculas/tildes)
        // Busca en 3 campos: specialty[] (lista), description, fullName
        final queryNormalized = _normalizeText(query);
        
        LoggingService.debug(
          '🔎 Query normalizado: "$queryNormalized"',
          tag: 'ClientSearchService',
        );
        
        filteredTechnicians = technicians.where((tech) {
          // specialty es una LISTA de strings
          final specialtyList = (tech['specialty'] as List<dynamic>?)
                  ?.map((s) => _normalizeText(s.toString()))
                  .toList() ??
              [];
          final description = _normalizeText(tech['description'] as String? ?? '');
          final fullName = _normalizeText(tech['fullName'] as String? ?? '');

          // Log de cada técnico para debug
          if (specialtyList.isNotEmpty) {
            LoggingService.debug(
              '👤 ${tech['fullName']}: specialties=${specialtyList.join(", ")}',
              tag: 'ClientSearchService',
            );
          }

          // Buscar coincidencias parciales (ignora mayúsculas, tildes, acentos)
          final hasMatch = specialtyList.any((s) => s.contains(queryNormalized)) ||
              description.contains(queryNormalized) ||
              fullName.contains(queryNormalized);
              
          if (hasMatch) {
            LoggingService.debug(
              '✅ Match encontrado: ${tech['fullName']}',
              tag: 'ClientSearchService',
            );
          }
          
          return hasMatch;
        }).toList();
      }

      // Filtrar por disponibilidad si se especifica
      List<Map<String, dynamic>> result = filteredTechnicians;
      if (availableOnly == true) {
        result = result
            .where((tech) => tech['availabilityStatus'] == 'available')
            .toList();
      }

      // Ordenar según criterio
      _sortTechnicians(result, sortBy);

      LoggingService.debug(
        '✅ Resultados encontrados: ${result.length}',
        tag: 'ClientSearchService',
      );

      return result.take(limit).toList();
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error en búsqueda de técnicos',
        tag: 'ClientSearchService',
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Ordenar técnicos según criterio
  void _sortTechnicians(List<Map<String, dynamic>> technicians, String? sortBy) {
    switch (sortBy) {
      case 'rating':
        technicians.sort((a, b) {
          final ratingA = (a['rating']?['average'] as num?)?.toDouble() ?? 0.0;
          final ratingB = (b['rating']?['average'] as num?)?.toDouble() ?? 0.0;
          return ratingB.compareTo(ratingA); // Descendente
        });
        break;

      case 'price':
        technicians.sort((a, b) {
          final priceA = (a['pricing']?['basePrice'] as num?)?.toDouble() ?? 0.0;
          final priceB = (b['pricing']?['basePrice'] as num?)?.toDouble() ?? 0.0;
          return priceA.compareTo(priceB); // Ascendente (más baratos primero)
        });
        break;

      case 'distance':
        // TODO: Implementar cálculo de distancia real con ubicación del usuario
        LoggingService.debug(
          '⚠️ Ordenamiento por distancia no implementado',
          tag: 'ClientSearchService',
        );
        break;

      default:
        // Por defecto ordenar por rating
        technicians.sort((a, b) {
          final ratingA = (a['rating']?['average'] as num?)?.toDouble() ?? 0.0;
          final ratingB = (b['rating']?['average'] as num?)?.toDouble() ?? 0.0;
          return ratingB.compareTo(ratingA);
        });
    }
  }

  /// Obtener sugerencias recomendadas (basadas en especialidades del técnico)
  /// SIEMPRE retorna la lista fija de especialidades para selección rápida
  Future<List<String>> getSuggestions(String query) async {
    // Lista fija de especialidades (igual al onboarding del técnico)
    const List<String> specialtySuggestions = [
      'Electricidad',
      'Plomería',
      'Gasfitería',
      'Carpintería',
      'Pintura',
      'Cerrajería',
      'Aire Acondicionado',
      'Electrodomésticos',
    ];

    try {
      // SIEMPRE retorna todas las especialidades (lista fija visible)
      // No se filtran para permitir selección rápida de cualquier opción
      return specialtySuggestions;
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error obteniendo sugerencias',
        tag: 'ClientSearchService',
        error: e,
        stackTrace: stackTrace,
      );
      return specialtySuggestions;
    }
  }
}
