import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../../core/widgets/onboarding_step.dart';
import '../../../../../core/widgets/photo_picker_widget.dart';
import '../../../data/technician_onboarding_service.dart';

/// Paso 1: Verificación de identidad (DNI + Selfie)
/// DNI se simula, solo la selfie se sube como foto de perfil a Appwrite
class DniVerificationStep extends StatefulWidget {
  final String technicianId;
  final Function(Map<String, dynamic>) onNext;
  final VoidCallback onBack;

  const DniVerificationStep({
    super.key,
    required this.technicianId,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<DniVerificationStep> createState() => _DniVerificationStepState();
}

class _DniVerificationStepState extends State<DniVerificationStep> {
  final TechnicianOnboardingService _onboardingService = TechnicianOnboardingService();
  final TextEditingController _dniController = TextEditingController();
  
  File? _dniFrontPhoto;
  File? _dniBackPhoto;
  File? _selfiePhoto;
  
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
            Text('Error de validación'),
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

  Future<void> _handleNext() async {
    // Validar que todo esté completo
    if (_dniController.text.isEmpty) {
      _showErrorDialog('Ingresa tu número de DNI');
      return;
    }

    if (_dniController.text.length != 8) {
      _showErrorDialog('El DNI debe tener 8 dígitos');
      return;
    }

    if (_selfiePhoto == null) {
      _showErrorDialog('Debes tomar una foto de perfil (selfie)');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Subir foto de perfil (selfie) a Appwrite (comprimida)
      final photoUrl = await _onboardingService.uploadProfilePhoto(
        userId: widget.technicianId,
        photoFile: _selfiePhoto!,
      );

      // 2. Guardar datos de DNI y photoUrl en Firestore (simulado, no se suben las fotos del DNI)
      await _onboardingService.saveDniData(
        technicianId: widget.technicianId,
        dniNumber: _dniController.text,
        photoUrl: photoUrl, // URL de Appwrite
        dniFrontPhoto: _dniFrontPhoto, // Opcional, se simula
        dniBackPhoto: _dniBackPhoto,   // Opcional, se simula
      );

      // Pasar al siguiente paso
      widget.onNext({
        'photoUrl': photoUrl,
        'dniNumber': _dniController.text,
      });
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error: ${e.toString()}');
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingStep(
      title: 'Verificación de identidad',
      subtitle: 'Necesitamos validar tu identidad para garantizar la seguridad',
      isLoading: _isLoading,
      onNext: _handleNext,
      onBack: widget.onBack,
      showBack: true,
      nextButtonText: 'Continuar',
      backButtonText: 'Atrás',
      content: Column(
        children: [
          const SizedBox(height: 24),

          // Campo de DNI
          TextField(
            controller: _dniController,
            keyboardType: TextInputType.number,
            maxLength: 8,
            decoration: InputDecoration(
              labelText: 'Número de DNI',
              hintText: '12345678',
              prefixIcon: const Icon(Icons.badge),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              counterText: '',
            ),
          ),

          const SizedBox(height: 24),

          // Solo foto de perfil (selfie) - las fotos del DNI son opcionales
          PhotoPickerWidget(
            title: 'Foto de perfil (Selfie)',
            subtitle: 'Tu foto de perfil para que los clientes te reconozcan',
            icon: Icons.face,
            currentPhotoFile: _selfiePhoto,
            onPhotoPicked: (file) {
              setState(() => _selfiePhoto = file);
            },
            onPhotoRemoved: () {
              setState(() => _selfiePhoto = null);
            },
          ),

          const SizedBox(height: 24),

          // Fotos de DNI (simuladas visualmente)
          _buildDniPhotoSection('Foto DNI - Frente', Icons.credit_card, _dniFrontPhoto, (file) {
            setState(() => _dniFrontPhoto = file);
          }, () {
            setState(() => _dniFrontPhoto = null);
          }),

          const SizedBox(height: 16),

          _buildDniPhotoSection('Foto DNI - Reverso', Icons.credit_card, _dniBackPhoto, (file) {
            setState(() => _dniBackPhoto = file);
          }, () {
            setState(() => _dniBackPhoto = null);
          }),

          const SizedBox(height: 16),

          // Info de seguridad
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
                const Icon(Icons.verified_user, color: Colors.blue, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tus datos están protegidos y se usan solo para verificación de identidad.',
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

  Widget _buildDniPhotoSection(
    String title,
    IconData icon,
    File? currentPhoto,
    Function(File) onPhotoPicked,
    VoidCallback onPhotoRemoved,
  ) {
    return PhotoPickerWidget(
      title: title,
      subtitle: 'Toca para ${currentPhoto == null ? "tomar" : "cambiar"} la foto',
      icon: icon,
      currentPhotoFile: currentPhoto,
      onPhotoPicked: onPhotoPicked,
      onPhotoRemoved: onPhotoRemoved,
    );
  }

  @override
  void dispose() {
    _dniController.dispose();
    super.dispose();
  }
}
