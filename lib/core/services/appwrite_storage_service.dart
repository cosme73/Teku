import 'dart:io';
import 'package:appwrite/appwrite.dart';
import '../config/environment.dart';
import 'image_compression_service.dart';

/// Servicio para gestionar imágenes de perfil en Appwrite
class AppwriteStorageService {
  late Client _client;
  late Storage _storage;

  AppwriteStorageService() {
    _client = Client()
        .setEndpoint(Environment.appwritePublicEndpoint)
        .setProject(Environment.appwriteProjectId)
        .setSelfSigned(status: true); // Permitir certificados autofirmados

    _storage = Storage(_client);
  }

  /// Subir foto de perfil (comprimida)
  /// Retorna la URL pública de la imagen
  Future<String> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    try {
      // 1. Comprimir imagen
      final compressedImage = await ImageCompressionService.compressProfileImage(imageFile);
      
      // 2. Usar solo userId como fileId (Firebase UIDs son únicos y <36 caracteres)
      // Si el userId es muy largo, tomar los primeros 36 caracteres
      final fileId = userId.length <= 36 ? userId : userId.substring(0, 36);
      
      // 3. Eliminar imagen anterior si existe (para reemplazarla)
      try {
        await deleteProfileImage(fileId);
      } catch (e) {
        // Ignorar si no existe
      }
      
      // 4. Subir a Appwrite con permisos de lectura pública
      final file = await _storage.createFile(
        bucketId: Environment.profileImagesBucketId,
        fileId: fileId,
        file: InputFile.fromPath(
          path: compressedImage.path,
          filename: 'profile.jpg',
        ),
        permissions: [
          Permission.read(Role.any()), // Acceso público de lectura
        ],
      );

      // 5. Obtener URL pública
      final url = _getFileViewUrl(file.$id);
      print('📸 [AppwriteStorage] URL generada para perfil: $url');
      
      return url;
    } catch (e) {
      print('Error detallado al subir imagen: $e');
      throw Exception('Error al subir imagen: $e');
    }
  }

  /// Eliminar imagen de perfil anterior
  Future<void> deleteProfileImage(String fileId) async {
    try {
      await _storage.deleteFile(
        bucketId: Environment.profileImagesBucketId,
        fileId: fileId,
      );
    } catch (e) {
      // Ignorar error si el archivo no existe
      print('Error al eliminar imagen (puede no existir): $e');
    }
  }

  /// Obtener URL pública de una imagen usando /view (acceso directo)
  String _getFileViewUrl(String fileId) {
    // Usar /view para acceso público directo al archivo
    // Para que funcione, el archivo debe tener Permission.read(Role.any())
    final url = '${Environment.appwritePublicEndpoint}/storage/buckets/${Environment.profileImagesBucketId}/files/$fileId/view?project=${Environment.appwriteProjectId}';
    print('🔗 [AppwriteStorage] _getFileViewUrl generó: $url');
    return url;
  }

  /// Obtener URL de acceso a la imagen (sin transformaciones para plan gratuito)
  /// En plan gratuito de Appwrite no se soportan transformaciones, use /view
  String getImagePreviewUrl(String fileId, {int? width, int? height, int quality = 85}) {
    // En plan gratuito, Appwrite no permite /preview (transformaciones de imagen)
    // Usar /view para obtener la imagen original
    return '${Environment.appwritePublicEndpoint}/storage/buckets/${Environment.profileImagesBucketId}/files/$fileId/view?project=${Environment.appwriteProjectId}';
  }

  /// Extraer fileId de una URL de Appwrite
  String? extractFileIdFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final segments = uri.pathSegments;
      final filesIndex = segments.indexOf('files');
      if (filesIndex != -1 && filesIndex + 1 < segments.length) {
        return segments[filesIndex + 1];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Subir foto de portafolio
  /// Usa el mismo bucket pero con fileId diferente: userId_portfolio_timestamp
  Future<String> uploadPortfolioImage({
    required String userId,
    required File imageFile,
  }) async {
    try {
      // 1. Comprimir imagen
      final compressedImage = await ImageCompressionService.compressProfileImage(imageFile);
      
      // 2. Crear fileId único usando timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileId = '${userId}_port_$timestamp';
      
      // 3. Subir a Appwrite con permisos de lectura pública
      final file = await _storage.createFile(
        bucketId: Environment.profileImagesBucketId,
        fileId: fileId,
        file: InputFile.fromPath(
          path: compressedImage.path,
          filename: 'portfolio_$timestamp.jpg',
        ),
        permissions: [
          Permission.read(Role.any()), // Acceso público de lectura
        ],
      );

      // 4. Obtener URL pública
      final url = _getFileViewUrl(file.$id);
      print('🖼️ [AppwriteStorage] URL generada para portafolio: $url');
      
      return url;
    } catch (e) {
      print('Error al subir imagen de portafolio: $e');
      throw Exception('Error al subir imagen de portafolio: $e');
    }
  }

  /// Eliminar imagen de portafolio
  /// Extrae el fileId de la URL y elimina el archivo
  Future<void> deletePortfolioImage(String imageUrl) async {
    try {
      final fileId = extractFileIdFromUrl(imageUrl);
      if (fileId == null) {
        throw Exception('No se pudo extraer fileId de la URL');
      }
      
      await _storage.deleteFile(
        bucketId: Environment.profileImagesBucketId,
        fileId: fileId,
      );
    } catch (e) {
      print('Error al eliminar imagen de portafolio: $e');
      throw Exception('Error al eliminar imagen de portafolio: $e');
    }
  }

  /// Subir foto de evidencia para solicitudes de servicio
  /// Usa el mismo bucket con fileId: requestId_evidence_timestamp
  Future<String> uploadEvidencePhoto({
    required String requestId,
    required File photoFile,
  }) async {
    try {
      // 1. Comprimir imagen
      final compressedImage = await ImageCompressionService.compressProfileImage(photoFile);
      
      // 2. Crear fileId único usando requestId y timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileId = '${requestId}_ev_$timestamp';
      
      // 3. Subir a Appwrite con permisos de lectura pública
      final file = await _storage.createFile(
        bucketId: Environment.profileImagesBucketId,
        fileId: fileId,
        file: InputFile.fromPath(
          path: compressedImage.path,
          filename: 'evidence_$timestamp.jpg',
        ),
        permissions: [
          Permission.read(Role.any()), // Acceso público de lectura
        ],
      );

      // 4. Obtener URL pública
      final url = _getFileViewUrl(file.$id);
      print('📷 [AppwriteStorage] URL generada para evidencia: $url');
      
      return url;
    } catch (e) {
      print('Error al subir foto de evidencia: $e');
      throw Exception('Error al subir foto de evidencia: $e');
    }
  }

  /// Eliminar foto de evidencia
  /// Extrae el fileId de la URL y elimina el archivo
  Future<void> deleteEvidencePhoto(String imageUrl) async {
    try {
      final fileId = extractFileIdFromUrl(imageUrl);
      if (fileId == null) {
        throw Exception('No se pudo extraer fileId de la URL');
      }
      
      await _storage.deleteFile(
        bucketId: Environment.profileImagesBucketId,
        fileId: fileId,
      );
    } catch (e) {
      print('Error al eliminar foto de evidencia: $e');
      throw Exception('Error al eliminar foto de evidencia: $e');
    }
  }
}
