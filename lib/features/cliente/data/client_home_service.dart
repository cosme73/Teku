import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firebase_config.dart';
import '../../../core/services/logging_service.dart';

/// Servicio para obtener datos dinámicos del home del cliente
/// Implementa operaciones específicas para la pantalla principal
class ClientHomeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Normaliza texto para búsqueda: lowercase y sin acentos/caracteres especiales
  static String _normalizeText(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[áàäâ]'), 'a')
        .replaceAll(RegExp(r'[éèëê]'), 'e')
        .replaceAll(RegExp(r'[íìïî]'), 'i')
        .replaceAll(RegExp(r'[óòöô]'), 'o')
        .replaceAll(RegExp(r'[úùüû]'), 'u')
        .replaceAll(RegExp(r'[ñ]'), 'n')
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .trim();
  }

  /// Verifica si un texto contiene alguna de las palabras clave (búsqueda flexible)
  static bool _containsKeywords(String text, List<String> keywords) {
    final normalizedText = _normalizeText(text);
    return keywords.any((keyword) {
      final normalizedKeyword = _normalizeText(keyword);
      return normalizedText.contains(normalizedKeyword);
    });
  }

  /// Obtener técnicos recomendados
  /// ⚠️ TEMPORALMENTE SIN FILTRO DE DISTRITO - Muestra todos los disponibles
  Future<List<Map<String, dynamic>>> getRecommendedTechnicians({
    String? district,
    int limit = 10,
  }) async {
    try {
      LoggingService.logFirestore(
        'QUERY',
        FirebaseConfig.techniciansCollection,
        data: {'distrito_deshabilitado': district, 'limit': limit},
      );

      // 🔍 DEBUG: Primero obtenemos TODOS los técnicos para ver qué hay
      final allSnapshot = await _firestore
          .collection(FirebaseConfig.techniciansCollection)
          .get();

      LoggingService.debug(
        '🔍 TOTAL técnicos en Firebase: ${allSnapshot.docs.length}',
        tag: 'ClientHomeService',
      );

      // ⚠️ TEMPORAL: SIN FILTROS - Mostrar todos los técnicos
      final snapshot = await _firestore
          .collection(FirebaseConfig.techniciansCollection)
          .get();

      // 🔄 Enriquecer datos: Combinar technicians + users
      final technicians = await Future.wait(
        snapshot.docs.map((techDoc) async {
          final techData = techDoc.data();
          
          // Obtener datos del usuario (fullName, photoUrl)
          final userDoc = await _firestore
              .collection(FirebaseConfig.usersCollection)
              .doc(techDoc.id)
              .get();
          
          final userData = userDoc.data() ?? {};
          
          // Normalizar specialty a lista (compatibilidad con datos viejos)
          final rawSpecialty = techData['specialty'];
          final List<String> normalizedSpecialty;
          if (rawSpecialty is List) {
            normalizedSpecialty = (rawSpecialty as List<dynamic>).map((e) => e.toString()).toList();
          } else if (rawSpecialty is String) {
            normalizedSpecialty = [rawSpecialty];
          } else {
            normalizedSpecialty = ['General'];
          }
          
          // Combinar ambos documentos
          return {
            'id': techDoc.id,
            'uid': techDoc.id,
            ...techData,
            'specialty': normalizedSpecialty,
            'fullName': userData['fullName'] ?? 'Técnico sin nombre',
            'photoUrl': userData['photoUrl'],
          };
        }),
      );

      // Ordenar por calificación en memoria
      technicians.sort((a, b) {
        final ratingA = (a['rating']?['average'] as num?)?.toDouble() ?? 0.0;
        final ratingB = (b['rating']?['average'] as num?)?.toDouble() ?? 0.0;
        return ratingB.compareTo(ratingA);
      });

      final result = technicians.take(limit).toList();
      
      LoggingService.debug(
        '✅ Técnicos retornados con datos de usuario (top ${limit}): ${result.length}',
        tag: 'ClientHomeService',
      );

      return result;
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error obteniendo técnicos recomendados',
        tag: 'ClientHomeService',
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Obtener técnicos por especialidad (soporta múltiples especialidades)
  /// ⚠️ TEMPORALMENTE SIN FILTRO DE DISTRITO
  Future<List<Map<String, dynamic>>> getTechniciansBySpecialty({
    required String specialty,
    String? district,
    int limit = 20,
  }) async {
    try {
      LoggingService.logFirestore(
        'QUERY',
        FirebaseConfig.techniciansCollection,
        data: {'specialty': specialty, 'distrito_deshabilitado': district},
      );

      // ⚠️ TEMPORAL: Sin filtro de distrito
      final snapshot = await _firestore
          .collection(FirebaseConfig.techniciansCollection)
          .where('specialty', arrayContains: specialty)
          .where('profileCompleted', isEqualTo: true)
          .where('availabilityStatus', isEqualTo: 'available')
          .get();

      /* CÓDIGO ORIGINAL (comentado):
      if (district != null && district.isNotEmpty) {
        query = query.where('serviceArea.districts', arrayContains: district);
      }
      query = query.orderBy('rating.average', descending: true).limit(limit);
      final snapshot = await query.get();
      */
      // Ordenar en memoria por calificación
      final technicians = snapshot.docs
          .map((doc) {
            final data = doc.data();
            
            // Normalizar specialty a lista (compatibilidad con datos viejos)
            final rawSpecialty = data['specialty'];
            final List<String> normalizedSpecialty;
            if (rawSpecialty is List) {
              normalizedSpecialty = (rawSpecialty as List<dynamic>).map((e) => e.toString()).toList();
            } else if (rawSpecialty is String) {
              normalizedSpecialty = [rawSpecialty];
            } else {
              normalizedSpecialty = ['General'];
            }
            
            return {
              'id': doc.id,
              ...data,
              'specialty': normalizedSpecialty,
            };
          })
          .toList();

      technicians.sort((a, b) {
        final ratingA = (a['rating']?['average'] as num?)?.toDouble() ?? 0.0;
        final ratingB = (b['rating']?['average'] as num?)?.toDouble() ?? 0.0;
        return ratingB.compareTo(ratingA);
      });

      final result = technicians.take(limit).toList();

      LoggingService.debug(
        'Técnicos por especialidad "$specialty": ${result.length}',
        tag: 'ClientHomeService',
      );

      return result;
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error obteniendo técnicos por especialidad',
        tag: 'ClientHomeService',
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Obtener técnicos por categoría (nueva función que busca por múltiples especialidades)
  Future<List<Map<String, dynamic>>> getTechniciansByCategory({
    required List<String> relatedSpecialties,
    String? district,
    int limit = 20,
  }) async {
    try {
      LoggingService.debug(
        '🔍 Buscando técnicos con especialidades: $relatedSpecialties',
        tag: 'ClientHomeService',
      );

      // ⚠️ TEMPORAL: Sin filtro de distrito
      final snapshot = await _firestore
          .collection(FirebaseConfig.techniciansCollection)
          .where('profileCompleted', isEqualTo: true)
          .where('availabilityStatus', isEqualTo: 'available')
          .get();

      LoggingService.debug(
        '📊 Total técnicos disponibles con perfil completo: ${snapshot.docs.length}',
        tag: 'ClientHomeService',
      );

      /* CÓDIGO ORIGINAL (comentado):
      if (district != null && district.isNotEmpty) {
        query = query.where('serviceArea.districts', arrayContains: district);
      }
      */

      // Filtrar técnicos que tengan especialidad relacionada o palabras clave en description
      final technicians = snapshot.docs.where((doc) {
        final data = doc.data();
        final techSpecialty = (data['specialty'] as List<dynamic>?) ?? [];
        final description = (data['description'] as String?) ?? '';

        // DEBUG: Log para ver qué tiene cada técnico
        LoggingService.debug(
          '👤 Técnico ${doc.id}: specialty=$techSpecialty, description="${description.substring(0, description.length > 50 ? 50 : description.length)}..."',
          tag: 'ClientHomeService',
        );

        // Buscar coincidencia exacta en specialty array
        final hasExactMatch = relatedSpecialties.any(
          (relatedSpec) => techSpecialty.contains(relatedSpec),
        );

        // Buscar palabras clave en specialty y description (búsqueda flexible)
        final hasKeywordMatch = _containsKeywords(
          '${techSpecialty.join(' ')} $description',
          relatedSpecialties,
        );

        if (hasExactMatch || hasKeywordMatch) {
          LoggingService.debug(
            '✅ Match encontrado para ${doc.id}: exactMatch=$hasExactMatch, keywordMatch=$hasKeywordMatch',
            tag: 'ClientHomeService',
          );
        }

        return hasExactMatch || hasKeywordMatch;
      }).map((doc) {
        final data = doc.data();
        
        // Normalizar specialty a lista (compatibilidad con datos viejos)
        final rawSpecialty = data['specialty'];
        final List<String> normalizedSpecialty;
        if (rawSpecialty is List) {
          normalizedSpecialty = (rawSpecialty as List<dynamic>).map((e) => e.toString()).toList();
        } else if (rawSpecialty is String) {
          normalizedSpecialty = [rawSpecialty];
        } else {
          normalizedSpecialty = ['General'];
        }
        
        return {
          'id': doc.id,
          ...data,
          'specialty': normalizedSpecialty,
        };
      }).toList();

      // Ordenar por calificación
      technicians.sort((a, b) {
        final ratingA = (a['rating']?['average'] as num?)?.toDouble() ?? 0.0;
        final ratingB = (b['rating']?['average'] as num?)?.toDouble() ?? 0.0;
        return ratingB.compareTo(ratingA);
      });

      final result = technicians.take(limit).toList();

      LoggingService.debug(
        '✅ Técnicos encontrados por categoría: ${result.length} (de ${technicians.length} totales filtrados)',
        tag: 'ClientHomeService',
      );

      return result;
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error obteniendo técnicos por categoría',
        tag: 'ClientHomeService',
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Devuelve un mapa con el conteo de técnicos disponibles por categoría.
  /// `specialtiesByCategory` debe ser un map donde la clave es el id/nombre
  /// de la categoría y el valor es una lista de mapas con `value` y `label`.
  Future<Map<String, int>> getAvailableTechniciansCountByCategory(
    Map<String, List<Map<String, String>>> specialtiesByCategory,
  ) async {
    final Map<String, int> counts = {};

    for (final category in specialtiesByCategory.keys) {
      final related = specialtiesByCategory[category]!
          .map((s) => s['value'] ?? '')
          .where((v) => v.isNotEmpty)
          .toList();

      if (related.isEmpty) {
        counts[category] = 0;
        continue;
      }

      try {
        // Reutiliza la función existente que ya filtra por availabilityStatus == 'available'
        final technicians = await getTechniciansByCategory(
          relatedSpecialties: related,
          limit: 1000,
        );
        counts[category] = technicians.length;
      } catch (e) {
        LoggingService.error('Error contando técnicos para categoría $category',
            tag: 'ClientHomeService', error: e);
        counts[category] = 0;
      }
    }

    return counts;
  }

  /// Obtener solicitudes activas del cliente
  Future<int> getActiveRequestsCount(String clientId) async {
    try {
      final snapshot = await _firestore
          .collection('service_requests')
          .where('clientId', isEqualTo: clientId)
          .where('status', whereIn: ['pending', 'accepted', 'in_progress'])
          .get();
      
      return snapshot.docs.length;
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error obteniendo solicitudes activas',
        tag: 'ClientHomeService',
        error: e,
        stackTrace: stackTrace,
      );
      return 0;
    }
  }

  /// Obtener notificaciones no leídas
  Future<int> getUnreadNotificationsCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('read', isEqualTo: false)
          .get();
      
      return snapshot.docs.length;
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error obteniendo notificaciones',
        tag: 'ClientHomeService',
        error: e,
        stackTrace: stackTrace,
      );
      return 0;
    }
  }

  /// Obtener chats con mensajes no leídos
  Future<int> getUnreadChatsCount(String userId) async {
    try {
      // Query simplificada para evitar índice compuesto
      final snapshot = await _firestore
          .collection('chats')
          .where('participants', arrayContains: userId)
          .get();
      
      // Filtrar en memoria los chats con mensajes no leídos
      final unreadChats = snapshot.docs.where((doc) {
        final data = doc.data();
        final unreadCount = data['${userId}_unreadCount'] as int? ?? 0;
        return unreadCount > 0;
      }).toList();
      
      return unreadChats.length;
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error obteniendo chats no leídos',
        tag: 'ClientHomeService',
        error: e,
        stackTrace: stackTrace,
      );
      return 0;
    }
  }

  /// Obtener banners promocionales activos
  Future<List<Map<String, dynamic>>> getActivePromoBanners() async {
    try {
      // Query simplificada para evitar índice compuesto
      final snapshot = await _firestore
          .collection('ads')
          .where('isActive', isEqualTo: true)
          .where('targetAudience', whereIn: ['all', 'clients'])
          .get();
      
      // Ordenar por prioridad en memoria y limitar a 5
      final banners = snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
      
      banners.sort((a, b) {
        final priorityA = a['priority'] as int? ?? 0;
        final priorityB = b['priority'] as int? ?? 0;
        return priorityB.compareTo(priorityA); // Descendente
      });
      
      return banners.take(5).toList();
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error obteniendo banners',
        tag: 'ClientHomeService',
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Obtener categorías de servicios activas desde Firebase
  Future<List<Map<String, dynamic>>> getServiceCategories() async {
    try {
      LoggingService.logFirestore('QUERY', 'categories');

      final snapshot = await _firestore
          .collection('categories') // ⭐ Colección correcta
          .where('isActive', isEqualTo: true)
          .orderBy('order')
          .get();
      
      final categories = snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();

      LoggingService.debug(
        'Categorías cargadas desde Firebase: ${categories.length}',
        tag: 'ClientHomeService',
      );

      return categories;
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error obteniendo categorías',
        tag: 'ClientHomeService',
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Obtener distrito preferido del cliente (desde su dirección por defecto)
  Future<String?> getClientPreferredDistrict(String clientId) async {
    try {
      final clientDoc = await _firestore
          .collection(FirebaseConfig.clientsCollection)
          .doc(clientId)
          .get();
      
      if (!clientDoc.exists) return null;
      
      final data = clientDoc.data();
      final addresses = data?['addresses'] as List?;
      
      if (addresses == null || addresses.isEmpty) return null;
      
      // Buscar dirección por defecto
      final defaultAddress = addresses.firstWhere(
        (addr) => addr['isDefault'] == true,
        orElse: () => addresses.first,
      );
      
      return defaultAddress['district'] as String?;
    } catch (e, stackTrace) {
      LoggingService.error(
        'Error obteniendo distrito del cliente',
        tag: 'ClientHomeService',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}
