import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/location_picker_widget.dart';
import '../../../../core/services/location_service.dart';
import '../../../auth/data/client_model.dart';

/// Pantalla para seleccionar ubicación del servicio
/// Puede ser una dirección guardada o nueva ubicación en el mapa
class ServiceLocationSelector extends StatefulWidget {
  final AddressData? currentAddress;
  final List<AddressData>? savedAddresses;

  const ServiceLocationSelector({
    super.key,
    this.currentAddress,
    this.savedAddresses,
  });

  @override
  State<ServiceLocationSelector> createState() => _ServiceLocationSelectorState();
}

class _ServiceLocationSelectorState extends State<ServiceLocationSelector> {
  bool _showMapMode = false;
  LatLng? _mapSelectedLocation;
  String? _mapSelectedAddressText;

  void _onLocationSelected(LatLng location, String address) {
    setState(() {
      _mapSelectedLocation = location;
      _mapSelectedAddressText = address;
    });
    
    // Auto-confirmar al seleccionar ubicación
    _confirmMapLocation();
  }

  Future<void> _confirmMapLocation() async {
    if (_mapSelectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona una ubicación en el mapa'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Obtener distrito
    final locationService = LocationService();
    final district = await locationService.getDistrictFromCoordinates(_mapSelectedLocation!);

    // Crear nueva dirección temporal
    final newAddress = AddressData(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      alias: 'Ubicación personalizada',
      street: _mapSelectedAddressText ?? 'Ubicación seleccionada',
      city: 'Lima',
      district: district,
      lat: _mapSelectedLocation!.latitude,
      lng: _mapSelectedLocation!.longitude,
      isDefault: false,
    );

    // Retornar dirección seleccionada
    if (mounted) {
      Navigator.pop(context, newAddress);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _showMapMode ? 'Seleccionar en el mapa' : 'Seleccionar ubicación',
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (!_showMapMode && (widget.savedAddresses?.isEmpty ?? true))
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _showMapMode = true;
                });
              },
              icon: const Icon(Icons.add_location_alt, size: 20),
              label: const Text('Mapa'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
              ),
            ),
        ],
      ),
      body: _showMapMode ? _buildMapView() : _buildListView(),
    );
  }

  Widget _buildListView() {
    final addresses = widget.savedAddresses ?? [];

    return Column(
      children: [
        const SizedBox(height: 8),
        
        // Opción: Nueva ubicación con mapa
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor.withValues(alpha: 0.08),
                AppTheme.primaryColor.withValues(alpha: 0.03),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppTheme.primaryColor.withValues(alpha: 0.2),
              width: 1.5,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.map_outlined,
                color: Colors.white,
                size: 26,
              ),
            ),
            title: const Text(
              'Elegir en el mapa',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppTheme.textPrimary,
              ),
            ),
            subtitle: const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'Selecciona una ubicación personalizada',
                style: TextStyle(fontSize: 13),
              ),
            ),
            trailing: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: AppTheme.primaryColor,
              ),
            ),
            onTap: () {
              setState(() {
                _showMapMode = true;
              });
            },
          ),
        ),

        if (addresses.isNotEmpty) ...[
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Text(
                  'Direcciones guardadas',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 20),
              itemCount: addresses.length,
              itemBuilder: (context, index) {
                final address = addresses[index];
                final isCurrentAddress = widget.currentAddress?.id == address.id;

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: isCurrentAddress 
                        ? AppTheme.primaryColor.withValues(alpha: 0.05)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isCurrentAddress 
                          ? AppTheme.primaryColor.withValues(alpha: 0.3)
                          : Colors.grey.shade200,
                      width: isCurrentAddress ? 2 : 1,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isCurrentAddress
                            ? AppTheme.primaryColor.withValues(alpha: 0.15)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.location_on,
                        color: isCurrentAddress ? AppTheme.primaryColor : Colors.grey.shade700,
                        size: 24,
                      ),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            address.alias ?? 'Sin nombre',
                            style: TextStyle(
                              fontWeight: isCurrentAddress ? FontWeight.w700 : FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (isCurrentAddress)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Actual',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            address.street,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (address.district != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_city,
                                  size: 12,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  address.district!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    trailing: Icon(
                      isCurrentAddress ? Icons.check_circle : Icons.arrow_forward_ios,
                      color: isCurrentAddress ? AppTheme.primaryColor : Colors.grey.shade400,
                      size: isCurrentAddress ? 24 : 16,
                    ),
                    onTap: () {
                      Navigator.pop(context, address);
                    },
                  ),
                );
              },
            ),
          ),
        ] else
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_off_outlined,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No tienes direcciones guardadas',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Selecciona una ubicación en el mapa',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMapView() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: LocationPickerWidget(
        initialLocation: widget.currentAddress != null
            ? LatLng(widget.currentAddress!.lat, widget.currentAddress!.lng)
            : null,
        onLocationSelected: _onLocationSelected,
      ),
    );
  }
}
