/*
import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de Pago (Sistema Escrow)
class PagoModel {
  final String id;
  final String servicioId;
  final String clienteId;
  final String tecnicoId;
  final double monto;
  final String estado; // retenido, liberado, reembolsado
  final String metodoPago; // yape, plin, tarjeta
  final DateTime fechaPago;
  final DateTime? fechaLiberacion;
  final String? transaccionId;

  PagoModel({
    required this.id,
    required this.servicioId,
    required this.clienteId,
    required this.tecnicoId,
    required this.monto,
    required this.estado,
    required this.metodoPago,
    required this.fechaPago,
    this.fechaLiberacion,
    this.transaccionId,
  });

  factory PagoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PagoModel(
      id: doc.id,
      servicioId: data['servicioId'] ?? '',
      clienteId: data['clienteId'] ?? '',
      tecnicoId: data['tecnicoId'] ?? '',
      monto: (data['monto'] ?? 0.0).toDouble(),
      estado: data['estado'] ?? 'retenido',
      metodoPago: data['metodoPago'] ?? '',
      fechaPago: (data['fechaPago'] as Timestamp).toDate(),
      fechaLiberacion: data['fechaLiberacion'] != null
          ? (data['fechaLiberacion'] as Timestamp).toDate()
          : null,
      transaccionId: data['transaccionId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'servicioId': servicioId,
      'clienteId': clienteId,
      'tecnicoId': tecnicoId,
      'monto': monto,
      'estado': estado,
      'metodoPago': metodoPago,
      'fechaPago': Timestamp.fromDate(fechaPago),
      'fechaLiberacion': fechaLiberacion != null
          ? Timestamp.fromDate(fechaLiberacion!)
          : null,
      'transaccionId': transaccionId,
    };
  }
}

*/