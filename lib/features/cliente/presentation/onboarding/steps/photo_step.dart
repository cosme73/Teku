import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../../core/widgets/onboarding_step.dart';
import '../../../../../core/widgets/photo_picker_widget.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/services/appwrite_storage_service.dart';
import '../../../data/client_repository.dart';

/// Paso 4: Foto de perfil (opcional)
class ClientPhotoStep extends StatefulWidget {
  final String clientId;
  final Function(Map<String, dynamic>) onComplete;

  const ClientPhotoStep({
    super.key,
    required this.clientId,
    required this.onComplete,
  });

  @override
  State<ClientPhotoStep> createState() => _ClientPhotoStepState();
}

class _ClientPhotoStepState extends State<ClientPhotoStep> {
  final ClientRepository _clientRepo = ClientRepository();
  final AppwriteStorageService _appwriteStorage = AppwriteStorageService();
  
  File? _photoFile;
  bool _isLoading = false;

  void _onPhotoPicked(File file) {
    setState(() {
      _photoFile = file;
    });
  }

  void _onPhotoRemoved() {
    setState(() {
      _photoFile = null;
    });
  }

  Future<String?> _uploadPhoto() async {
    if (_photoFile == null) return null;

    try {
      // Subir a Appwrite con compresión automática
      final photoUrl = await _appwriteStorage.uploadProfileImage(
        userId: widget.clientId,
        imageFile: _photoFile!,
      );
      return photoUrl;
    } catch (e) {
      print('Error subiendo foto: $e');
      return null;
    }
  }

  Future<void> _complete() async {
    setState(() {
      _isLoading = true;
    });

    try {
      String? photoUrl;

      // Subir foto a Appwrite si existe
      if (_photoFile != null) {
        photoUrl = await _uploadPhoto();
        print('💾 [ClientOnboarding] Guardando photoUrl en Firestore: $photoUrl');
      }

      // Actualizar perfil del cliente en Firestore con photoUrl
      await _clientRepo.updateClientFields(
        clientId: widget.clientId,
        data: {
          'photoUrl': photoUrl,
          'profileCompleted': true,
        },
      );

      // Actualizar también la colección users para que aparezca en AuthProvider
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.clientId)
          .update({'photoUrl': photoUrl});

      // Guardar datos
      widget.onComplete({
        'photoUrl': photoUrl,
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al completar perfil: $e'),
            backgroundColor: Colors.red,
          ),
        );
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
      title: '¡Ya casi terminas!',
      subtitle: 'Agrega una foto de perfil para que los técnicos te reconozcan',
      canContinue: true,
      isLoading: _isLoading,
      showSkip: true,
      skipButtonText: 'Omitir por ahora',
      nextButtonText: _photoFile != null ? 'Finalizar' : 'Continuar sin foto',
      content: Column(
        children: [
          // Widget de selección de foto
          PhotoPickerWidget(
            currentPhotoFile: _photoFile,
            title: 'Foto de perfil',
            subtitle: 'Los técnicos podrán ver esta foto',
            onPhotoPicked: _onPhotoPicked,
            onPhotoRemoved: _onPhotoRemoved,
            icon: Icons.person,
          ),

          const SizedBox(height: 24),

          // Consejo
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.successColor.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  color: AppTheme.successColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Puedes agregar o cambiar tu foto más tarde desde tu perfil',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.successColor.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      onNext: _complete,
      onSkip: _complete,
    );
  }
}
