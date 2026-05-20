import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de usuario base (colección users/)
class UserModel {
  final String uid;
  final String role; // 'technician', 'client', 'both'
  final String fullName;
  final String phone;
  final String email;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime lastLogin;
  final String status; // 'active', 'suspended'
  final int trustScore;

  UserModel({
    required this.uid,
    required this.role,
    required this.fullName,
    required this.phone,
    required this.email,
    this.photoUrl,
    required this.createdAt,
    required this.lastLogin,
    required this.status,
    required this.trustScore,
  });

  /// Crear desde Firestore
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      role: data['role'] ?? 'client',
      fullName: data['fullName'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'] ?? '',
      photoUrl: data['photoUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLogin: (data['lastLogin'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'active',
      trustScore: data['trustScore'] ?? 50,
    );
  }

  /// Crear desde Map (para testing o cache)
  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      role: data['role'] ?? 'client',
      fullName: data['fullName'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'] ?? '',
      photoUrl: data['photoUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLogin: (data['lastLogin'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'active',
      trustScore: data['trustScore'] ?? 50,
    );
  }

  /// Convertir a Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'role': role,
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLogin': Timestamp.fromDate(lastLogin),
      'status': status,
      'trustScore': trustScore,
    };
  }

  /// Helpers
  bool get isActive => status == 'active';
  bool get isTechnician => role == 'technician' || role == 'both';
  bool get isClient => role == 'client' || role == 'both';

  /// CopyWith para updates inmutables
  UserModel copyWith({
    String? role,
    String? fullName,
    String? phone,
    String? email,
    String? photoUrl,
    DateTime? lastLogin,
    String? status,
    int? trustScore,
  }) {
    return UserModel(
      uid: uid,
      role: role ?? this.role,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      status: status ?? this.status,
      trustScore: trustScore ?? this.trustScore,
    );
  }
}