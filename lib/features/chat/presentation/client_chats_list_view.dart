import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../servicios/data/service_request_service.dart';
import '../../servicios/data/service_request_model.dart';
import '../data/chat_service.dart';
import '../data/chat_model.dart';
import 'chat_conversation_view.dart';

/// Vista de lista de chats para el cliente
class ClientChatsListView extends StatefulWidget {
  const ClientChatsListView({super.key});

  @override
  State<ClientChatsListView> createState() => _ClientChatsListViewState();
}

class _ClientChatsListViewState extends State<ClientChatsListView> {
  final _chatService = ChatService();
  final _serviceRequestService = ServiceRequestService();

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthProvider>().user?.uid;

    if (userId == null) {
      return const Center(child: Text('Error: Usuario no autenticado'));
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                const Text(
                  'Chats',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const Spacer(),
                StreamBuilder<int>(
                  stream: _chatService.getTotalUnreadCountStream(userId),
                  builder: (context, snapshot) {
                    final unreadCount = snapshot.data ?? 0;
                    if (unreadCount == 0) return const SizedBox.shrink();
                    
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$unreadCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Lista de chats
          Expanded(
            child: StreamBuilder<List<ServiceRequestModel>>(
              stream: _serviceRequestService.getClientRequests(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }

                // Separar servicios activos de completados
                final activeServices = snapshot.data!.where((request) =>
                  request.isAccepted ||
                  request.isDiagnosing ||
                  request.isPriceAdjustmentRequired ||
                  request.isExecutionConfirmed ||
                  request.isInProgress
                ).toList();

                final completedServices = snapshot.data!.where((request) =>
                  request.isCompleted
                ).toList();

                if (activeServices.isEmpty && completedServices.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView(
                  padding: const EdgeInsets.all(8),
                  children: [
                    // Sección de chats activos
                    if (activeServices.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 16,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Chats Activos',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...activeServices.map((service) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _buildChatCard(service, userId, isActive: true),
                      )),
                    ],

                    // Sección de historial
                    if (completedServices.isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.only(
                          left: 8,
                          right: 8,
                          top: activeServices.isNotEmpty ? 16 : 12,
                          bottom: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 16,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade400,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Historial',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...completedServices.map((service) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _buildChatCard(service, userId, isActive: false),
                      )),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatCard(ServiceRequestModel serviceRequest, String userId, {required bool isActive}) {
    return FutureBuilder<ChatModel?>(
      future: _getOrCreateChat(serviceRequest),
      builder: (context, chatSnapshot) {
        if (!chatSnapshot.hasData) {
          return const SizedBox.shrink();
        }

        final chat = chatSnapshot.data!;
        final unreadCount = chat.getUnreadCount(userId);

        return FutureBuilder<Map<String, dynamic>>(
          future: _getTechnicianData(serviceRequest.technicianId),
          builder: (context, techSnapshot) {
            final techData = techSnapshot.data ?? {};
            final techName = techData['fullName'] ?? 'Técnico';
            final techPhoto = techData['photoUrl'] as String?;

            return Opacity(
              opacity: isActive ? 1.0 : 0.7,
              child: Card(
                margin: EdgeInsets.zero,
                color: isActive ? Colors.white : Colors.grey.shade50,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatConversationView(
                          serviceRequestId: serviceRequest.id,
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        // Avatar
                        Stack(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                  width: 2,
                                ),
                              ),
                              child: ClipOval(
                                child: techPhoto != null
                                    ? Image.network(
                                        techPhoto,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => _buildDefaultAvatar(techName),
                                      )
                                    : _buildDefaultAvatar(techName),
                              ),
                            ),
                            // Badge de no leídos (solo en activos)
                            if (unreadCount > 0 && isActive)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    unreadCount > 9 ? '9+' : '$unreadCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        // Información
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            techName,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.w600,
                                              color: AppTheme.textPrimary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (!isActive) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade300,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              'Finalizado',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.grey.shade700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (chat.lastMessageAt != null)
                                    Text(
                                      _formatTime(chat.lastMessageAt!),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                serviceRequest.subject,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isActive ? AppTheme.primaryColor : Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      (chat.lastMessage == null || chat.lastMessage!.isEmpty)
                                          ? 'Inicia la conversación' 
                                          : chat.lastMessage!,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: unreadCount > 0 
                                            ? AppTheme.textPrimary 
                                            : Colors.grey.shade600,
                                        fontWeight: unreadCount > 0 
                                            ? FontWeight.w600 
                                            : FontWeight.normal,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right,
                          color: Colors.grey.shade400,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay chats activos',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              'Los chats aparecerán aquí cuando aceptes una cotización',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar(String name) {
    return Container(
      color: AppTheme.primaryColor.withValues(alpha: 0.1),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'T',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
      ),
    );
  }

  Future<ChatModel?> _getOrCreateChat(ServiceRequestModel serviceRequest) async {
    try {
      return await _chatService.getOrCreateChat(
        serviceRequestId: serviceRequest.id,
        clientId: serviceRequest.clientId,
        technicianId: serviceRequest.technicianId,
      );
    } catch (e) {
      print('Error obteniendo chat: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> _getTechnicianData(String technicianId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(technicianId)
          .get();
      return doc.data() ?? {};
    } catch (e) {
      print('Error cargando técnico: $e');
      return {};
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(time.year, time.month, time.day);
    
    final difference = today.difference(messageDate).inDays;
    
    if (difference == 0) {
      // Hoy - mostrar hora
      return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    } else if (difference == 1) {
      // Ayer
      return 'Ayer';
    } else if (difference < 7) {
      // Esta semana - mostrar día
      final days = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
      return days[time.weekday - 1];
    } else {
      // Más antiguo - mostrar fecha
      return '${time.day}/${time.month}/${time.year}';
    }
  }
}
