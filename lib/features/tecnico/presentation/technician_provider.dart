import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firebase_config.dart';
import '../../auth/data/technician_model.dart';

/// Provider para manejar el estado y datos del técnico
class TechnicianProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  TechnicianModel? _currentTechnician;
  bool _isLoading = false;
  String? _error;
  StreamSubscription<DocumentSnapshot>? _technicianSubscription;

  TechnicianModel? get currentTechnician => _currentTechnician;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get availabilityStatus => _currentTechnician?.availabilityStatus ?? 'offline';

  @override
  void dispose() {
    _technicianSubscription?.cancel();
    super.dispose();
  }

  /// Cargar datos del técnico
  Future<void> loadTechnicianData(String technicianId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final doc = await _firestore
          .collection(FirebaseConfig.techniciansCollection)
          .doc(technicianId)
          .get();

      if (doc.exists) {
        _currentTechnician = TechnicianModel.fromFirestore(doc);
      } else {
        _error = 'Técnico no encontrado';
      }
    } catch (e) {
      _error = 'Error al cargar datos: $e';
      print('Error loading technician data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Iniciar listener en tiempo real del técnico
  void startListeningToTechnician(String technicianId) {
    // Cancelar listener anterior si existe
    _technicianSubscription?.cancel();
    
    _technicianSubscription = _firestore
        .collection(FirebaseConfig.techniciansCollection)
        .doc(technicianId)
        .snapshots()
        .listen(
      (doc) {
        if (doc.exists) {
          _currentTechnician = TechnicianModel.fromFirestore(doc);
          _error = null;
          notifyListeners();
        } else {
          _error = 'Técnico no encontrado';
          notifyListeners();
        }
      },
      onError: (error) {
        _error = 'Error en conexión: $error';
        print('Error in technician stream: $error');
        notifyListeners();
      },
    );
  }

  /// Actualizar estado de disponibilidad
  Future<bool> updateAvailabilityStatus(String technicianId, String status) async {
    if (!['available', 'busy', 'offline'].contains(status)) {
      _error = 'Estado inválido';
      return false;
    }

    try {
      await _firestore
          .collection(FirebaseConfig.techniciansCollection)
          .doc(technicianId)
          .update({
        'availabilityStatus': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Actualizar estado local - el timestamp lo maneja Firebase
      if (_currentTechnician != null) {
        _currentTechnician = _currentTechnician!.copyWith(
          availabilityStatus: status,
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      _error = 'Error al actualizar estado: $e';
      print('Error updating availability status: $e');
      return false;
    }
  }

  /// Limpiar datos
  void clear() {
    _currentTechnician = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
