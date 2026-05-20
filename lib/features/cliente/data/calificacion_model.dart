/*import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de Calificación (Sistema 360°)
class CalificacionModel {
  final String id;
  final String servicioId;
  final String tecnicoId;
  final String clienteId;
  final double puntualidad;
  final double limpieza;
  final double calidad;
  final double promedioGeneral;
  final String? comentario;
  final DateTime fechaCalificacion;

  CalificacionModel({
    required this.id,
    required this.servicioId,
    required this.tecnicoId,
    required this.clienteId,
    required this.puntualidad,
    required this.limpieza,
    required this.calidad,
    required this.promedioGeneral,
    this.comentario,
    required this.fechaCalificacion,
  });

  factory CalificacionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CalificacionModel(
      id: doc.id,
      servicioId: data['servicioId'] ?? '',
      tecnicoId: data['tecnicoId'] ?? '',
      clienteId: data['clienteId'] ?? '',
      puntualidad: (data['puntualidad'] ?? 0.0).toDouble(),
      limpieza: (data['limpieza'] ?? 0.0).toDouble(),
      calidad: (data['calidad'] ?? 0.0).toDouble(),
      promedioGeneral: (data['promedioGeneral'] ?? 0.0).toDouble(),
      comentario: data['comentario'],
      fechaCalificacion: (data['fechaCalificacion'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'servicioId': servicioId,
      'tecnicoId': tecnicoId,
      'clienteId': clienteId,
      'puntualidad': puntualidad,
      'limpieza': limpieza,
      'calidad': calidad,
      'promedioGeneral': promedioGeneral,
      'comentario': comentario,
      'fechaCalificacion': Timestamp.fromDate(fechaCalificacion),
    };
  }

  /// Calcula el promedio general
  static double calcularPromedio(double puntualidad, double limpieza, double calidad) {
    return (puntualidad + limpieza + calidad) / 3;
  }
}
*/