import 'package:latlong2/latlong.dart';
import '../../../core/services/location_service.dart';
import 'client_search_service.dart';

/// Servicio para obtener técnicos cercanos con datos de ubicación
/// Reutiliza ClientSearchService y añade cálculo de distancias
class ClientNearbyService {
  final ClientSearchService _searchService = ClientSearchService();
  final LocationService _locationService = LocationService();

  /// Obtener técnicos cercanos al usuario
  /// Retorna lista con datos del técnico + distancia calculada
  /// Reutiliza ClientSearchService y añade filtrado geográfico
  Future<List<Map<String, dynamic>>> getTechniciansNearby({
    required LatLng userLocation,
    double radiusKm = 10.0,
    String? query,
    String? sortBy,
    bool? availableOnly,
  }) async {
    try {
      // 1. Obtener técnicos usando el servicio de búsqueda
      final technicians = await _searchService.searchTechnicians(
        query: query ?? '',
        sortBy: sortBy,
        availableOnly: availableOnly,
        limit: 100,
      );

      // 2. Añadir ubicación y calcular distancia
      final List<Map<String, dynamic>> techniciansWithDistance = [];

      for (var tech in technicians) {
        // Extraer ubicación de addresses[0]
        final addresses = tech['addresses'] as List<dynamic>?;
        if (addresses == null || addresses.isEmpty) continue;

        final firstAddress = addresses[0] as Map<String, dynamic>;
        final techLat = (firstAddress['lat'] ?? 0.0).toDouble();
        final techLng = (firstAddress['lng'] ?? 0.0).toDouble();

        if (techLat == 0.0 || techLng == 0.0) continue;

        final techLocation = LatLng(techLat, techLng);

        // Calcular distancia
        final distance = _locationService.calculateDistance(
          userLocation,
          techLocation,
        );

        // Filtrar por radio
        if (distance > radiusKm) continue;

        // Añadir datos de ubicación y distancia
        techniciansWithDistance.add({
          ...tech,
          'lat': techLat,
          'lng': techLng,
          'distance': distance,
        });
      }

      // 3. Ordenar por distancia (más cercano primero)
      techniciansWithDistance.sort((a, b) {
        final distanceA = a['distance'] as double;
        final distanceB = b['distance'] as double;
        return distanceA.compareTo(distanceB);
      });

      return techniciansWithDistance;
    } catch (e) {
      print('Error en getTechniciansNearby: $e');
      return [];
    }
  }

  /// Obtener técnicos dentro de un viewport (bounds del mapa)
  /// Útil para optimizar y mostrar solo los visibles
  /// Reutiliza getTechniciansNearby y filtra por viewport
  Future<List<Map<String, dynamic>>> getTechniciansInViewport({
    required LatLng userLocation,
    required LatLng northEast,
    required LatLng southWest,
  }) async {
    try {
      // Calcular radio máximo aproximado del viewport
      final centerLat = (northEast.latitude + southWest.latitude) / 2;
      final centerLng = (northEast.longitude + southWest.longitude) / 2;
      final center = LatLng(centerLat, centerLng);
      
      final radiusKm = _locationService.calculateDistance(center, northEast);

      // Obtener técnicos cercanos
      final technicians = await getTechniciansNearby(
        userLocation: userLocation,
        radiusKm: radiusKm,
      );

      // Filtrar solo los que están dentro del viewport
      final techniciansInViewport = technicians.where((tech) {
        final lat = tech['lat'] as double;
        final lng = tech['lng'] as double;

        return lat >= southWest.latitude &&
            lat <= northEast.latitude &&
            lng >= southWest.longitude &&
            lng <= northEast.longitude;
      }).toList();

      return techniciansInViewport;
    } catch (e) {
      print('Error en getTechniciansInViewport: $e');
      return [];
    }
  }

}
