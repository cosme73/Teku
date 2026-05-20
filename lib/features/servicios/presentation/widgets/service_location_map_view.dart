import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/location_service.dart';
import '../../../cliente/widgets/pulsing_location_marker.dart';

/// Vista de mapa para mostrar ubicación de un servicio específico
/// Estilo similar al mapa de búsqueda de técnicos
class ServiceLocationMapView extends StatefulWidget {
  final double destinationLat;
  final double destinationLng;
  final String destinationAddress;
  final String? serviceTitle;

  const ServiceLocationMapView({
    super.key,
    required this.destinationLat,
    required this.destinationLng,
    required this.destinationAddress,
    this.serviceTitle,
  });

  @override
  State<ServiceLocationMapView> createState() => _ServiceLocationMapViewState();
}

class _ServiceLocationMapViewState extends State<ServiceLocationMapView> {
  final MapController _mapController = MapController();
  final LocationService _locationService = LocationService();
  
  LatLng? _userCurrentLocation; // Ubicación GPS actual del usuario
  bool _isLoadingLocation = false;
  bool _hasLocationPermission = false;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    try {
      // Intentar obtener ubicación actual del usuario
      final currentPos = await _locationService.getCurrentPosition();
      if (currentPos != null && mounted) {
        setState(() {
          _userCurrentLocation = currentPos;
          _hasLocationPermission = true;
        });
      }
    } catch (e) {
      print('⚠️ No se pudo obtener ubicación actual: $e');
      // No es crítico, el mapa funciona sin ubicación del usuario
    }
  }

  Future<void> _openGoogleMapsNavigation() async {
    try {
      final destination = LatLng(widget.destinationLat, widget.destinationLng);
      
      // Si tenemos ubicación actual, armar ruta
      String googleMapsUrl;
      if (_userCurrentLocation != null) {
        googleMapsUrl = 
          'https://www.google.com/maps/dir/?api=1'
          '&origin=${_userCurrentLocation!.latitude},${_userCurrentLocation!.longitude}'
          '&destination=${destination.latitude},${destination.longitude}'
          '&travelmode=driving';
      } else {
        // Solo mostrar el destino
        googleMapsUrl = 
          'https://www.google.com/maps/search/?api=1'
          '&query=${destination.latitude},${destination.longitude}';
      }

      final uri = Uri.parse(googleMapsUrl);
      
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se pudo abrir Google Maps'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error abriendo Google Maps: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _centerOnUserLocation() async {
    setState(() => _isLoadingLocation = true);

    try {
      final location = await _locationService.getCurrentPosition();
      
      if (location != null) {
        setState(() {
          _userCurrentLocation = location;
          _hasLocationPermission = true;
        });
        _mapController.move(location, 15.0);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('📍 Tu ubicación actual'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se pudo obtener tu ubicación'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error obteniendo ubicación: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final destination = LatLng(widget.destinationLat, widget.destinationLng);
    
    return Scaffold(
      body: Stack(
        children: [
          // Mapa base
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: destination,
              initialZoom: 15.0,
              minZoom: 10.0,
              maxZoom: 18.0,
            ),
            children: [
              // Tiles de CartoDB (mismo estilo)
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.teku.app',
              ),
              
              // Marcadores
              MarkerLayer(
                markers: _buildMarkers(destination),
              ),
            ],
          ),

          // Botón de regreso
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppTheme.primaryColor),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // Información del servicio (card flotante)
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 72,
            right: 16,
            child: _buildServiceInfoCard(),
          ),

          // Botones flotantes (abajo derecha)
          Positioned(
            bottom: 40,
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Botón: Abrir en Google Maps
                FloatingActionButton.extended(
                  heroTag: 'navigate',
                  backgroundColor: AppTheme.primaryColor,
                  onPressed: _openGoogleMapsNavigation,
                  icon: const Icon(Icons.directions, color: Colors.white),
                  label: const Text(
                    'Cómo llegar',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Botón: Mi ubicación
                FloatingActionButton(
                  mini: true,
                  heroTag: 'my_location',
                  backgroundColor: Colors.white,
                  onPressed: _isLoadingLocation ? null : _centerOnUserLocation,
                  child: _isLoadingLocation
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.primaryColor,
                          ),
                        )
                      : Icon(
                          Icons.my_location,
                          color: AppTheme.primaryColor,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.serviceTitle != null) ...[
            Text(
              widget.serviceTitle!,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              const Icon(
                Icons.location_on,
                color: Colors.red,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.destinationAddress,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Marker> _buildMarkers(LatLng destination) {
    final List<Marker> markers = [];

    // Marcador: Destino del servicio (rojo)
    markers.add(
      Marker(
        width: 48,
        height: 48,
        point: destination,
        child: const Icon(
          Icons.location_on,
          color: Colors.red,
          size: 48,
        ),
      ),
    );

    // Marcador: Ubicación actual del usuario (azul pulsante)
    if (_userCurrentLocation != null) {
      markers.add(
        Marker(
          width: 64,
          height: 64,
          point: _userCurrentLocation!,
          child: const PulsingLocationMarker(),
        ),
      );
    }

    return markers;
  }
}
