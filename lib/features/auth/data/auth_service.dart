import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firebase_config.dart';
import 'user_model.dart';
import 'technician_model.dart';
import 'client_model.dart';

/// Servicio de autenticación con Firebase
/// Diseño escalable y reutilizable
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Usuario actual
  User? get currentUser => _auth.currentUser;

  /// Stream de cambios de autenticación
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Registro con email y contraseña
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role, // 'technician', 'client', o 'both'
    String? specialty, // Solo para técnicos
  }) async {
    try {
      // 1. Crear usuario en Firebase Auth
      final UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final String uid = credential.user!.uid;

      // 2. Crear documento base en users/
      await _createUserDocument(
        uid: uid,
        email: email,
        fullName: fullName,
        phone: phone,
        role: role,
      );

      // 3. Crear documento específico según rol
      if (role == FirebaseConfig.roleTechnician || role == FirebaseConfig.roleBoth) {
        await _createTechnicianDocument(
          uid: uid,
          fullName: fullName,
          specialty: specialty ?? 'general',
        );
      }
      
      if (role == FirebaseConfig.roleClient || role == FirebaseConfig.roleBoth) {
        await _createClientDocument(uid: uid);
      }

      return credential;
    } catch (e) {
      rethrow;
    }
  }

  /// Crear documento en users/
  Future<void> _createUserDocument({
    required String uid,
    required String email,
    required String fullName,
    required String phone,
    required String role,
  }) async {
    await _firestore.collection(FirebaseConfig.usersCollection).doc(uid).set({
      'uid': uid,
      'role': role,
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'photoUrl': null,
      'createdAt': FieldValue.serverTimestamp(),
      'lastLogin': FieldValue.serverTimestamp(),
      'status': FirebaseConfig.statusActive,
      'trustScore': 50, // Score inicial
    });
  }

  /// Crear documento en technicians/
  Future<void> _createTechnicianDocument({
    required String uid,
    required String fullName,
    required String specialty,
  }) async {
    await _firestore.collection(FirebaseConfig.techniciansCollection).doc(uid).set({
      'userRef': 'users/$uid',
      'specialty': specialty,
      'yearsExperience': 0,
      'description': '',
      'profileCompleted': false, // Activa onboarding
      'verification': {
        'dniVerified': false,
        'dniNumberHash': null,
        'dniFrontPhoto': null,
        'dniBackPhoto': null,
        'selfiePhoto': null,
        'criminalRecord': FirebaseConfig.verificationPending,
        'verifiedAt': null,
      },
      'serviceArea': null, // Se completa en onboarding
      'pricing': null, // Se completa en onboarding
      'payment': null, // Se completa en onboarding
      'availability': {},
      'badges': [],
      'portfolio': [],
      'rating': {
        'average': 0.0,
        'totalReviews': 0,
      },
      'availabilityStatus': FirebaseConfig.availabilityOffline,
      'addresses': [], // Se completa en onboarding
      'earnings': {
        'today': 0.0,
        'week': 0.0,
        'month': 0.0,
      },
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Crear documento en clients/
  Future<void> _createClientDocument({required String uid}) async {
    await _firestore.collection(FirebaseConfig.clientsCollection).doc(uid).set({
      'userRef': 'users/$uid',
      'addresses': [],
      'favoritesTechnicians': [],
      'totalRequests': 0,
      'profileCompleted': false, // Activa onboarding
      'paymentMethods': [],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Inicio de sesión con email y contraseña
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Actualizar lastLogin
      await _firestore
          .collection(FirebaseConfig.usersCollection)
          .doc(credential.user!.uid)
          .update({'lastLogin': FieldValue.serverTimestamp()});

      return credential;
    } catch (e) {
      rethrow;
    }
  }

  /// Cerrar sesión
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Obtener datos del usuario desde Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.usersCollection)
          .doc(uid)
          .get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  /// Obtener datos del técnico
  Future<Map<String, dynamic>?> getTechnicianData(String uid) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.techniciansCollection)
          .doc(uid)
          .get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  /// Obtener datos del cliente
  Future<Map<String, dynamic>?> getClientData(String uid) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.clientsCollection)
          .doc(uid)
          .get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  /// Obtener rol del usuario
  Future<String?> getUserRole(String uid) async {
    try {
      final userData = await getUserData(uid);
      return userData?['role'] as String?;
    } catch (e) {
      return null;
    }
  }

  /// Recuperar contraseña
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Actualizar perfil del usuario
  Future<void> updateUserProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    await _firestore
        .collection(FirebaseConfig.usersCollection)
        .doc(uid)
        .update(data);
  }

  /// Actualizar perfil del técnico
  Future<void> updateTechnicianProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(uid)
        .update(data);
  }

  /// Verificar si el email existe
  Future<bool> emailExists(String email) async {
    try {
      final methods = await _auth.fetchSignInMethodsForEmail(email);
      return methods.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // ========== MÉTODOS CON MODELOS (Type-Safe) ==========

  /// Obtener usuario como modelo
  Future<UserModel?> getUserModel(String uid) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.usersCollection)
          .doc(uid)
          .get();
      
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } catch (e) {
      return null;
    }
  }

  /// Obtener técnico como modelo
  Future<TechnicianModel?> getTechnicianModel(String uid) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.techniciansCollection)
          .doc(uid)
          .get();
      
      if (!doc.exists) return null;
      return TechnicianModel.fromFirestore(doc);
    } catch (e) {
      return null;
    }
  }

  /// Obtener cliente como modelo
  Future<ClientModel?> getClientModel(String uid) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.clientsCollection)
          .doc(uid)
          .get();
      
      if (!doc.exists) return null;
      return ClientModel.fromFirestore(doc);
    } catch (e) {
      return null;
    }
  }

  /// Actualizar usuario usando modelo
  Future<void> updateUserModel(UserModel user) async {
    await _firestore
        .collection(FirebaseConfig.usersCollection)
        .doc(user.uid)
        .update(user.toMap());
  }

  /// Actualizar técnico usando modelo
  Future<void> updateTechnicianModel(TechnicianModel technician) async {
    await _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technician.uid)
        .update(technician.toMap());
  }

  /// Actualizar cliente usando modelo
  Future<void> updateClientModel(ClientModel client) async {
    await _firestore
        .collection(FirebaseConfig.clientsCollection)
        .doc(client.uid)
        .update(client.toMap());
  }
}
