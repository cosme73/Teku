import '../../../core/services/base_firestore_service.dart';
import '../../auth/data/client_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Servicio para la colección de clientes usando patrón Repository
class ClientFirestoreService extends BaseFirestoreService<ClientModel> {
  @override
  String get collectionName => 'clients';

  @override
  ClientModel fromMap(Map<String, dynamic> map, String id) {
    return ClientModel(
      uid: id,
      userRef: map['userRef'] ?? 'users/$id',
      profileCompleted: map['profileCompleted'] ?? false,
      addresses: (map['addresses'] as List<dynamic>?)
              ?.map((addr) => AddressData.fromMap(addr))
              .toList() ??
          [],
      paymentMethods: (map['paymentMethods'] as List<dynamic>?)
              ?.map((pm) => PaymentMethodData.fromMap(pm))
              .toList() ??
          [],
      favoritesTechnicians: List<String>.from(map['favoritesTechnicians'] ?? []),
      totalRequests: map['totalRequests'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  @override
  Map<String, dynamic> toMap(ClientModel model) {
    return model.toMap();
  }

  // Métodos específicos para clientes

  /// Obtener clientes con perfil completo
  Future<List<ClientModel>> getWithCompleteProfile({int? limit}) async {
    return getWhere(field: 'profileCompleted', isEqualTo: true, limit: limit);
  }

  /// Marcar perfil como completado
  Future<void> markProfileAsCompleted(String clientId) async {
    return updateFields(clientId, {'profileCompleted': true});
  }

  /// Actualizar foto de perfil
  Future<void> updatePhotoUrl(String clientId, String photoUrl) async {
    return updateFields(clientId, {'photoUrl': photoUrl});
  }

  /// Agregar nueva dirección
  Future<void> addAddress(String clientId, AddressData address) async {
    return updateFields(clientId, {
      'addresses': FieldValue.arrayUnion([address.toMap()])
    });
  }

  /// Actualizar dirección existente
  Future<void> updateAddress(
    String clientId,
    int addressIndex,
    AddressData newAddress,
  ) async {
    final client = await getById(clientId);
    if (client == null) throw Exception('Cliente no encontrado');

    final addresses = client.addresses;
    if (addressIndex >= addresses.length) {
      throw Exception('Índice de dirección inválido');
    }

    addresses[addressIndex] = newAddress;

    return updateFields(clientId, {
      'addresses': addresses.map((a) => a.toMap()).toList(),
    });
  }

  /// Eliminar dirección
  Future<void> removeAddress(String clientId, AddressData address) async {
    return updateFields(clientId, {
      'addresses': FieldValue.arrayRemove([address.toMap()])
    });
  }

  /// Agregar método de pago
  Future<void> addPaymentMethod(String clientId, PaymentMethodData method) async {
    return updateFields(clientId, {
      'paymentMethods': FieldValue.arrayUnion([method.toMap()])
    });
  }

  /// Eliminar método de pago
  Future<void> removePaymentMethod(
    String clientId,
    PaymentMethodData method,
  ) async {
    return updateFields(clientId, {
      'paymentMethods': FieldValue.arrayRemove([method.toMap()])
    });
  }

  /// Actualizar preferencias (usando campos directos)
  Future<void> updatePreferences(
    String clientId,
    Map<String, dynamic> preferences,
  ) async {
    // Como ClientModel no tiene preferences, guardamos directamente
    return updateFields(clientId, preferences);
  }

  /// Incrementar contador de servicios solicitados
  Future<void> incrementServicesRequested(String clientId) async {
    return updateFields(clientId, {
      'totalRequests': FieldValue.increment(1),
    });
  }

  /// Incrementar contador de servicios completados
  Future<void> incrementServicesCompleted(String clientId) async {
    return updateFields(clientId, {
      'totalServicesCompleted': FieldValue.increment(1),
    });
  }

  /// Agregar técnico a favoritos
  Future<void> addFavoriteTechnician(String clientId, String technicianId) async {
    return updateFields(clientId, {
      'favoritesTechnicians': FieldValue.arrayUnion([technicianId])
    });
  }

  /// Eliminar técnico de favoritos
  Future<void> removeFavoriteTechnician(
    String clientId,
    String technicianId,
  ) async {
    return updateFields(clientId, {
      'favoritesTechnicians': FieldValue.arrayRemove([technicianId])
    });
  }

  /// Obtener distrito preferido (primera dirección)
  Future<String?> getPreferredDistrict(String clientId) async {
    final client = await getById(clientId);
    if (client == null || client.addresses.isEmpty) return null;
    return client.addresses.first.district;
  }

  /// Verificar si cliente tiene perfil completo
  Future<bool> hasCompleteProfile(String clientId) async {
    final client = await getById(clientId);
    return client?.profileCompleted ?? false;
  }

  /// Actualizar campos parciales del cliente
  Future<void> updateClientFields(
    String clientId,
    Map<String, dynamic> fields,
  ) async {
    return updateFields(clientId, fields);
  }

  /// Obtener clientes activos (con al menos un servicio)
  Future<List<Map<String, dynamic>>> getActiveClients({int limit = 50}) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .where('totalRequests', isGreaterThan: 0)
          .orderBy('totalRequests', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      throw Exception('Error obteniendo clientes activos: $e');
    }
  }

  /// Buscar clientes por distrito
  Future<List<Map<String, dynamic>>> searchByDistrict(
    String district, {
    int limit = 20,
  }) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .where('addresses', isNotEqualTo: [])
          .limit(limit * 2) // Obtenemos más para filtrar luego
          .get();

      // Filtrar clientes que tengan el distrito en alguna dirección
      final filtered = snapshot.docs.where((doc) {
        final addresses = doc.data()['addresses'] as List<dynamic>? ?? [];
        return addresses.any(
          (addr) => addr['district'] == district,
        );
      }).take(limit).toList();

      return filtered
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      throw Exception('Error buscando clientes por distrito: $e');
    }
  }
}
