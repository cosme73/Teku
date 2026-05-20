import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/onboarding_step.dart';
import '../../../../../core/widgets/location_picker_widget.dart';
import '../../../data/technician_onboarding_service.dart';

/// Paso 3: Área de servicio (mapa + radio)
class ServiceAreaStep extends StatefulWidget {
  final String technicianId;
  final Function(Map<String, dynamic>) onNext;
  final VoidCallback onBack;

  const ServiceAreaStep({
    super.key,
    required this.technicianId,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<ServiceAreaStep> createState() => _ServiceAreaStepState();
}

class _ServiceAreaStepState extends State<ServiceAreaStep> {
  final TechnicianOnboardingService _onboardingService = TechnicianOnboardingService();
  
  LatLng? _baseLocation;
  LatLng? _confirmedLocation; // Ubicación confirmada por el usuario
  String? _baseDistrict;
  double _maxRadius = 5.0; // km
  final List<String> _serviceDistricts = [];
  
  bool _isLoading = false;
  String? _errorMessage;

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

  void _handleLocationSelected(LatLng location, String address) {
    setState(() {
      _baseLocation = location;
      _confirmedLocation = location; // Auto-confirmar cuando selecciona
      
      // Extraer distrito del address
      final parts = address.split(',');
      if (parts.length >= 2) {
        _baseDistrict = parts[parts.length - 2].trim();
      }
    });
  }

  Future<void> _handleNext() async {
    // Validar que confirmó la ubicación
    if (_confirmedLocation == null || _baseDistrict == null) {
      _showErrorDialog('Debes confirmar tu ubicación antes de continuar');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Guardar en Firestore con ubicación GPS
      await _onboardingService.saveServiceArea(
        technicianId: widget.technicianId,
        districts: _serviceDistricts.isNotEmpty ? _serviceDistricts : [_baseDistrict!],
        maxDistance: _maxRadius,
        acceptsRemote: false,
        lat: _confirmedLocation!.latitude,
        lng: _confirmedLocation!.longitude,
        address: _baseDistrict ?? 'Ubicación base',
      );

      // Pasar al siguiente paso
      widget.onNext({
        'baseDistrict': _baseDistrict,
        'maxRadius': _maxRadius,
        'serviceDistricts': _serviceDistricts.isNotEmpty ? _serviceDistricts : [_baseDistrict!],
      });
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error al guardar: ${e.toString()}');
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingStep(
      title: 'Área de servicio',
      subtitle: 'Define tu ubicación base y radio de cobertura',
      isLoading: _isLoading,
      canContinue: _confirmedLocation != null && _baseDistrict != null,
      onNext: _handleNext,
      onBack: widget.onBack,
      showBack: true,
      nextButtonText: 'Continuar',
      backButtonText: 'Atrás',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),

          // Selector de ubicación base
          Text(
            'Ubicación base',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          Text(
            _confirmedLocation == null 
                ? 'Arrastra el pin o busca un distrito'
                : 'Puedes ajustar la ubicación antes de continuar',
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          
          SizedBox(
            height: 350,
            child: LocationPickerWidget(
              onLocationSelected: _handleLocationSelected,
              initialLocation: _baseLocation,
            ),
          ),

          const SizedBox(height: 24),

          // Radio de cobertura con visualización
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Radio de cobertura',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_maxRadius.toStringAsFixed(1)} km',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                Slider(
                  value: _maxRadius,
                  min: 1.0,
                  max: 20.0,
                  divisions: 38,
                  activeColor: AppTheme.primaryColor,
                  label: '${_maxRadius.toStringAsFixed(1)} km',
                  onChanged: (value) {
                    setState(() => _maxRadius = value);
                  },
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '1 km',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      '20 km',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.blue.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Solo recibirás solicitudes de clientes dentro de tu radio de cobertura.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
