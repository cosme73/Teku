import 'package:cloud_firestore/cloud_firestore.dart';
import 'chat_model.dart';

/// Servicio de Chat con Firestore en tiempo real
class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==========================================
  // CHATS
  // ==========================================

  /// Crear o obtener chat para un service request
  Future<ChatModel> getOrCreateChat({
    required String serviceRequestId,
    required String clientId,
    required String technicianId,
  }) async {
    final chatDoc = await _firestore.collection('chats').doc(serviceRequestId).get();

    if (chatDoc.exists) {
      return ChatModel.fromFirestore(chatDoc);
    }

    // Crear nuevo chat
    final newChat = ChatModel(
      id: serviceRequestId,
      clientId: clientId,
      technicianId: technicianId,
      serviceRequestId: serviceRequestId,
      unreadCount: {clientId: 0, technicianId: 0},
      typing: {clientId: false, technicianId: false},
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _firestore.collection('chats').doc(serviceRequestId).set(newChat.toMap());

    return newChat;
  }

  /// Obtener chat por ID
  Future<ChatModel?> getChatById(String chatId) async {
    try {
      final doc = await _firestore.collection('chats').doc(chatId).get();
      if (doc.exists) {
        return ChatModel.fromFirestore(doc);
      }
    } catch (e) {
      print('❌ Error obteniendo chat: $e');
    }
    return null;
  }

  /// Stream de un chat específico
  Stream<ChatModel> getChatStream(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .snapshots()
        .map((doc) => ChatModel.fromFirestore(doc));
  }

  /// Stream de chats de un usuario
  Stream<List<ChatModel>> getUserChatsStream(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatModel.fromFirestore(doc))
            .toList());
  }

  // ==========================================
  // MENSAJES
  // ==========================================

  /// Enviar mensaje
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    if (text.trim().isEmpty) return;

    final batch = _firestore.batch();
    final now = DateTime.now();

    // Crear mensaje
    final messageRef = _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc();

    final message = MessageModel(
      id: messageRef.id,
      chatId: chatId,
      senderId: senderId,
      text: text.trim(),
      createdAt: now,
      readBy: [senderId], // El remitente ya lo leyó
    );

    batch.set(messageRef, message.toMap());

    // Actualizar chat
    final chatRef = _firestore.collection('chats').doc(chatId);
    final chatDoc = await chatRef.get();
    
    if (chatDoc.exists) {
      final chat = ChatModel.fromFirestore(chatDoc);
      final otherUserId = chat.getOtherUserId(senderId);
      
      batch.update(chatRef, {
        'lastMessage': text.trim(),
        'lastMessageAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
        'unreadCount.$otherUserId': FieldValue.increment(1),
        'typing.$senderId': false, // Dejar de escribir al enviar
      });
    }

    await batch.commit();
  }

  /// Stream de mensajes de un chat
  Stream<List<MessageModel>> getMessagesStream(String chatId, {int limit = 50}) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList());
  }

  /// Marcar mensajes como leídos
  Future<void> markMessagesAsRead({
    required String chatId,
    required String userId,
  }) async {
    final batch = _firestore.batch();

    // Obtener mensajes no leídos
    final messagesSnapshot = await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('senderId', isNotEqualTo: userId)
        .get();

    for (var doc in messagesSnapshot.docs) {
      final message = MessageModel.fromFirestore(doc);
      if (!message.isReadBy(userId)) {
        batch.update(doc.reference, {
          'readBy': FieldValue.arrayUnion([userId])
        });
      }
    }

    // Resetear contador de no leídos
    final chatRef = _firestore.collection('chats').doc(chatId);
    batch.update(chatRef, {
      'unreadCount.$userId': 0,
    });

    await batch.commit();
  }

  // ==========================================
  // INDICADOR DE ESCRITURA
  // ==========================================

  /// Actualizar estado de escritura
  Future<void> setTyping({
    required String chatId,
    required String userId,
    required bool isTyping,
  }) async {
    await _firestore.collection('chats').doc(chatId).update({
      'typing.$userId': isTyping,
    });
  }

  // ==========================================
  // BADGES Y CONTADORES
  // ==========================================

  /// Obtener total de mensajes no leídos para un usuario
  Stream<int> getTotalUnreadCountStream(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      int total = 0;
      for (var doc in snapshot.docs) {
        final chat = ChatModel.fromFirestore(doc);
        total += chat.getUnreadCount(userId);
      }
      return total;
    });
  }

  /// Verificar si existe chat para un service request
  Future<bool> hasChatForServiceRequest(String serviceRequestId) async {
    final doc = await _firestore.collection('chats').doc(serviceRequestId).get();
    return doc.exists;
  }

  /// Eliminar chat (admin only)
  Future<void> deleteChat(String chatId) async {
    final batch = _firestore.batch();

    // Eliminar mensajes
    final messagesSnapshot = await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .get();

    for (var doc in messagesSnapshot.docs) {
      batch.delete(doc.reference);
    }

    // Eliminar chat
    batch.delete(_firestore.collection('chats').doc(chatId));

    await batch.commit();
  }
}
