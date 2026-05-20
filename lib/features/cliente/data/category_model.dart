import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo para categorías de servicio dinámicas
/// Permite agregar nuevas categorías sin modificar código
class ServiceCategory {
  final String id;
  final String name; // "Luz y Electricidad", "Plomería", etc.
  final String description;
  final String iconName; // Material icon name
  final List<String> relatedSpecialties; // Especialidades que cubren esta categoría
  final bool isActive;
  final int order; // Para ordenar en UI
  final String? imageUrl; // Opcional: imagen personalizada
  final DateTime createdAt;
  final DateTime updatedAt;

  ServiceCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.iconName,
    required this.relatedSpecialties,
    this.isActive = true,
    required this.order,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Crear desde Firestore
  factory ServiceCategory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ServiceCategory(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      iconName: data['iconName'] ?? 'build',
      relatedSpecialties: List<String>.from(data['relatedSpecialties'] ?? []),
      isActive: data['isActive'] ?? true,
      order: data['order'] ?? 0,
      imageUrl: data['imageUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Crear desde Map
  factory ServiceCategory.fromMap(Map<String, dynamic> map, String id) {
    return ServiceCategory(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      iconName: map['iconName'] ?? 'build',
      relatedSpecialties: List<String>.from(map['relatedSpecialties'] ?? []),
      isActive: map['isActive'] ?? true,
      order: map['order'] ?? 0,
      imageUrl: map['imageUrl'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convertir a Map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'iconName': iconName,
      'relatedSpecialties': relatedSpecialties,
      'isActive': isActive,
      'order': order,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

/// Ejemplos de categorías predefinidas para seeder
class DefaultCategories {
  static List<Map<String, dynamic>> get categories => [
        {
          'name': 'Luz y Electricidad',
          'description': 'Instalaciones eléctricas, reparaciones y mantenimiento',
          'iconName': 'electrical_services',
          'relatedSpecialties': ['Electricista', 'Técnico Eléctrico'],
          'isActive': true,
          'order': 1,
        },
        {
          'name': 'Plomería y Gasfitería',
          'description': 'Instalación y reparación de tuberías, desagües y sanitarios',
          'iconName': 'plumbing',
          'relatedSpecialties': ['Plomero', 'Gasfitero'],
          'isActive': true,
          'order': 2,
        },
        {
          'name': 'Pintura y Acabados',
          'description': 'Pintado de interiores, exteriores y acabados',
          'iconName': 'format_paint',
          'relatedSpecialties': ['Pintor', 'Pintor de Interiores'],
          'isActive': true,
          'order': 3,
        },
        {
          'name': 'Carpintería',
          'description': 'Muebles, puertas, ventanas y trabajos en madera',
          'iconName': 'carpenter',
          'relatedSpecialties': ['Carpintero', 'Ebanista'],
          'isActive': true,
          'order': 4,
        },
        {
          'name': 'Aire Acondicionado',
          'description': 'Instalación, mantenimiento y reparación de sistemas de climatización',
          'iconName': 'ac_unit',
          'relatedSpecialties': ['Técnico de Refrigeración', 'Técnico HVAC'],
          'isActive': true,
          'order': 5,
        },
        {
          'name': 'Cerrajería',
          'description': 'Llaves, cerraduras, puertas de seguridad',
          'iconName': 'key',
          'relatedSpecialties': ['Cerrajero'],
          'isActive': true,
          'order': 6,
        },
        {
          'name': 'Vidriería',
          'description': 'Instalación y reparación de vidrios y espejos',
          'iconName': 'window',
          'relatedSpecialties': ['Vidriero'],
          'isActive': true,
          'order': 7,
        },
        {
          'name': 'Albañilería',
          'description': 'Construcción, remodelación y trabajos en concreto',
          'iconName': 'construction',
          'relatedSpecialties': ['Albañil', 'Maestro de Obra'],
          'isActive': true,
          'order': 8,
        },
      ];
}
