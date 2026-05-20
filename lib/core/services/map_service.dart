import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';

/// Servicio para manejar navegación con mapas
class MapService {
  /// Abrir navegación en Google Maps desde ubicación actual hasta destino
  /// Muestra la ruta como Uber/Waze
  static Future<void> openNavigationToAddress({
    required double destinationLat,
    required double destinationLng,
    required String destinationAddress,
  }) async {
    try {
      // 1. Obtener ubicación actual del usuario
      Position? currentPosition;
      try {
        currentPosition = await _getCurrentLocation();
      } catch (e) {
        print('⚠️ No se pudo obtener ubicación actual: $e');
        // Si no se puede obtener la ubicación, abrir mapa centrado en destino
        await _openMapWithoutOrigin(destinationLat, destinationLng, destinationAddress);
        return;
      }

      if (currentPosition == null) {
        print('⚠️ Ubicación actual es null');
        await _openMapWithoutOrigin(destinationLat, destinationLng, destinationAddress);
        return;
      }

      // 2. Construir URL de Google Maps con origen y destino
      final originLat = currentPosition.latitude;
      final originLng = currentPosition.longitude;

      // URL para navegación con ruta (modo direcciones)
      final googleMapsUrl = Uri.parse(
        'https://www.google.com/maps/dir/?api=1'
        '&origin=$originLat,$originLng'
        '&destination=$destinationLat,$destinationLng'
        '&travelmode=driving'
      );

      print('🗺️ Abriendo Google Maps con ruta:');
      print('   Origen: $originLat, $originLng');
      print('   Destino: $destinationLat, $destinationLng');
      print('   URL: $googleMapsUrl');

      // 3. Intentar abrir en la app de Google Maps
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(
          googleMapsUrl,
          mode: LaunchMode.externalApplication, // Abre en app externa
        );
      } else {
        throw Exception('No se puede abrir Google Maps');
      }
    } catch (e) {
      print('❌ Error al abrir navegación: $e');
      throw Exception('No se pudo abrir el mapa: $e');
    }
  }

  /// Abrir mapa centrado en destino (sin ruta)
  static Future<void> _openMapWithoutOrigin(
    double lat,
    double lng,
    String address,
  ) async {
    // URL simple para ver ubicación (sin navegación)
    final googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng'
    );

    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(
        googleMapsUrl,
        mode: LaunchMode.externalApplication,
      );
    } else {
      throw Exception('No se puede abrir Google Maps');
    }
  }

  /// Obtener ubicación actual del usuario
  static Future<Position?> _getCurrentLocation() async {
    try {
      // 1. Verificar si el servicio de ubicación está habilitado
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('⚠️ Servicio de ubicación deshabilitado');
        // Solicitar habilitar
        await Geolocator.openLocationSettings();
        return null;
      }

      // 2. Verificar permisos
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('⚠️ Permisos de ubicación denegados');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('⚠️ Permisos de ubicación denegados permanentemente');
        await Geolocator.openAppSettings();
        return null;
      }

      // 3. Obtener posición actual
      print('📍 Obteniendo ubicación actual...');
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      print('✅ Ubicación obtenida: ${position.latitude}, ${position.longitude}');
      return position;
    } catch (e) {
      print('❌ Error al obtener ubicación: $e');
      return null;
    }
  }

  /// Calcular distancia entre dos puntos (en metros)
  static double calculateDistance({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
  }

  /// Formatear distancia para mostrar (km o m)
  static String formatDistance(double distanceInMeters) {
    if (distanceInMeters >= 1000) {
      final km = distanceInMeters / 1000;
      return '${km.toStringAsFixed(1)} km';
    } else {
      return '${distanceInMeters.toStringAsFixed(0)} m';
    }
  }
}
