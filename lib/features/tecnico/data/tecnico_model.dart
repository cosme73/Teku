/*
import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo específico para Técnicos
class TecnicoModel {
  final String id;
  final String userId; // Referencia a users collection
  final String especialidad;
  final int anosExperiencia;
  final String? descripcion;
  final List<String> fotosPortafolio;
  final bool dniVerificado;
  final bool antecedentesVerificados;
  final double calificacionPromedio;
  final int totalTrabajos;
  final bool disponible;
  final GeoPoint? ubicacion;

  TecnicoModel({
    required this.id,
    required this.userId,
    required this.especialidad,
    this.anosExperiencia = 0,
    this.descripcion,
    this.fotosPortafolio = const [],
    this.dniVerificado = false,
    this.antecedentesVerificados = false,
    this.calificacionPromedio = 0.0,
    this.totalTrabajos = 0,
    this.disponible = true,
    this.ubicacion,
  });

  factory TecnicoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TecnicoModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      especialidad: data['especialidad'] ?? '',
      anosExperiencia: data['anosExperiencia'] ?? 0,
      descripcion: data['descripcion'],
      fotosPortafolio: List<String>.from(data['fotosPortafolio'] ?? []),
      dniVerificado: data['dniVerificado'] ?? false,
      antecedentesVerificados: data['antecedentesVerificados'] ?? false,
      calificacionPromedio: (data['calificacionPromedio'] ?? 0.0).toDouble(),
      totalTrabajos: data['totalTrabajos'] ?? 0,
      disponible: data['disponible'] ?? true,
      ubicacion: data['ubicacion'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'especialidad': especialidad,
      'anosExperiencia': anosExperiencia,
      'descripcion': descripcion,
      'fotosPortafolio': fotosPortafolio,
      'dniVerificado': dniVerificado,
      'antecedentesVerificados': antecedentesVerificados,
      'calificacionPromedio': calificacionPromedio,
      'totalTrabajos': totalTrabajos,
      'disponible': disponible,
      'ubicacion': ubicacion,
    };
  }
}

*/