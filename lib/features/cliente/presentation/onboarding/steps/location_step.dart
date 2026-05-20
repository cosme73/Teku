import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../../../core/widgets/onboarding_step.dart';
import '../../../../../core/widgets/location_picker_widget.dart';
import '../../../../../core/services/location_service.dart';
import '../../../data/client_repository.dart';
import '../../../../auth/data/client_model.dart';

/// Paso 2: Seleccionar ubicación de vivienda
class ClientLocationStep extends StatefulWidget {
  final String clientId;
  final VoidCallback onNext;
  final Function(Map<String, dynamic>) onDataSaved;

  const ClientLocationStep({
    super.key,
    required this.clientId,
    required this.onNext,
    required this.onDataSaved,
  });

  @override
  State<ClientLocationStep> createState() => _ClientLocationStepState();
}

class _ClientLocationStepState extends State<ClientLocationStep> {
  final ClientRepository _clientRepo = ClientRepository();
  final LocationService _locationService = LocationService();
  
  LatLng? _selectedLocation;
  String? _selectedAddress;
  final TextEditingController _referenceController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _referenceController.dispose();
    super.dispose();
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 28),
            SizedBox(width: 12),
            Text('Error'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _onLocationSelected(LatLng location, String address) {
    setState(() {
      _selectedLocation = location;
      _selectedAddress = address;
    });
  }

  Future<void> _saveAndContinue() async {
    if (_selectedLocation == null) {
      _showErrorDialog('Por favor selecciona tu ubicación en el mapa');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Obtener distrito desde coordenadas
      final district = await _locationService.getDistrictFromCoordinates(_selectedLocation!);

      // Crear dirección
      final address = AddressData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        alias: 'Casa',
        street: _selectedAddress ?? 'Mi dirección',
        city: 'Lima',
        district: district,
        reference: _referenceController.text.trim(),
        lat: _selectedLocation!.latitude,
        lng: _selectedLocation!.longitude,
        isDefault: true,
      );

      // Guardar en Firestore
      await _clientRepo.addAddress(widget.clientId, address);

      // Guardar datos localmente
      widget.onDataSaved({
        'location': _selectedLocation,
        'address': address.toMap(),
      });

      if (mounted) {
        widget.onNext();
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error al guardar ubicación: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingStep(
      title: '¿Dónde necesitas el servicio?',
      subtitle: 'Selecciona la ubicación de tu vivienda en el mapa',
      canContinue: _selectedLocation != null,
      isLoading: _isLoading,
      content: Column(
        children: [
          // Campo de referencia
          TextField(
            controller: _referenceController,
            decoration: InputDecoration(
              labelText: 'Referencia (opcional)',
              hintText: 'Ej: Edificio azul, al lado del Wong',
              prefixIcon: const Icon(Icons.info_outline),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            maxLines: 2,
          ),

          const SizedBox(height: 16),
          
          // Mapa de ubicación
          SizedBox(
            height: 400,
            child: LocationPickerWidget(
              onLocationSelected: _onLocationSelected,
            ),
          ),
        ],
      ),
      onNext: _saveAndContinue,
    );
  }
}
