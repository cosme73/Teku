import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';

/// Widget reutilizable para seleccionar fotos
/// Permite tomar foto con cámara o seleccionar de galería
class PhotoPickerWidget extends StatelessWidget {
  final String? currentPhotoUrl; // URL de la foto actual (si existe)
  final File? currentPhotoFile; // Archivo local de la foto
  final String title;
  final String? subtitle;
  final Function(File) onPhotoPicked;
  final Function()? onPhotoRemoved;
  final bool required;
  final IconData icon;

  const PhotoPickerWidget({
    super.key,
    this.currentPhotoUrl,
    this.currentPhotoFile,
    required this.title,
    this.subtitle,
    required this.onPhotoPicked,
    this.onPhotoRemoved,
    this.required = false,
    this.icon = Icons.camera_alt,
  });

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        onPhotoPicked(File(pickedFile.path));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al seleccionar imagen: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _showPickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera, color: AppTheme.primaryColor),
                title: const Text('Tomar foto'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(context, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: AppTheme.primaryColor),
                title: const Text('Seleccionar de galería'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(context, ImageSource.gallery);
                },
              ),
              if (currentPhotoFile != null || currentPhotoUrl != null)
                ListTile(
                  leading: const Icon(Icons.delete, color: AppTheme.errorColor),
                  title: const Text('Eliminar foto'),
                  onTap: () {
                    Navigator.pop(context);
                    if (onPhotoRemoved != null) {
                      onPhotoRemoved!();
                    }
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasPhoto = currentPhotoFile != null || currentPhotoUrl != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Título
        Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            if (required)
              const Text(
                ' *',
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.errorColor,
                ),
              ),
          ],
        ),

        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
        ],

        const SizedBox(height: 12),

        // Contenedor de la foto
        GestureDetector(
          onTap: () => _showPickerOptions(context),
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: hasPhoto ? Colors.black : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasPhoto ? AppTheme.primaryColor : Colors.grey.shade300,
                width: 2,
              ),
            ),
            child: hasPhoto
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: currentPhotoFile != null
                        ? Image.file(
                            currentPhotoFile!,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            currentPhotoUrl!,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(
                                  Icons.error_outline,
                                  color: AppTheme.errorColor,
                                  size: 48,
                                ),
                              );
                            },
                          ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Toca para agregar foto',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
