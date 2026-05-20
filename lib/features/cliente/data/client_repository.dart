import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/firebase/firebase_config.dart';
import '../../../core/services/location_service.dart';
import '../../auth/data/client_model.dart';
import '../../auth/data/technician_model.dart';

/// Repositorio de cliente
/// Maneja toda la lógica de datos del cliente
class ClientRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final LocationService _locationService = LocationService();

  // ==========================================
  // GESTIÓN DE PERFIL DE CLIENTE
  // ==========================================

  /// Obtener perfil de cliente por ID
  Future<ClientModel?> getClientById(String clientId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConfig.clientsCollection)
          .doc(clientId)
          .get();

      if (!doc.exists) return null;
      return ClientModel.fromFirestore(doc);
    } catch (e) {
      print('Error obteniendo cliente: $e');
      rethrow;
    }
  }

  /// Stream en tiempo real del cliente
  Stream<ClientModel?> getClientStream(String clientId) {
    return _firestore
        .collection(FirebaseConfig.clientsCollection)
        .doc(clientId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return ClientModel.fromFirestore(doc);
    });
  }

  /// Crear perfil de cliente inicial (después del registro)
  Future<void> createClientProfile(String uid) async {
    try {
      final clientData = ClientModel(
        uid: uid,
        userRef: 'users/$uid',
        profileCompleted: false,
        addresses: [],
        paymentMethods: [],
        favoritesTechnicians: [],
        totalRequests: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection(FirebaseConfig.clientsCollection)
          .doc(uid)
          .set(clientData.toMap());
    } catch (e) {
      print('Error creando perfil de cliente: $e');
      rethrow;
    }
  }

  /// Actualizar perfil completo
  Future<void> updateClientProfile(ClientModel client) async {
    try {
      await _firestore
          .collection(FirebaseConfig.clientsCollection)
          .doc(client.uid)
          .update(client.toMap());
    } catch (e) {
      print('Error actualizando perfil: $e');
      rethrow;
    }
  }

  /// Actualizar campos específicos del perfil
  Future<void> updateClientFields({
    required String clientId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore
          .collection(FirebaseConfig.clientsCollection)
          .doc(clientId)
          .update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error actualizando campos del cliente: $e');
      rethrow;
    }
  }

  /// Marcar perfil como completado (después del onboarding)
  Future<void> markProfileAsCompleted(String clientId) async {
    try {
      await _firestore
          .collection(FirebaseConfig.clientsCollection)
          .doc(clientId)
          .update({
        'profileCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error marcando perfil como completado: $e');
      rethrow;
    }
  }

  // ==========================================
  // GESTIÓN DE DIRECCIONES
  // ==========================================

  /// Agregar dirección
  Future<void> addAddress(String clientId, AddressData address) async {
    try {
      final client = await getClientById(clientId);
      if (client == null) return;

      final addresses = List<AddressData>.from(client.addresses);
      
      // Si es la primera dirección o se marca como default, desmarcar otras
      if (address.isDefault || addresses.isEmpty) {
        for (var i = 0; i < addresses.length; i++) {
          addresses[i] = AddressData(
            id: addresses[i].id,
            alias: addresses[i].alias,
            street: addresses[i].street,
            city: addresses[i].city,
            district: addresses[i].district,
            reference: addresses[i].reference,
            lat: addresses[i].lat,
            lng: addresses[i].lng,
            isDefault: false,
          );
        }
      }

      addresses.add(address);

      await _firestore
          .collection(FirebaseConfig.clientsCollection)
          .doc(clientId)
          .update({
        'addresses': addresses.map((a) => a.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error agregando dirección: $e');
      rethrow;
    }
  }

  /// Agregar método de pago
  Future<void> addPaymentMethod(String clientId, PaymentMethodData payment) async {
    try {
      final client = await getClientById(clientId);
      if (client == null) return;

      final methods = List<PaymentMethodData>.from(client.paymentMethods);
      
      // Si es el primer método o se marca como default, desmarcar otros
      if (payment.isDefault || methods.isEmpty) {
        for (var i = 0; i < methods.length; i++) {
          methods[i] = PaymentMethodData(
            id: methods[i].id,
            type: methods[i].type,
            number: methods[i].number,
            cardToken: methods[i].cardToken,
            isDefault: false,
          );
        }
      }

      methods.add(payment);

      await _firestore
          .collection(FirebaseConfig.clientsCollection)
          .doc(clientId)
          .update({
        'paymentMethods': methods.map((m) => m.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error agregando método de pago: $e');
      rethrow;
    }
  }

  // ==========================================
  // BÚSQUEDA DE TÉCNICOS
  // ==========================================

  /// Obtener técnicos cercanos a una ubicación
  Future<List<TechnicianModel>> getTechniciansNearby({
    required LatLng userLocation,
    double radiusKm = 10.0,
    String? specialty,
  }) async {
    try {
      Query query = _firestore.collection(FirebaseConfig.techniciansCollection)
          .where('profileCompleted', isEqualTo: true)
          .where('availabilityStatus', isEqualTo: 'available');

      if (specialty != null) {
        query = query.where('specialty', isEqualTo: specialty);
      }

      final snapshot = await query.get();
      
      final technicians = snapshot.docs
          .map((doc) => TechnicianModel.fromFirestore(doc))
          .where((tech) {
            if (!tech.hasAddresses) return false;
            
            final primaryAddr = tech.primaryAddress;
            if (primaryAddr == null) return false;
            
            final techLocation = LatLng(primaryAddr.lat, primaryAddr.lng);
            final distance = _locationService.calculateDistance(userLocation, techLocation);
            
            return distance <= radiusKm;
          })
          .toList();

      // Ordenar por distancia
      technicians.sort((a, b) {
        final addrA = a.primaryAddress;
        final addrB = b.primaryAddress;
        if (addrA == null || addrB == null) return 0;
        
        final distA = _locationService.calculateDistance(
          userLocation, 
          LatLng(addrA.lat, addrA.lng),
        );
        final distB = _locationService.calculateDistance(
          userLocation, 
          LatLng(addrB.lat, addrB.lng),
        );
        return distA.compareTo(distB);
      });

      return technicians;
    } catch (e) {
      print('Error obteniendo técnicos cercanos: $e');
      rethrow;
    }
  }

  /// Obtener técnicos recomendados
  Future<List<TechnicianModel>> getRecommendedTechnicians({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseConfig.techniciansCollection)
          .where('profileCompleted', isEqualTo: true)
          .where('verification.isVerified', isEqualTo: true)
          .orderBy('ratings.average', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => TechnicianModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error obteniendo técnicos recomendados: $e');
      rethrow;
    }
  }

  /// Obtener técnicos por especialidad
  Future<List<TechnicianModel>> getTechniciansBySpecialty(String specialty) async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseConfig.techniciansCollection)
          .where('profileCompleted', isEqualTo: true)
          .where('specialty', isEqualTo: specialty)
          .orderBy('ratings.average', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => TechnicianModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error obteniendo técnicos por especialidad: $e');
      rethrow;
    }
  }

  // ==========================================
  // SERVICIOS Y CATEGORÍAS
  // ==========================================

  /// Obtener todas las categorías de servicios
  Future<List<Map<String, dynamic>>> getServiceCategories() async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseConfig.servicesCollection)
          .where('isActive', isEqualTo: true)
          .orderBy('order')
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Error obteniendo categorías: $e');
      rethrow;
    }
  }

  // ==========================================
  // BANNERS PROMOCIONALES
  // ==========================================

  /// Obtener banners activos
  Future<List<Map<String, dynamic>>> getActiveBanners() async {
    try {
      final now = Timestamp.now();
      
      final snapshot = await _firestore
          .collection(FirebaseConfig.adsCollection)
          .where('isActive', isEqualTo: true)
          .where('startDate', isLessThanOrEqualTo: now)
          .where('endDate', isGreaterThanOrEqualTo: now)
          .orderBy('startDate')
          .orderBy('priority')
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Error obteniendo banners: $e');
      rethrow;
    }
  }

  // ==========================================
  // FAVORITOS
  // ==========================================

  /// Agregar técnico a favoritos
  Future<void> addToFavorites(String clientId, String technicianId) async {
    try {
      await _firestore
          .collection(FirebaseConfig.clientsCollection)
          .doc(clientId)
          .update({
        'favoritesTechnicians': FieldValue.arrayUnion([technicianId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error agregando a favoritos: $e');
      rethrow;
    }
  }

  /// Remover técnico de favoritos
  Future<void> removeFromFavorites(String clientId, String technicianId) async {
    try {
      await _firestore
          .collection(FirebaseConfig.clientsCollection)
          .doc(clientId)
          .update({
        'favoritesTechnicians': FieldValue.arrayRemove([technicianId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error removiendo de favoritos: $e');
      rethrow;
    }
  }
}
