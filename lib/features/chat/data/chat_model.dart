import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de Chat (conversación entre cliente y técnico)
class ChatModel {
  final String id; // serviceRequestId
  final String clientId;
  final String technicianId;
  final String serviceRequestId;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final Map<String, int> unreadCount; // {userId: count}
  final Map<String, bool> typing; // {userId: isTyping}
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatModel({
    required this.id,
    required this.clientId,
    required this.technicianId,
    required this.serviceRequestId,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = const {},
    this.typing = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  /// Crear desde Firestore
  factory ChatModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ChatModel(
      id: doc.id,
      clientId: data['clientId'] ?? '',
      technicianId: data['technicianId'] ?? '',
      serviceRequestId: data['serviceRequestId'] ?? '',
      lastMessage: data['lastMessage'],
      lastMessageAt: (data['lastMessageAt'] as Timestamp?)?.toDate(),
      unreadCount: Map<String, int>.from(data['unreadCount'] ?? {}),
      typing: Map<String, bool>.from(data['typing'] ?? {}),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convertir a Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'clientId': clientId,
      'technicianId': technicianId,
      'serviceRequestId': serviceRequestId,
      'lastMessage': lastMessage,
      'lastMessageAt': lastMessageAt != null ? Timestamp.fromDate(lastMessageAt!) : null,
      'unreadCount': unreadCount,
      'typing': typing,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Obtener el ID del otro participante
  String getOtherUserId(String currentUserId) {
    return currentUserId == clientId ? technicianId : clientId;
  }

  /// Obtener mensajes no leídos para un usuario
  int getUnreadCount(String userId) {
    return unreadCount[userId] ?? 0;
  }

  /// Verificar si el otro usuario está escribiendo
  bool isOtherUserTyping(String currentUserId) {
    final otherUserId = getOtherUserId(currentUserId);
    return typing[otherUserId] ?? false;
  }
}

/// Modelo de Mensaje
class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final List<String> readBy; // Lista de UIDs que leyeron el mensaje

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.text,
    required this.createdAt,
    this.readBy = const [],
  });

  /// Crear desde Firestore
  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return MessageModel(
      id: doc.id,
      chatId: data['chatId'] ?? '',
      senderId: data['senderId'] ?? '',
      text: data['text'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      readBy: List<String>.from(data['readBy'] ?? []),
    );
  }

  /// Convertir a Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'senderId': senderId,
      'text': text,
      'createdAt': Timestamp.fromDate(createdAt),
      'readBy': readBy,
    };
  }

  /// Verificar si el mensaje fue leído por un usuario
  bool isReadBy(String userId) {
    return readBy.contains(userId);
  }

  /// Verificar si el mensaje es del usuario actual
  bool isMine(String currentUserId) {
    return senderId == currentUserId;
  }
}
