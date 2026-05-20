/*

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/firebase/firebase_config.dart';
import 'user_model.dart';

/// Repositorio de autenticación
/// Maneja TODA la lógica de lectura/escritura con Firebase Auth y Firestore
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==========================================
  // LECTURA DE DATOS
  // ==========================================

  /// Obtener usuario actual
  User? get currentUser => _auth.currentUser;

  /// Stream del estado de autenticación
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Obtener datos del usuario desde Firestore
  Future<UserModel?> getUserData(String userId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.usersCollection)
          .doc(userId)
          .get();

      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } catch (e) {
      print('Error obteniendo usuario: $e');
      rethrow;
    }
  }

  /// Stream en tiempo real del usuario
  Stream<UserModel?> getUserDataStream(String userId) {
    return _firestore
        .collection(FirebaseConfig.usersCollection)
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  // ==========================================
  // ESCRITURA DE DATOS
  // ==========================================

  /// Registrar nuevo usuario
  Future<UserModel> register({
    required String email,
    required String password,
    required String nombre,
    required String rol,
    String? telefono,
  }) async {
    try {
      // 1. Crear usuario en Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;

      // 2. Crear documento en Firestore
      final userData = UserModel(
        id: uid,
        email: email,
        nombre: nombre,
        telefono: telefono,
        rol: rol,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection(FirebaseConfig.usersCollection)
          .doc(uid)
          .set(userData.toFirestore());

      return userData;
    } catch (e) {
      print('Error en registro: $e');
      rethrow;
    }
  }

  /// Iniciar sesión
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      // 1. Autenticar con Firebase Auth
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Obtener datos de Firestore
      final userData = await getUserData(userCredential.user!.uid);

      if (userData == null) {
        throw Exception('Usuario no encontrado en base de datos');
      }

      return userData;
    } catch (e) {
      print('Error en login: $e');
      rethrow;
    }
  }

  /// Cerrar sesión
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Actualizar perfil de usuario
  Future<void> updateUserProfile({
    required String userId,
    String? nombre,
    String? telefono,
    String? fotoPerfil,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updatedAt': Timestamp.now(),
      };

      if (nombre != null) updates['nombre'] = nombre;
      if (telefono != null) updates['telefono'] = telefono;
      if (fotoPerfil != null) updates['fotoPerfil'] = fotoPerfil;

      await _firestore
          .collection(FirebaseConfig.usersCollection)
          .doc(userId)
          .update(updates);
    } catch (e) {
      print('Error actualizando perfil: $e');
      rethrow;
    }
  }

  /// Recuperar contraseña
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      print('Error en recuperación de contraseña: $e');
      rethrow;
    }
  }
}


*/