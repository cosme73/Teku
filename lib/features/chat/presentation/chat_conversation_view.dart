import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../servicios/data/service_request_model.dart';
import '../../servicios/data/service_request_service.dart';
import '../data/chat_model.dart';
import '../data/chat_service.dart';

/// Vista de conversación de chat individual
class ChatConversationView extends StatefulWidget {
  final String serviceRequestId;

  const ChatConversationView({
    super.key,
    required this.serviceRequestId,
  });

  @override
  State<ChatConversationView> createState() => _ChatConversationViewState();
}

class _ChatConversationViewState extends State<ChatConversationView> {
  final _chatService = ChatService();
  final _serviceRequestService = ServiceRequestService();
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  
  Timer? _typingTimer;
  bool _isTyping = false;
  ChatModel? _chat;
  ServiceRequestModel? _serviceRequest;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingTimer?.cancel();
    _stopTyping();
    super.dispose();
  }

  Future<void> _initializeChat() async {
    try {
      // Cargar service request directamente por ID
      _serviceRequest = await _serviceRequestService.getServiceRequest(
        widget.serviceRequestId,
      );

      if (_serviceRequest == null) {
        throw Exception('Service request not found');
      }

      // Crear o obtener chat
      _chat = await _chatService.getOrCreateChat(
        serviceRequestId: widget.serviceRequestId,
        clientId: _serviceRequest!.clientId,
        technicianId: _serviceRequest!.technicianId,
      );

      // Marcar como leídos
      final currentUserId = context.read<AuthProvider>().user!.uid;
      await _chatService.markMessagesAsRead(
        chatId: _chat!.id,
        userId: currentUserId,
      );

      setState(() {});
    } catch (e) {
      print('❌ [ChatConversation] Error inicializando chat: $e');
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar el chat: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleTyping() {
    final currentUserId = context.read<AuthProvider>().user!.uid;
    
    if (!_isTyping) {
      _isTyping = true;
      _chatService.setTyping(
        chatId: _chat!.id,
        userId: currentUserId,
        isTyping: true,
      );
    }

    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), _stopTyping);
  }

  void _stopTyping() {
    if (_isTyping && _chat != null) {
      final currentUserId = context.read<AuthProvider>().user?.uid;
      if (currentUserId != null) {
        _isTyping = false;
        _chatService.setTyping(
          chatId: _chat!.id,
          userId: currentUserId,
          isTyping: false,
        );
      }
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _chat == null) return;

    final currentUserId = context.read<AuthProvider>().user!.uid;

    _messageController.clear();
    _stopTyping();

    await _chatService.sendMessage(
      chatId: _chat!.id,
      senderId: currentUserId,
      text: text,
    );

    // Scroll al final
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_chat == null || _serviceRequest == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chat')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final currentUserId = context.read<AuthProvider>().user!.uid;
    final otherUserId = _chat!.getOtherUserId(currentUserId);
    final isClient = currentUserId == _chat!.clientId;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(otherUserId, isClient),
            _buildUserInfo(otherUserId, isClient),
            Expanded(child: _buildMessagesList(currentUserId)),
            _buildQuickReplies(),
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  /// Header con título y botones
  Widget _buildHeader(String otherUserId, bool isClient) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                const Text(
                  'Chat',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Pedido #${widget.serviceRequestId.substring(0, 8).toUpperCase()}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              // TODO: Mostrar info del service request
            },
          ),
        ],
      ),
    );
  }

  /// Info del otro usuario
  Widget _buildUserInfo(String otherUserId, bool isClient) {
    return StreamBuilder<ChatModel>(
      stream: _chatService.getChatStream(_chat!.id),
      builder: (context, chatSnapshot) {
        final isOtherTyping = chatSnapshot.data?.isOtherUserTyping(
          context.read<AuthProvider>().user!.uid,
        ) ?? false;

        return FutureBuilder<Map<String, dynamic>>(
          future: _getUserData(otherUserId),
          builder: (context, snapshot) {
            final userData = snapshot.data ?? {};
            final fullName = userData['fullName'] ?? 'Usuario';
            final photoUrl = userData['photoUrl'] as String?;

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Avatar
                  Stack(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade300, width: 2),
                        ),
                        child: ClipOval(
                          child: photoUrl != null
                              ? Image.network(
                                  photoUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => _buildDefaultAvatar(fullName),
                                )
                              : _buildDefaultAvatar(fullName),
                        ),
                      ),
                      // Online indicator
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              fullName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.yellow.shade50,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star, size: 10, color: Colors.yellow.shade700),
                                  const SizedBox(width: 2),
                                  Text(
                                    '4.9',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.yellow.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (isOtherTyping) ...[
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppTheme.primaryColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Escribiendo...',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ] else ...[
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppTheme.primaryColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _serviceRequest!.getStatusLabelForClient(),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Call button
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.call,
                      color: Colors.green.shade600,
                      size: 20,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Lista de mensajes
  Widget _buildMessagesList(String currentUserId) {
    return StreamBuilder<List<MessageModel>>(
      stream: _chatService.getMessagesStream(_chat!.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text(
                  'No hay mensajes aún',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Inicia la conversación',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        final messages = snapshot.data!;

        return ListView.builder(
          controller: _scrollController,
          reverse: true,
          padding: const EdgeInsets.all(16),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            final isMine = message.isMine(currentUserId);
            final showAvatar = index == 0 || 
                messages[index - 1].senderId != message.senderId;

            return _buildMessageBubble(message, isMine, showAvatar);
          },
        );
      },
    );
  }

  /// Burbuja de mensaje
  Widget _buildMessageBubble(MessageModel message, bool isMine, bool showAvatar) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMine && showAvatar) ...[
            FutureBuilder<Map<String, dynamic>>(
              future: _getUserData(message.senderId),
              builder: (context, snapshot) {
                final photoUrl = snapshot.data?['photoUrl'] as String?;
                final fullName = snapshot.data?['fullName'] ?? 'U';
                
                return Container(
                  width: 32,
                  height: 32,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: ClipOval(
                    child: photoUrl != null
                        ? Image.network(
                            photoUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildDefaultAvatar(fullName),
                          )
                        : _buildDefaultAvatar(fullName),
                  ),
                );
              },
            ),
          ] else if (!isMine) ...[
            const SizedBox(width: 40),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isMine 
                        ? const Color(0xFFE8F4FF) 
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isMine ? 16 : 4),
                      bottomRight: Radius.circular(isMine ? 4 : 16),
                    ),
                  ),
                  child: Text(
                    message.text,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatTime(message.createdAt),
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    if (isMine) ...[
                      const SizedBox(width: 4),
                      Icon(
                        message.readBy.length > 1 ? Icons.done_all : Icons.done,
                        size: 14,
                        color: message.readBy.length > 1 
                            ? AppTheme.primaryColor 
                            : Colors.grey.shade400,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Respuestas rápidas
  Widget _buildQuickReplies() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildQuickReplyButton('¿Cuánto falta?'),
          _buildQuickReplyButton('La dirección es correcta'),
          _buildQuickReplyButton('Estoy en la entrada'),
        ],
      ),
    );
  }

  Widget _buildQuickReplyButton(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: OutlinedButton(
        onPressed: () {
          _messageController.text = text;
        },
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          side: BorderSide(color: Colors.grey.shade300),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  /// Input de mensaje
  Widget _buildMessageInput() {
    final isCompleted = _serviceRequest?.isCompleted ?? false;
    
    if (isCompleted) {
      // Mostrar mensaje de servicio finalizado
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          border: Border(
            top: BorderSide(color: Colors.grey.shade200),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.lock_outline, color: Colors.grey.shade600, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Este servicio ha finalizado. Ya no puedes enviar mensajes.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      );
    }
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _messageController,
                onChanged: (_) => _handleTyping(),
                decoration: const InputDecoration(
                  hintText: 'Escribe un mensaje...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(fontSize: 14),
                ),
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send, size: 20),
              color: Colors.white,
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar(String name) {
    return Container(
      color: Colors.grey.shade300,
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'U',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> _getUserData(String userId) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .get();
    return doc.data() ?? {};
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inDays > 0) {
      return '${time.day}/${time.month} ${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    }

    return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }
}
