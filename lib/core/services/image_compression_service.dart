import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// Servicio para comprimir imágenes antes de subirlas
class ImageCompressionService {
  /// Comprimir imagen de perfil (máximo 500KB)
  static Future<File> compressProfileImage(File imageFile) async {
    try {
      // Crear archivo temporal para la imagen comprimida
      final tempDir = await getTemporaryDirectory();
      final targetPath = path.join(
        tempDir.path,
        'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      // Comprimir la imagen
      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        imageFile.absolute.path,
        targetPath,
        quality: 70, // Calidad 70% (balance entre peso y calidad)
        minWidth: 800, // Ancho máximo 800px
        minHeight: 800, // Alto máximo 800px
        format: CompressFormat.jpeg,
      );

      if (compressedFile == null) {
        throw Exception('Error al comprimir la imagen');
      }

      final compressedFileAsFile = File(compressedFile.path);

      // Si aún pesa más de 500KB, comprimir más
      final fileSize = await compressedFileAsFile.length();
      if (fileSize > 500 * 1024) {
        // 500KB
        final secondCompression = await FlutterImageCompress.compressAndGetFile(
          compressedFileAsFile.absolute.path,
          targetPath.replaceAll('.jpg', '_2.jpg'),
          quality: 50, // Reducir calidad al 50%
          minWidth: 600,
          minHeight: 600,
          format: CompressFormat.jpeg,
        );

        if (secondCompression != null) {
          return File(secondCompression.path);
        }
      }

      return compressedFileAsFile;
    } catch (e) {
      // Si falla la compresión, devolver imagen original
      return imageFile;
    }
  }

  /// Obtener tamaño de archivo en KB
  static Future<double> getFileSizeInKB(File file) async {
    final bytes = await file.length();
    return bytes / 1024;
  }

  /// Obtener tamaño de archivo en MB
  static Future<double> getFileSizeInMB(File file) async {
    final kb = await getFileSizeInKB(file);
    return kb / 1024;
  }
}
