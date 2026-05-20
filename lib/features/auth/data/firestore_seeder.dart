import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/firebase/firebase_config.dart';

/// Script para poblar Firestore con datos de ejemplo
/// Ejecutar una sola vez para inicializar la base de datos
class FirestoreSeeder {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Ejecutar todo el proceso de seeding
  Future<void> seedAll() async {
    print('🌱 Iniciando población de Firestore...\n');

    try {
      // 1. Crear usuarios de prueba
      print('👥 Creando usuarios de prueba...');
      final technicianIds = await _createTestUsers();
      print('✅ Usuarios creados: ${technicianIds.length}\n');

      // 2. Crear perfiles de técnicos
      print('🛠️ Creando perfiles de técnicos...');
      await _createTechnicians(technicianIds);
      print('✅ Técnicos creados\n');

      // 3. Crear categorías de servicios
      print('📦 Creando categorías de servicios...');
      await _createServices();
      print('✅ Servicios creados\n');

      // 4. Crear banners promocionales
      print('🎯 Creando banners promocionales...');
      await _createAds();
      print('✅ Banners creados\n');

      print('🎉 ¡Población completada exitosamente!');
    } catch (e) {
      print('❌ Error durante la población: $e');
      rethrow;
    }
  }

  /// Crear usuarios de prueba (técnicos)
  Future<List<String>> _createTestUsers() async {
    final technicians = [
      {
        'email': 'carlos.mendoza@test.com',
        'password': 'Test123456',
        'fullName': 'Carlos Mendoza',
        'phone': '+51987654321',
        'specialty': 'Electricista',
      },
      {
        'email': 'ana.lopez@test.com',
        'password': 'Test123456',
        'fullName': 'Ana López',
        'phone': '+51987654322',
        'specialty': 'Plomería',
      },
      {
        'email': 'roberto.silva@test.com',
        'password': 'Test123456',
        'fullName': 'Roberto Silva',
        'phone': '+51987654323',
        'specialty': 'Carpintería',
      },
    ];

    final List<String> userIds = [];

    for (var tech in technicians) {
      try {
        // Crear usuario en Firebase Auth
        final userCredential = await _auth.createUserWithEmailAndPassword(
          email: tech['email'] as String,
          password: tech['password'] as String,
        );

        final uid = userCredential.user!.uid;
        userIds.add(uid);

        // Crear documento en users collection
        await _firestore.collection(FirebaseConfig.usersCollection).doc(uid).set({
          'uid': uid,
          'email': tech['email'],
          'fullName': tech['fullName'],
          'phone': tech['phone'],
          'role': FirebaseConfig.roleTechnician,
          'photoURL': 'https://i.pravatar.cc/150?u=${tech['email']}',
          'status': FirebaseConfig.statusActive,
          'trustScore': 0.90 + (userIds.length * 0.03),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        print('  ✓ ${tech['fullName']} (${tech['email']})');
      } catch (e) {
        if (e.toString().contains('email-already-in-use')) {
          print('  ⚠ ${tech['email']} ya existe, usando cuenta existente');
          // Intentar obtener el UID del usuario existente
          final users = await _firestore
              .collection(FirebaseConfig.usersCollection)
              .where('email', isEqualTo: tech['email'])
              .limit(1)
              .get();
          
          if (users.docs.isNotEmpty) {
            userIds.add(users.docs.first.id);
          }
        } else {
          print('  ✗ Error creando ${tech['email']}: $e');
        }
      }
    }

    // Cerrar sesión para no quedar autenticado
    await _auth.signOut();

    return userIds;
  }

  /// Crear perfiles de técnicos
  Future<void> _createTechnicians(List<String> technicianIds) async {
    final techniciansData = [
      {
        'specialty': 'Electricista',
        'experienceYears': 8,
        'district': 'Lima Centro',
        'ratings': {'average': 4.9, 'count': 127},
        'hourlyRate': 50.0,
      },
      {
        'specialty': 'Plomería',
        'experienceYears': 5,
        'district': 'San Isidro',
        'ratings': {'average': 4.8, 'count': 98},
        'hourlyRate': 45.0,
      },
      {
        'specialty': 'Carpintería',
        'experienceYears': 12,
        'district': 'Miraflores',
        'ratings': {'average': 4.7, 'count': 156},
        'hourlyRate': 60.0,
      },
    ];

    for (var i = 0; i < technicianIds.length && i < techniciansData.length; i++) {
      final uid = technicianIds[i];
      final data = techniciansData[i];

      await _firestore.collection(FirebaseConfig.techniciansCollection).doc(uid).set({
        'uid': uid,
        'specialty': data['specialty'],
        'experienceYears': data['experienceYears'],
        'serviceArea': {
          'district': data['district'],
          'province': 'Lima',
          'department': 'Lima',
          'maxRadius': 15,
        },
        'verification': {
          'isVerified': true,
          'dni': '${12345678 + i}',
          'dniVerifiedAt': FieldValue.serverTimestamp(),
          'badges': [
            FirebaseConfig.badgeDniVerified,
            FirebaseConfig.badgePhoneVerified,
          ],
        },
        'portfolio': [],
        'ratings': {
          'average': (data['ratings'] as Map)['average'],
          'count': (data['ratings'] as Map)['count'],
          'breakdown': {
            '5': ((data['ratings'] as Map)['count'] as int) - 17,
            '4': 15,
            '3': 2,
            '2': 0,
            '1': 0,
          },
        },
        'pricing': {
          'hourlyRate': data['hourlyRate'],
          'emergencyMultiplier': 1.5,
          'minimumCharge': (data['hourlyRate'] as double) * 1.6,
        },
        'availability': {
          'isAvailable': true,
          'schedule': {
            'monday': {'start': '08:00', 'end': '18:00'},
            'tuesday': {'start': '08:00', 'end': '18:00'},
            'wednesday': {'start': '08:00', 'end': '18:00'},
            'thursday': {'start': '08:00', 'end': '18:00'},
            'friday': {'start': '08:00', 'end': '18:00'},
            'saturday': {'start': '09:00', 'end': '14:00'},
            'sunday': null,
          },
        },
        'earnings': {
          'total': 10000.0 + (i * 2000),
          'thisMonth': 2000.0 + (i * 500),
          'pending': 400.0 + (i * 100),
        },
        'completedJobs': (data['ratings'] as Map)['count'],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('  ✓ Técnico ${data['specialty']} creado');
    }
  }

  /// Crear categorías de servicios
  Future<void> _createServices() async {
    final services = [
      {
        'id': 'electricidad',
        'name': 'Luz',
        'description': 'Servicios de electricidad',
        'icon': 'bolt',
        'color': '#FFA000',
        'order': 1,
      },
      {
        'id': 'plomeria',
        'name': 'Plomería',
        'description': 'Servicios de plomería y gasfitería',
        'icon': 'water_drop',
        'color': '#0288D1',
        'order': 2,
      },
      {
        'id': 'carpinteria',
        'name': 'Madera',
        'description': 'Carpintería y trabajos en madera',
        'icon': 'carpenter',
        'color': '#795548',
        'order': 3,
      },
      {
        'id': 'pintura',
        'name': 'Pintura',
        'description': 'Pintado de interiores y exteriores',
        'icon': 'format_paint',
        'color': '#E91E63',
        'order': 4,
      },
      {
        'id': 'limpieza',
        'name': 'Limpieza',
        'description': 'Servicios de limpieza profunda',
        'icon': 'cleaning_services',
        'color': '#00BCD4',
        'order': 5,
      },
      {
        'id': 'clima',
        'name': 'Clima',
        'description': 'Aire acondicionado y refrigeración',
        'icon': 'ac_unit',
        'color': '#2196F3',
        'order': 6,
      },
    ];

    for (var service in services) {
      await _firestore.collection(FirebaseConfig.servicesCollection).doc(service['id'] as String).set({
        'id': service['id'],
        'name': service['name'],
        'description': service['description'],
        'icon': service['icon'],
        'color': service['color'],
        'isActive': true,
        'order': service['order'],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('  ✓ ${service['name']}');
    }
  }

  /// Crear banners promocionales
  Future<void> _createAds() async {
    final ads = [
      {
        'id': 'promo_first_service',
        'type': 'firstService',
        'title': '¡25% OFF en tu primer servicio!',
        'subtitle': 'Usa el código TEKU25',
        'ctaText': 'Aprovechar ahora',
        'priority': 1,
      },
      {
        'id': 'alert_verification',
        'type': 'alert',
        'title': 'Nuevas medidas de seguridad',
        'subtitle': 'Todos los técnicos verificados con DNI',
        'ctaText': 'Más información',
        'priority': 2,
      },
      {
        'id': 'seasonal_summer',
        'type': 'seasonal',
        'title': 'Especial de Verano',
        'subtitle': 'Mantenimiento de A/C con 20% OFF',
        'ctaText': 'Ver oferta',
        'priority': 3,
      },
    ];

    for (var ad in ads) {
      await _firestore.collection(FirebaseConfig.adsCollection).doc(ad['id'] as String).set({
        'id': ad['id'],
        'type': ad['type'],
        'title': ad['title'],
        'subtitle': ad['subtitle'],
        'ctaText': ad['ctaText'],
        'targetUrl': '/servicios',
        'isActive': true,
        'priority': ad['priority'],
        'startDate': Timestamp.fromDate(DateTime(2026, 1, 1)),
        'endDate': Timestamp.fromDate(DateTime(2026, 12, 31)),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('  ✓ ${ad['title']}');
    }
  }

  /// Limpiar todas las colecciones (usar con precaución)
  Future<void> clearAll() async {
    print('🗑️ Limpiando todas las colecciones...\n');

    final collections = [
      FirebaseConfig.servicesCollection,
      FirebaseConfig.adsCollection,
      FirebaseConfig.techniciansCollection,
    ];

    for (var collection in collections) {
      final snapshot = await _firestore.collection(collection).get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
      print('✓ Colección $collection limpiada');
    }

    print('\n✅ Limpieza completada');
  }
}
