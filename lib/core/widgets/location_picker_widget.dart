import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../theme/app_theme.dart';
import '../services/location_service.dart';

/// Widget reutilizable para seleccionar ubicación en mapa
/// Estilo simple tipo Uber con pin central
class LocationPickerWidget extends StatefulWidget {
  final LatLng? initialLocation; // Ubicación inicial (si existe)
  final Function(LatLng, String) onLocationSelected; // Callback con coordenadas y dirección
  final double initialZoom;

  const LocationPickerWidget({
    super.key,
    this.initialLocation,
    required this.onLocationSelected,
    this.initialZoom = 15.0,
  });

  @override
  State<LocationPickerWidget> createState() => _LocationPickerWidgetState();
}

class _LocationPickerWidgetState extends State<LocationPickerWidget> {
  late MapController _mapController;
  LatLng _currentCenter = const LatLng(-12.1391, -76.9944); // Surco, Lima por defecto
  bool _isMoving = false;
  String _currentAddress = 'Surco, Lima';
  bool _isLoadingMap = true;
  bool _permissionRequested = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    if (widget.initialLocation != null) {
      _currentCenter = widget.initialLocation!;
    }
    _initializeLocation();
  }
  
  Future<void> _initializeLocation() async {
    if (widget.initialLocation != null) {
      _updateAddress(_currentCenter);
      setState(() => _isLoadingMap = false);
      return;
    }
    
    // Pedir permisos de ubicación al iniciar (opcional)
    if (!_permissionRequested) {
      _permissionRequested = true;
      
      try {
        final locationService = LocationService();
        final permission = await locationService.checkPermission();
        
        // Si no tiene permisos, solicitar
        if (permission == LocationPermission.denied) {
          final newPermission = await locationService.requestPermission();
          
          if (newPermission == LocationPermission.whileInUse || 
              newPermission == LocationPermission.always) {
            // Obtener ubicación actual
            final location = await locationService.getCurrentPosition();
            if (location != null && mounted) {
              setState(() {
                _currentCenter = location;
              });
              _mapController.move(location, 15.0);
            }
          } else {
            // ✅ Si rechaza, usar ubicación default en Surco (no bloquear)
            if (mounted) {
              setState(() {
                _currentCenter = const LatLng(-12.1391, -76.9944); // Surco
              });
            }
          }
        } else if (permission == LocationPermission.whileInUse || 
                   permission == LocationPermission.always) {
          // Ya tiene permisos, obtener ubicación
          final location = await locationService.getCurrentPosition();
          if (location != null && mounted) {
            setState(() {
              _currentCenter = location;
            });
            _mapController.move(location, 15.0);
          }
        } else {
          // ✅ Permisos denegados permanentemente → usar Surco default
          if (mounted) {
            setState(() {
              _currentCenter = const LatLng(-12.1391, -76.9944); // Surco
            });
          }
        }
      } catch (e) {
        print('Error al solicitar permisos: $e');
        // ✅ En caso de error, usar ubicación default en Surco
        if (mounted) {
          setState(() {
            _currentCenter = const LatLng(-12.1391, -76.9944); // Surco
          });
        }
      }
    }
    
    // Actualizar dirección de la ubicación actual (Surco o GPS)
    _updateAddress(_currentCenter);
    
    // Marcar mapa como cargado después de 2 segundos
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isLoadingMap = false);
      }
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _updateAddress(LatLng location) async {
    setState(() {
      _currentAddress = 'Buscando dirección...';
    });

    try {
      final locationService = LocationService();
      final address = await locationService.getAddressFromCoordinates(location);
      
      if (mounted) {
        setState(() {
          _currentAddress = address ?? 'Lat: ${location.latitude.toStringAsFixed(4)}, Lng: ${location.longitude.toStringAsFixed(4)}';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _currentAddress = 'Lat: ${location.latitude.toStringAsFixed(4)}, Lng: ${location.longitude.toStringAsFixed(4)}';
        });
      }
    }
  }

  void _onMapMove(LatLng center) {
    if (!_isMoving) {
      setState(() {
        _isMoving = true;
      });
    }
    _currentCenter = center;
  }

  void _onMapMoveEnd() {
    setState(() {
      _isMoving = false;
    });
    _updateAddress(_currentCenter);
  }

  void _getCurrentLocation() async {
    try {
      // Importar el servicio
      final locationService = LocationService();
      
      // Verificar y pedir permisos
      final permission = await locationService.checkPermission();
      if (permission == LocationPermission.denied || 
          permission == LocationPermission.deniedForever) {
        final newPermission = await locationService.requestPermission();
        if (newPermission == LocationPermission.denied || 
            newPermission == LocationPermission.deniedForever) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('⚠️ Necesitas habilitar los permisos de ubicación'),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
      }
      
      // Obtener ubicación actual
      final location = await locationService.getCurrentPosition();
      
      if (location != null) {
        _mapController.move(location, 16.0);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('📍 Ubicación actual obtenida'),
              duration: Duration(seconds: 2),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      } else {
        throw Exception('No se pudo obtener la ubicación');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al obtener ubicación: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _searchAddress() async {
    // Lista de distritos de Lima
    final distritos = [
      'Lima Centro',
      'Miraflores',
      'San Isidro',
      'Surco',
      'La Molina',
      'San Borja',
      'Breña',
      'Jesús María',
      'Lince',
      'Magdalena',
      'Pueblo Libre',
      'San Miguel',
      'Surquillo',
      'Barranco',
      'Chorrillos',
      'San Juan de Miraflores',
      'Villa El Salvador',
      'Villa María del Triunfo',
      'Ate',
      'El Agustino',
      'Santa Anita',
      'San Luis',
      'La Victoria',
      'Rimac',
      'Independencia',
      'Los Olivos',
      'San Martín de Porres',
      'Comas',
      'Callao',
    ];

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buscar distrito en Lima'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: distritos.length,
            itemBuilder: (context, index) {
              return ListTile(
                leading: const Icon(Icons.location_on),
                title: Text(distritos[index]),
                onTap: () => Navigator.pop(context, distritos[index]),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
    
    if (result != null && result.isNotEmpty) {
      try {
        final locationService = LocationService();
        final address = '$result, Lima, Perú';
        final location = await locationService.getCoordinatesFromAddress(address);
        
        if (location != null) {
          _mapController.move(location, 16.0);
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('📍 Distrito encontrado: $result'),
                backgroundColor: AppTheme.successColor,
              ),
            );
          }
        } else {
          throw Exception('No se encontró el distrito');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No se encontró el distrito: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _confirmLocation() {
    widget.onLocationSelected(_currentCenter, _currentAddress);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Botones superiores
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _searchAddress,
                icon: const Icon(Icons.search, size: 20),
                label: const Text('Buscar distrito'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.textPrimary,
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: _getCurrentLocation,
              icon: const Icon(Icons.my_location, size: 20),
              label: const Text('Mi ubicación'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                elevation: 2,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Mapa
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                // Mapa de OpenStreetMap
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _currentCenter,
                    initialZoom: widget.initialZoom,
                    onPositionChanged: (position, hasGesture) {
                      _onMapMove(position.center);
                    },
                    onMapEvent: (event) {
                      if (event is MapEventMoveEnd) {
                        _onMapMoveEnd();
                      }
                    },
                  ),
                  children: [
                    TileLayer(
                      // Mapa minimalista de CartoDB Positron
                      urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
                      subdomains: const ['a', 'b', 'c', 'd'],
                      userAgentPackageName: 'com.example.teku',
                    ),
                  ],
                ),

                // Indicador de carga del mapa
                if (_isLoadingMap)
                  Container(
                    color: Colors.white,
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            color: AppTheme.primaryColor,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Cargando mapa...',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Pin central (estilo Uber)
                Center(
                  child: Transform.translate(
                    offset: const Offset(0, -30), // Ajustar para que el pin apunte al centro
                    child: AnimatedScale(
                      scale: _isMoving ? 1.2 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(
                        Icons.location_pin,
                        size: 60,
                        color: AppTheme.primaryColor,
                        shadows: [
                          Shadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Indicador de dirección (parte inferior)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: AppTheme.primaryColor,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _currentAddress,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.textPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Botón confirmar
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _confirmLocation,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Confirmar ubicación',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
