
/*
import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de Servicio
class ServicioModel {
  final String id;
  final String clienteId;
  final String? tecnicoId;
  final String titulo;
  final String descripcion;
  final List<String> evidenciasFotos;
  final String? evidenciaVideo;
  final String estado; // pendiente, aceptado, en_progreso, completado, cancelado
  final DateTime fechaSolicitud;
  final DateTime? fechaCompletado;
  final GeoPoint ubicacion;
  final String direccion;

  ServicioModel({
    required this.id,
    required this.clienteId,
    this.tecnicoId,
    required this.titulo,
    required this.descripcion,
    this.evidenciasFotos = const [],
    this.evidenciaVideo,
    required this.estado,
    required this.fechaSolicitud,
    this.fechaCompletado,
    required this.ubicacion,
    required this.direccion,
  });

  factory ServicioModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ServicioModel(
      id: doc.id,
      clienteId: data['clienteId'] ?? '',
      tecnicoId: data['tecnicoId'],
      titulo: data['titulo'] ?? '',
      descripcion: data['descripcion'] ?? '',
      evidenciasFotos: List<String>.from(data['evidenciasFotos'] ?? []),
      evidenciaVideo: data['evidenciaVideo'],
      estado: data['estado'] ?? 'pendiente',
      fechaSolicitud: (data['fechaSolicitud'] as Timestamp).toDate(),
      fechaCompletado: data['fechaCompletado'] != null
          ? (data['fechaCompletado'] as Timestamp).toDate()
          : null,
      ubicacion: data['ubicacion'],
      direccion: data['direccion'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'clienteId': clienteId,
      'tecnicoId': tecnicoId,
      'titulo': titulo,
      'descripcion': descripcion,
      'evidenciasFotos': evidenciasFotos,
      'evidenciaVideo': evidenciaVideo,
      'estado': estado,
      'fechaSolicitud': Timestamp.fromDate(fechaSolicitud),
      'fechaCompletado': fechaCompletado != null
          ? Timestamp.fromDate(fechaCompletado!)
          : null,
      'ubicacion': ubicacion,
      'direccion': direccion,
    };
  }
}


*/