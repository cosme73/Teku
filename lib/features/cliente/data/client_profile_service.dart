import 'package:cloud_firestore/cloud_firestore.dart';
import '../../auth/data/user_model.dart';
import '../../auth/data/client_model.dart';

/// Servicio para manejar los datos del perfil del cliente
class ClientProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Obtener datos completos del usuario y cliente
  Future<Map<String, dynamic>> getProfileData(String userId) async {
    try {
      // Obtener datos de users/
      final userDoc = await _firestore.collection('users').doc(userId).get();
      
      // Obtener datos de clients/
      final clientDoc = await _firestore.collection('clients').doc(userId).get();

      if (!userDoc.exists) {
        throw Exception('Usuario no encontrado');
      }

      final userModel = UserModel.fromFirestore(userDoc);
      final clientModel = clientDoc.exists 
          ? ClientModel.fromFirestore(clientDoc)
          : null;

      return {
        'user': userModel,
        'client': clientModel,
      };
    } catch (e) {
      print('Error obteniendo datos del perfil: $e');
      rethrow;
    }
  }

  /// Actualizar foto de perfil
  Future<void> updateProfilePhoto(String userId, String photoUrl) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'photoUrl': photoUrl,
      });
    } catch (e) {
      print('Error actualizando foto de perfil: $e');
      rethrow;
    }
  }

  /// Actualizar datos personales
  Future<void> updatePersonalData(
    String userId, {
    String? fullName,
    String? phone,
  }) async {
    try {
      final updates = <String, dynamic>{};
      
      if (fullName != null) updates['fullName'] = fullName;
      if (phone != null) updates['phone'] = phone;

      if (updates.isNotEmpty) {
        await _firestore.collection('users').doc(userId).update(updates);
      }
    } catch (e) {
      print('Error actualizando datos personales: $e');
      rethrow;
    }
  }

  /// Agregar dirección
  Future<void> addAddress(String userId, AddressData address) async {
    try {
      final clientDoc = _firestore.collection('clients').doc(userId);
      
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(clientDoc);
        
        if (!snapshot.exists) {
          throw Exception('Cliente no encontrado');
        }

        final clientData = snapshot.data()!;
        final addresses = (clientData['addresses'] as List<dynamic>?)
                ?.map((item) => AddressData.fromMap(item))
                .toList() ??
            [];

        // Si es la primera dirección, marcarla como default
        final newAddress = addresses.isEmpty
            ? address.copyWith(isDefault: true)
            : address;

        addresses.add(newAddress);

        transaction.update(clientDoc, {
          'addresses': addresses.map((addr) => addr.toMap()).toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      print('Error agregando dirección: $e');
      rethrow;
    }
  }

  /// Actualizar dirección
  Future<void> updateAddress(String userId, AddressData address) async {
    try {
      final clientDoc = _firestore.collection('clients').doc(userId);
      
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(clientDoc);
        
        if (!snapshot.exists) {
          throw Exception('Cliente no encontrado');
        }

        final clientData = snapshot.data()!;
        final addresses = (clientData['addresses'] as List<dynamic>?)
                ?.map((item) => AddressData.fromMap(item))
                .toList() ??
            [];

        final index = addresses.indexWhere((a) => a.id == address.id);
        if (index == -1) {
          throw Exception('Dirección no encontrada');
        }

        addresses[index] = address;

        transaction.update(clientDoc, {
          'addresses': addresses.map((addr) => addr.toMap()).toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      print('Error actualizando dirección: $e');
      rethrow;
    }
  }

  /// Eliminar dirección
  Future<void> deleteAddress(String userId, String addressId) async {
    try {
      final clientDoc = _firestore.collection('clients').doc(userId);
      
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(clientDoc);
        
        if (!snapshot.exists) {
          throw Exception('Cliente no encontrado');
        }

        final clientData = snapshot.data()!;
        final addresses = (clientData['addresses'] as List<dynamic>?)
                ?.map((item) => AddressData.fromMap(item))
                .toList() ??
            [];

        addresses.removeWhere((a) => a.id == addressId);

        transaction.update(clientDoc, {
          'addresses': addresses.map((addr) => addr.toMap()).toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      print('Error eliminando dirección: $e');
      rethrow;
    }
  }

  /// Agregar método de pago
  Future<void> addPaymentMethod(String userId, PaymentMethodData paymentMethod) async {
    try {
      final clientDoc = _firestore.collection('clients').doc(userId);
      
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(clientDoc);
        
        if (!snapshot.exists) {
          throw Exception('Cliente no encontrado');
        }

        final clientData = snapshot.data()!;
        final paymentMethods = (clientData['paymentMethods'] as List<dynamic>?)
                ?.map((item) => PaymentMethodData.fromMap(item))
                .toList() ??
            [];

        // Si es el primer método, marcarlo como default
        final newPaymentMethod = paymentMethods.isEmpty
            ? paymentMethod.copyWith(isDefault: true)
            : paymentMethod;

        paymentMethods.add(newPaymentMethod);

        transaction.update(clientDoc, {
          'paymentMethods': paymentMethods.map((pm) => pm.toMap()).toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      print('Error agregando método de pago: $e');
      rethrow;
    }
  }

  /// Establecer método de pago default
  Future<void> setDefaultPaymentMethod(String userId, String paymentMethodId) async {
    try {
      final clientDoc = _firestore.collection('clients').doc(userId);
      
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(clientDoc);
        
        if (!snapshot.exists) {
          throw Exception('Cliente no encontrado');
        }

        final clientData = snapshot.data()!;
        final paymentMethods = (clientData['paymentMethods'] as List<dynamic>?)
                ?.map((item) => PaymentMethodData.fromMap(item))
                .toList() ??
            [];

        // Remover default de todos
        for (int i = 0; i < paymentMethods.length; i++) {
          paymentMethods[i] = paymentMethods[i].copyWith(isDefault: false);
        }

        // Establecer nuevo default
        final index = paymentMethods.indexWhere((pm) => pm.id == paymentMethodId);
        if (index != -1) {
          paymentMethods[index] = paymentMethods[index].copyWith(isDefault: true);
        }

        transaction.update(clientDoc, {
          'paymentMethods': paymentMethods.map((pm) => pm.toMap()).toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      print('Error estableciendo método de pago default: $e');
      rethrow;
    }
  }

  /// Eliminar método de pago
  Future<void> deletePaymentMethod(String userId, String paymentMethodId) async {
    try {
      final clientDoc = _firestore.collection('clients').doc(userId);
      
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(clientDoc);
        
        if (!snapshot.exists) {
          throw Exception('Cliente no encontrado');
        }

        final clientData = snapshot.data()!;
        final paymentMethods = (clientData['paymentMethods'] as List<dynamic>?)
                ?.map((item) => PaymentMethodData.fromMap(item))
                .toList() ??
            [];

        paymentMethods.removeWhere((pm) => pm.id == paymentMethodId);

        transaction.update(clientDoc, {
          'paymentMethods': paymentMethods.map((pm) => pm.toMap()).toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      print('Error eliminando método de pago: $e');
      rethrow;
    }
  }
}

// Extensiones para copyWith de AddressData y PaymentMethodData
extension AddressDataExtension on AddressData {
  AddressData copyWith({
    String? id,
    String? alias,
    String? street,
    String? city,
    String? district,
    String? reference,
    double? lat,
    double? lng,
    bool? isDefault,
  }) {
    return AddressData(
      id: id ?? this.id,
      alias: alias ?? this.alias,
      street: street ?? this.street,
      city: city ?? this.city,
      district: district ?? this.district,
      reference: reference ?? this.reference,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

extension PaymentMethodDataExtension on PaymentMethodData {
  PaymentMethodData copyWith({
    String? id,
    String? type,
    String? number,
    String? cardToken,
    bool? isDefault,
  }) {
    return PaymentMethodData(
      id: id ?? this.id,
      type: type ?? this.type,
      number: number ?? this.number,
      cardToken: cardToken ?? this.cardToken,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
