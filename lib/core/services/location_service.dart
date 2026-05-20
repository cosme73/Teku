import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';

/// Servicio centralizado para manejar geolocalización y geocoding
/// Proporciona métodos para obtener ubicación GPS y convertir entre coordenadas y direcciones
class LocationService {
  /// Verificar si los servicios de ubicación están habilitados
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Verificar permisos de ubicación
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Solicitar permisos de ubicación
  Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  /// Obtener ubicación actual del dispositivo
  /// Retorna LatLng o null si no se puede obtener
  Future<LatLng?> getCurrentPosition() async {
    try {
      // Verificar si el servicio está habilitado
      bool serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Los servicios de ubicación están deshabilitados');
      }

      // Verificar permisos
      LocationPermission permission = await checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Permisos de ubicación denegados');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Permisos de ubicación denegados permanentemente');
      }

      // Obtener posición
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      print('Error obteniendo ubicación: $e');
      return null;
    }
  }

  /// Convertir coordenadas a dirección (Geocoding reverso)
  /// Retorna la dirección en formato String
  Future<String?> getAddressFromCoordinates(LatLng coordinates) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        coordinates.latitude,
        coordinates.longitude,
      );

      if (placemarks.isEmpty) return null;

      Placemark place = placemarks.first;
      
      // Construir dirección completa
      List<String> addressParts = [];
      
      if (place.street != null && place.street!.isNotEmpty) {
        addressParts.add(place.street!);
      }
      if (place.subLocality != null && place.subLocality!.isNotEmpty) {
        addressParts.add(place.subLocality!);
      }
      if (place.locality != null && place.locality!.isNotEmpty) {
        addressParts.add(place.locality!);
      }

      return addressParts.join(', ');
    } catch (e) {
      print('Error en geocoding reverso: $e');
      return 'Lat: ${coordinates.latitude.toStringAsFixed(4)}, Lng: ${coordinates.longitude.toStringAsFixed(4)}';
    }
  }

  /// Obtener solo el distrito desde coordenadas
  Future<String?> getDistrictFromCoordinates(LatLng coordinates) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        coordinates.latitude,
        coordinates.longitude,
      );

      if (placemarks.isEmpty) return null;

      Placemark place = placemarks.first;
      
      // En Perú, el distrito generalmente está en subLocality o locality
      return place.subLocality ?? place.locality;
    } catch (e) {
      print('Error obteniendo distrito: $e');
      return null;
    }
  }

  /// Convertir dirección a coordenadas (Geocoding)
  /// Retorna LatLng o null si no se encuentra
  Future<LatLng?> getCoordinatesFromAddress(String address) async {
    try {
      List<Location> locations = await locationFromAddress(address);

      if (locations.isEmpty) return null;

      Location location = locations.first;
      return LatLng(location.latitude, location.longitude);
    } catch (e) {
      print('Error en geocoding: $e');
      return null;
    }
  }

  /// Calcular distancia entre dos puntos en kilómetros
  double calculateDistance(LatLng from, LatLng to) {
    return Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    ) / 1000; // Convertir de metros a kilómetros
  }

  /// Verificar si una ubicación está dentro del radio de servicio
  bool isWithinServiceRadius(LatLng userLocation, LatLng technicianLocation, double radiusKm) {
    double distance = calculateDistance(userLocation, technicianLocation);
    return distance <= radiusKm;
  }

  /// Obtener coordenadas predeterminadas de Lima, Perú
  /// Útil como fallback cuando no se puede obtener la ubicación
  LatLng getDefaultLocation() {
    return const LatLng(-12.0464, -77.0428); // Plaza Mayor, Lima
  }

  /// Formatear distancia para mostrar en UI
  String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).toStringAsFixed(0)} m';
    } else {
      return '${distanceKm.toStringAsFixed(1)} km';
    }
  }
}
