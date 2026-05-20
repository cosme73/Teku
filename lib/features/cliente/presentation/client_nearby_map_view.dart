import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/location_service.dart';
import '../../../core/widgets/home_icon_marker.dart';
import '../../auth/presentation/auth_provider.dart';
import '../data/client_nearby_service.dart';
import '../data/client_repository.dart';
import '../widgets/technician_map_marker.dart';
import '../widgets/pulsing_location_marker.dart';
import '../widgets/technician_card.dart';
import '../widgets/categories_grid.dart';
import 'client_search_view.dart';
import 'technician_detail_view.dart';

/// Vista de mapa con técnicos cercanos (55% mapa + 45% lista)
class ClientNearbyMapView extends StatefulWidget {
  final String? initialSpecialty;
  final Map<String, bool>? appliedFilters;

  const ClientNearbyMapView({
    super.key,
    this.initialSpecialty,
    this.appliedFilters,
  });

  @override
  State<ClientNearbyMapView> createState() => _ClientNearbyMapViewState();
}

class _ClientNearbyMapViewState extends State<ClientNearbyMapView> {
  final MapController _mapController = MapController();
  final ClientNearbyService _nearbyService = ClientNearbyService();
  final ClientRepository _clientRepo = ClientRepository();
  final LocationService _locationService = LocationService();
  final ScrollController _listController = ScrollController();

  LatLng _currentCenter = const LatLng(-12.0464, -77.0428); // Lima centro
  LatLng? _userHomeLocation; // Ubicación registrada (casa)
  LatLng? _userCurrentLocation; // Ubicación GPS actual
  
  List<Map<String, dynamic>> _technicians = [];
  List<Map<String, dynamic>> _filteredTechnicians = [];
  
  String _selectedCategory = 'todos'; // Categoría seleccionada
  String? _selectedTechnicianId;
  
  bool _isLoading = true;
  bool _isLoadingLocation = false;

  // Categorías disponibles (mismas que search view)
  final List<ServiceCategory> _categories = [
    const ServiceCategory(id: 'todos', name: 'Todos', icon: Icons.grid_view),
    const ServiceCategory(id: 'electricidad', name: 'Electricidad', icon: Icons.flash_on),
    const ServiceCategory(id: 'plomeria', name: 'Plomería', icon: Icons.water_drop),
    const ServiceCategory(id: 'gasfiteria', name: 'Gasfitería', icon: Icons.fire_extinguisher),
    const ServiceCategory(id: 'carpinteria', name: 'Carpintería', icon: Icons.handyman),
    const ServiceCategory(id: 'pintura', name: 'Pintura', icon: Icons.format_paint),
    const ServiceCategory(id: 'cerrajeria', name: 'Cerrajería', icon: Icons.lock),
    const ServiceCategory(id: 'aire_acondicionado', name: 'Climatización', icon: Icons.ac_unit),
    const ServiceCategory(id: 'electrodomesticos', name: 'Electrodomésticos', icon: Icons.settings),
  ];

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void dispose() {
    _mapController.dispose();
    _listController.dispose();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.user?.uid;

    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      // 1. Obtener ubicación registrada del cliente (casa)
      final clientDoc = await _clientRepo.getClientById(userId);
      if (clientDoc != null && clientDoc.hasAddresses) {
        final homeAddress = clientDoc.defaultAddress;
        if (homeAddress != null) {
          _userHomeLocation = LatLng(homeAddress.lat, homeAddress.lng);
          _currentCenter = _userHomeLocation!;
        }
      }

      // 2. Intentar obtener ubicación GPS actual
      final currentPos = await _locationService.getCurrentPosition();
      if (currentPos != null) {
        _userCurrentLocation = currentPos;
      }

      // 3. Cargar técnicos cercanos
      final userLocation = _userCurrentLocation ?? _userHomeLocation ?? _currentCenter;
      await _loadNearbyTechnicians(userLocation);

      // 4. Centrar mapa en ubicación del usuario
      if (mounted) {
        _mapController.move(userLocation, 13.0);
      }
    } catch (e) {
      print('Error al inicializar mapa: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadNearbyTechnicians(LatLng userLocation) async {
    try {
      final query = _selectedCategory == 'todos' ? '' : _getCategoryQuery(_selectedCategory);
      
      // Si es "todos", usar un radio más amplio para mostrar más técnicos
      final radiusKm = _selectedCategory == 'todos' ? 50.0 : 10.0;
      
      final technicians = await _nearbyService.getTechniciansNearby(
        userLocation: userLocation,
        radiusKm: radiusKm,
        query: query,
        sortBy: 'distance',
      );

      if (mounted) {
        setState(() {
          _technicians = technicians;
          _filteredTechnicians = technicians;
        });
      }
    } catch (e) {
      print('Error al cargar técnicos: $e');
    }
  }

  String _getCategoryQuery(String categoryId) {
    switch (categoryId) {
      case 'electricidad':
        return 'Electricidad';
      case 'plomeria':
        return 'Plomería';
      case 'gasfiteria':
        return 'Gasfitería';
      case 'carpinteria':
        return 'Carpintería';
      case 'pintura':
        return 'Pintura';
      case 'cerrajeria':
        return 'Cerrajería';
      case 'clima':
        return 'Aire Acondicionado';
      case 'electrodomesticos':
        return 'Electrodomésticos';
      default:
        return '';
    }
  }

  void _changeCategory(String categoryId) async {
    setState(() {
      _selectedCategory = categoryId;
      _isLoading = true;
    });

    final userLocation = _userCurrentLocation ?? _userHomeLocation ?? _currentCenter;
    await _loadNearbyTechnicians(userLocation);

    setState(() {
      _isLoading = false;
    });
  }

  void _centerOnTechnician(Map<String, dynamic> technician) {
    final lat = technician['lat'] as double;
    final lng = technician['lng'] as double;
    final techLocation = LatLng(lat, lng);

    // Animar cámara al técnico
    _mapController.move(techLocation, 15.0);

    // Marcar como seleccionado
    setState(() {
      _selectedTechnicianId = technician['uid'];
    });

    // Después de 2 segundos, quitar selección
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _selectedTechnicianId = null;
        });
      }
    });
  }

  void _centerOnUserLocation() async {
    setState(() => _isLoadingLocation = true);

    try {
      // Intentar obtener ubicación GPS actual
      final location = await _locationService.getCurrentPosition();
      
      if (location != null) {
        _userCurrentLocation = location;
        _mapController.move(location, 15.0);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('📍 Ubicación actual obtenida'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        // Usar ubicación registrada como fallback
        if (_userHomeLocation != null) {
          _mapController.move(_userHomeLocation!, 15.0);
        }
      }
    } catch (e) {
      print('Error al obtener ubicación: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  void _scrollToTechnician(int index) {
    if (_listController.hasClients) {
      // Altura aproximada de cada card + spacing
      final offset = index * 150.0;
      _listController.animateTo(
        offset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// Convertir Map de Firebase a TechnicianCardData
  TechnicianCardData _convertToTechnicianCardData(Map<String, dynamic> tech) {
    final rating = tech['rating'] as Map<String, dynamic>?;
    final verification = tech['verification'] as Map<String, dynamic>?;
    final distance = tech['distance'] as double?;
    final availabilityStatus = tech['availabilityStatus'] as String? ?? 'offline';

    return TechnicianCardData(
      id: tech['uid'] as String? ?? tech['id'] as String? ?? '',
      name: tech['fullName'] as String? ?? 'Técnico',
      specialty: (tech['specialty'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['General'],
      photoUrl: tech['photoUrl'] as String?,
      rating: (rating?['average'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (rating?['totalReviews'] as int?) ?? 0,
      distance: distance != null ? '${distance.toStringAsFixed(1)} km' : '-- km',
      isVerified: (verification?['dniVerified'] as bool?) ?? false,
      availabilityStatus: availabilityStatus,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Top 55%: Mapa
                Expanded(
                  flex: 55,
                  child: _buildMapSection(),
                ),
                
                // Bottom 45%: Lista
                Expanded(
                  flex: 45,
                  child: _buildListSection(),
                ),
              ],
            ),
    );
  }

  Widget _buildMapSection() {
    return Stack(
      children: [
        // Mapa base
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _currentCenter,
            initialZoom: 13.0,
            minZoom: 10.0,
            maxZoom: 18.0,
          ),
          children: [
            // Tiles de CartoDB (mismo estilo del onboarding)
            TileLayer(
              urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
              subdomains: const ['a', 'b', 'c', 'd'],
              userAgentPackageName: 'com.teku.app',
            ),
            
            // Marcadores
            MarkerLayer(
              markers: _buildMarkers(),
            ),
          ],
        ),

        // Botón de regreso (UX/UI)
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

        // Barra de búsqueda flotante
        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          left: 72, // Después del botón de regreso
          right: 16,
          child: _buildSearchBar(),
        ),

        // Botón "Mi ubicación"
        Positioned(
          bottom: 40,
          right: 16,
          child: _buildMyLocationButton(),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ClientSearchView(),
          ),
        );
      },
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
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
        child: Row(
          children: [
            Icon(Icons.search, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Buscar electricistas, plomeros...',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.tune,
                color: AppTheme.primaryColor,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyLocationButton() {
    return FloatingActionButton(
      mini: true,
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
    );
  }

  List<Marker> _buildMarkers() {
    final List<Marker> markers = [];

    // Marcador: Casa del usuario (ubicación registrada)
    if (_userHomeLocation != null) {
      markers.add(
        Marker(
          width: 48,
          height: 48,
          point: _userHomeLocation!,
          child: const HomeIconMarker(),
        ),
      );
    }

    // Marcador: Ubicación GPS actual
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

    // Marcadores: Técnicos
    for (int i = 0; i < _technicians.length; i++) {
      final tech = _technicians[i];
      final lat = tech['lat'] as double;
      final lng = tech['lng'] as double;
      final availabilityStatus = tech['availabilityStatus'] as String? ?? 'offline';
      final isSelected = tech['uid'] == _selectedTechnicianId;

      markers.add(
        Marker(
          width: 48,
          height: 48,
          point: LatLng(lat, lng),
          child: TechnicianMapMarker(
            photoUrl: tech['photoUrl'],
            availabilityStatus: availabilityStatus,
            isSelected: isSelected,
            onTap: () {
              _centerOnTechnician(tech);
              _scrollToTechnician(i);
            },
          ),
        ),
      );
    }

    return markers;
  }

  Widget _buildListSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Container(
            width: 48,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),

          // Filter chips
          _buildFilterChips(),

          // Título
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Profesionales cercanos',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${_filteredTechnicians.length} encontrados',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Lista de técnicos
          Expanded(
            child: _filteredTechnicians.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    controller: _listController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: _filteredTechnicians.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final tech = _filteredTechnicians[index];
                      final techCardData = _convertToTechnicianCardData(tech);
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TechnicianDetailView(
                                technicianId: techCardData.id,
                              ),
                            ),
                          );
                        },
                        child: TechnicianCard(
                          technician: techCardData,
                          showContactButton: true,
                          onContact: () {
                            // TODO: Implementar navegación al chat o llamada
                            debugPrint('Contactar técnico: ${techCardData.id}');
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _categories.map((category) {
            final isSelected = _selectedCategory == category.id;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => _changeCategory(category.id),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      category.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Colors.white : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay técnicos disponibles',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Intenta cambiar los filtros o ampliar el área',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
