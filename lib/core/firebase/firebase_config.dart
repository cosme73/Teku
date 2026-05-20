import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../firebase_options.dart';

/// Configuración de Firebase para TEKU
class FirebaseConfig {
  /// Inicializa Firebase
  static Future<void> initialize() async {
    await Firebase.
    initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Configuración de Firestore
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
    
    // TODO: Configurar Firebase Analytics
    // TODO: Configurar Firebase Crashlytics
  }

  // ========== Collections de Firestore ==========
  static const String usersCollection = 'users';
  static const String techniciansCollection = 'technicians';
  static const String clientsCollection = 'clients';
  static const String servicesCollection = 'services';
  static const String requestsCollection = 'requests';
  static const String escrowPaymentsCollection = 'escrow_payments';
  static const String reviewsCollection = 'reviews';
  static const String notificationsCollection = 'notifications';
  static const String adsCollection = 'ads';
  static const String adminCollection = 'admin';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';

  // ========== User Roles ==========
  static const String roleTechnician = 'technician';
  static const String roleClient = 'client';
  static const String roleBoth = 'both';
  static const String roleAdmin = 'admin';

  // ========== User Status ==========
  static const String statusActive = 'active';
  static const String statusSuspended = 'suspended';

  // ========== Verification Status ==========
  static const String verificationClean = 'clean';
  static const String verificationPending = 'pending';
  static const String verificationFailed = 'failed';

  // ========== Availability Status ==========
  static const String availabilityAvailable = 'available';
  static const String availabilityBusy = 'busy';
  static const String availabilityOffline = 'offline';

  // ========== Badges ==========
  static const String badgeDniVerified = 'dni_verificado';
  static const String badgePhoneVerified = 'phone_verified';
  static const String badgeCleanRecord = 'antecedentes_limpios';
  static const String badgeTopRated = 'top_rated';
  static const String badgeFastResponse = 'respuesta_rapida';
  static const String badgeReliable = 'confiable';

  // ========== Storage paths ==========
  static const String profilePhotosPath = 'profile_photos';
  static const String portfolioPath = 'portfolio';
  static const String evidencePath = 'evidence';
  static const String documentsPath = 'documents';
  static const String adsPath = 'ads';
}
