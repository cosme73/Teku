import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'image_compression_service.dart';

/// Servicio para gestionar imágenes de perfil en Firebase Storage
class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Subir foto de perfil (comprimida)
  /// Retorna la URL pública de la imagen
  Future<String> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    try {
      // 1. Comprimir imagen
      final compressedImage = await ImageCompressionService.compressProfileImage(imageFile);
      
      // 2. Crear referencia con el userId
      final ref = _storage.ref().child('profile_images/$userId.jpg');
      
      // 3. Subir a Firebase Storage
      await ref.putFile(compressedImage);

      // 4. Obtener URL pública
      final downloadUrl = await ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw Exception('Error al subir imagen: $e');
    }
  }

  /// Eliminar imagen de perfil anterior
  Future<void> deleteProfileImage(String userId) async {
    try {
      final ref = _storage.ref().child('profile_images/$userId.jpg');
      await ref.delete();
    } catch (e) {
      // Ignorar error si el archivo no existe
      print('Error al eliminar imagen (puede no existir): $e');
    }
  }
}
