import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/image_viewer.dart';
import '../../servicios/presentation/widgets/service_location_map_view.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../servicios/data/service_request_model.dart';
import '../../servicios/data/service_request_service.dart';
import '../widgets/technician_bottom_navigation.dart';
import '../../chat/presentation/chat_conversation_view.dart';
import '../../chat/data/chat_service.dart';

/// Vista de Agenda del Técnico
/// Muestra servicios aceptados y en progreso organizados por fecha
class TechnicianScheduleView extends StatefulWidget {
  const TechnicianScheduleView({super.key});

  @override
  State<TechnicianScheduleView> createState() => _TechnicianScheduleViewState();
}

class _TechnicianScheduleViewState extends State<TechnicianScheduleView> {
  final _serviceRequestService = ServiceRequestService();
  final _chatService = ChatService();
  DateTime _selectedDate = DateTime.now();
  final PageController _dateController = PageController(initialPage: 3);

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  // Generar lista de 7 días (3 anteriores, hoy, 3 siguientes)
  List<DateTime> _getDates() {
    final today = DateTime.now();
    return List.generate(7, (index) {
      return today.add(Duration(days: index - 3));
    });
  }

  // Filtrar servicios por fecha seleccionada y estados activos
  List<ServiceRequestModel> _filterServicesByDate(List<ServiceRequestModel> requests) {
    final selectedDateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    
    return requests.where((request) {
      // Debe tener fecha y hora programada
      if (request.scheduledDate == null || request.scheduledTime == null) {
        return false;
      }
      
      // Debe ser la fecha seleccionada
      if (request.scheduledDate != selectedDateStr) {
        return false;
      }
      
      // Solo mostrar servicios en estados activos
      return request.isAccepted || 
             request.isDiagnosing || 
             request.isPriceAdjustmentRequired || 
             request.isExecutionConfirmed || 
             request.isInProgress;
    }).toList()
      ..sort((a, b) {
        // Ordenar por hora
        final timeA = a.scheduledTime ?? '00:00';
        final timeB = b.scheduledTime ?? '00:00';
        return timeA.compareTo(timeB);
      });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final technicianId = authProvider.user?.uid;

    if (technicianId == null) {
      return const Scaffold(
        body: Center(child: Text('Error: Usuario no autenticado')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildDateSelector(),
            Expanded(
              child: _buildServicesList(technicianId),
            ),
          ],
        ),
      ),
      bottomNavigationBar: StreamBuilder<int>(
        stream: _chatService.getTotalUnreadCountStream(technicianId),
        builder: (context, snapshot) {
          final unreadCount = snapshot.data ?? 0;
          return TechnicianBottomNavigation(
            currentTab: TechnicianTab.agenda,
            onTabChanged: (tab) {
              // Si cambia a otro tab, volver al home con ese tab seleccionado
              if (tab != TechnicianTab.agenda) {
                Navigator.pop(context, tab);
              }
            },
            chatUnreadCount: unreadCount > 0 ? unreadCount : null,
          );
        },
      ),
    );
  }

  /// Header simple con título
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      color: Colors.grey.shade50,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mi Agenda',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Servicios aceptados y en progreso',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Selector de fecha horizontal
  Widget _buildDateSelector() {
    final dates = _getDates();
    
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      color: Colors.grey.shade50,
      child: SizedBox(
        height: 80,
        child: ListView.builder(
          controller: _dateController,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: dates.length,
          itemBuilder: (context, index) {
            final date = dates[index];
            final isSelected = _isSameDate(date, _selectedDate);
            final isToday = _isSameDate(date, DateTime.now());
            
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedDate = date;
                });
              },
              child: Container(
                width: isSelected ? 64 : 56,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primaryColor : Colors.white,
                  borderRadius: BorderRadius.circular(isSelected ? 16 : 12),
                  border: Border.all(
                    color: isSelected 
                      ? AppTheme.primaryColor 
                      : Colors.grey.shade200,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected ? [
                    BoxShadow(
                      color: AppTheme.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ] : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _getDayName(date),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isSelected 
                          ? Colors.white.withValues(alpha: 0.8)
                          : Colors.grey,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date.day.toString(),
                      style: TextStyle(
                        fontSize: isSelected ? 20 : 18,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : AppTheme.textPrimary,
                      ),
                    ),
                    if (isToday && isSelected) ...[
                      const SizedBox(height: 4),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Lista de servicios
  Widget _buildServicesList(String technicianId) {
    return StreamBuilder<List<ServiceRequestModel>>(
      stream: _serviceRequestService.getTechnicianRequests(technicianId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final allRequests = snapshot.data ?? [];
        final filteredRequests = _filterServicesByDate(allRequests);

        if (filteredRequests.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filteredRequests.length,
          itemBuilder: (context, index) {
            final request = filteredRequests[index];
            return _buildServiceCard(request);
          },
        );
      },
    );
  }

  /// Card de servicio
  Widget _buildServiceCard(ServiceRequestModel request) {
    final time = request.scheduledTime ?? '00:00';
    final timeParts = time.split(':');
    final hour = int.parse(timeParts[0]);
    final isPM = hour >= 12;
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final displayTime = '${displayHour.toString().padLeft(2, '0')}:${timeParts[1]}';
    final period = isPM ? 'PM' : 'AM';

    // Estado visual
    String statusLabel;
    Color statusColor;
    Color statusBgColor;
    
    if (request.isInProgress) {
      statusLabel = 'En curso';
      statusColor = AppTheme.primaryColor;
      statusBgColor = AppTheme.primaryColor.withValues(alpha: 0.1);
    } else if (request.isDiagnosing) {
      statusLabel = 'Diagnosticando';
      statusColor = Colors.orange;
      statusBgColor = Colors.orange.withValues(alpha: 0.1);
    } else if (request.isExecutionConfirmed) {
      statusLabel = 'Confirmado';
      statusColor = Colors.green;
      statusBgColor = Colors.green.withValues(alpha: 0.1);
    } else {
      statusLabel = 'Aceptado';
      statusColor = Colors.blue;
      statusBgColor = Colors.blue.withValues(alpha: 0.1);
    }

    return GestureDetector(
      onTap: () => _showServiceDetail(request),
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: request.isInProgress 
                  ? AppTheme.primaryColor.withValues(alpha: 0.2)
                  : Colors.grey.shade100,
                width: request.isInProgress ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
          children: [
            // Hora
            Container(
              width: 80,
              padding: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: Colors.grey.shade200,
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    displayTime,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    period,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Información
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.subject,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  FutureBuilder<String>(
                    future: _getClientName(request.clientId),
                    builder: (context, snapshot) {
                      return Text(
                        snapshot.data ?? 'Cliente',
                        style: TextStyle(
                      fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor.withValues(alpha: 0.8),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 14,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          request.addressSnapshot.alias,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Cotización: S/ ${request.pricing.currentPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Avatar y estado
            Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.2),
                      width: 2,
                    ),
                  ),
                  child: ClipOval(
                    child: FutureBuilder<String?>(
                      future: _getClientPhoto(request.clientId),
                      builder: (context, snapshot) {
                        if (snapshot.data != null) {
                          return Image.network(
                            snapshot.data!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildDefaultAvatar(),
                          );
                        }
                        return _buildDefaultAvatar();
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (request.isInProgress) ...[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
          ),
        ],
      ),
    );
  }

  /// Avatar por defecto
  Widget _buildDefaultAvatar() {
    return Container(
      color: Colors.grey.shade300,
      child: Icon(
        Icons.person,
        color: Colors.grey.shade600,
        size: 24,
      ),
    );
  }

  /// Estado vacío
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.calendar_month,
                size: 40,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sin pendientes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No tienes servicios programados para este día.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Mostrar modal de detalle del servicio
  void _showServiceDetail(ServiceRequestModel request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: _buildDetailContent(request, controller),
        ),
      ),
    );
  }

  /// Contenido del modal de detalle
  Widget _buildDetailContent(ServiceRequestModel request, ScrollController controller) {
    return SingleChildScrollView(
      controller: controller,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle del modal
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            // Información del cliente
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.primaryColor.withValues(alpha: 0.2),
                      width: 2,
                    ),
                  ),
                  child: ClipOval(
                    child: FutureBuilder<String?>(
                      future: _getClientPhoto(request.clientId),
                      builder: (context, snapshot) {
                        if (snapshot.data != null) {
                          return Image.network(
                            snapshot.data!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildDefaultAvatar(),
                          );
                        }
                        return _buildDefaultAvatar();
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FutureBuilder<String>(
                        future: _getClientName(request.clientId),
                        builder: (context, snapshot) {
                          return Text(
                            snapshot.data ?? 'Cliente',
                            style: const TextStyle(
                          fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 4),
                      FutureBuilder<String>(
                        future: _getClientEmail(request.clientId),
                        builder: (context, snapshot) {
                          return Text(
                            snapshot.data ?? '',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 24),
            
            // Título del servicio
            const Text(
              'Servicio solicitado',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              request.subject,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Fecha y hora programada
            if (request.scheduledDate != null && request.scheduledTime != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.purple.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.event, color: Colors.purple.shade700, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Fecha y hora programada',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatScheduledDate(request.scheduledDate!),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple.shade900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hora: ${request.scheduledTime}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.purple.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            
            // Descripción
            if (request.problemDescription.isNotEmpty) ...[
              const Text(
                'Descripción',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                request.problemDescription,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
            ],
            
            // Ubicación
            const Text(
              'Ubicación del servicio',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on, color: Colors.blue.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.addressSnapshot.alias,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          request.addressSnapshot.fullAddress,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.map),
                    color: AppTheme.primaryColor,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ServiceLocationMapView(
                            destinationLat: request.addressSnapshot.coordinates.latitude,
                            destinationLng: request.addressSnapshot.coordinates.longitude,
                            destinationAddress: request.addressSnapshot.fullAddress,
                            serviceTitle: request.subject,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Fotos
            if (request.hasPhotos) ...[
              const Text(
                'Evidencias del cliente',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: request.photos.length,
                  itemBuilder: (context, index) {
                    final photoUrl = request.photos[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ImageViewer(
                              imageUrls: request.photos,
                              initialIndex: index,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            photoUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],
            
            // Información de precio
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primaryColor.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Cotización actual',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'S/ ${request.pricing.currentPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Botón de chat (solo visible cuando isAccepted o después)
            if (request.isAccepted || request.isDiagnosing || request.isPriceAdjustmentRequired || request.isExecutionConfirmed || request.isInProgress) ...[              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatConversationView(
                          serviceRequestId: request.id,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline, size: 20),
                  label: const Text('Abrir chat con el cliente'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Colors.green.shade500, width: 2),
                    foregroundColor: Colors.green.shade700,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            // Botones de acción según el estado
            _buildActionButtons(request),
          ],
        ),
      ),
    );
  }

  /// Botones de acción según el estado del servicio
  Widget _buildActionButtons(ServiceRequestModel request) {
    // FASE 3: Aceptado - Iniciar diagnóstico
    if (request.isAccepted) {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green.shade700, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '✅ Cliente aceptó tu cotización',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _startDiagnosis(request);
              },
              icon: const Icon(Icons.engineering, size: 20),
              label: const Text('Iniciar diagnóstico'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      );
    }
    
    // FASE 4: Diagnosticando - Confirmar o ajustar precio
    if (request.isDiagnosing) {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.engineering, color: Colors.orange.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Diagnóstico en curso',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '¿El precio se mantiene o requiere ajuste?',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _confirmPrice(request);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Precio OK'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _requestAdjustment(request);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Ajustar precio'),
                ),
              ),
            ],
          ),
        ],
      );
    }
    
    // FASE 5: Ajuste solicitado - Esperando confirmación del cliente
    if (request.isPriceAdjustmentRequired) {
      final adjustedPrice = request.pricing.updatedQuote ?? request.pricing.currentPrice;
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.pending, color: Colors.amber.shade700, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ajuste solicitado - Esperando confirmación del cliente',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Nuevo precio: S/ ${adjustedPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
      );
    }
    
    // FASE 6: Ejecución confirmada - Completar servicio
    if (request.isExecutionConfirmed || request.isInProgress) {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.primaryColor.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.construction, color: AppTheme.primaryColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Servicio en ejecución',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _completeService(request);
              },
              icon: const Icon(Icons.check_circle, size: 20),
              label: const Text('Completar servicio'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      );
    }
    
    // Sin acciones disponibles
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey.shade600,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: const Text('Cerrar'),
      ),
    );
  }

  // Helpers
  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _getDayName(DateTime date) {
    final days = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
    return days[date.weekday - 1];
  }

  String _formatScheduledDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final weekdays = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
      final months = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
      
      return '${weekdays[date.weekday - 1]}, ${date.day} de ${months[date.month - 1]} de ${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  // Métodos para cargar datos del cliente desde Firestore
  Future<String> _getClientName(String clientId) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(clientId)
          .get();
      
      if (userDoc.exists) {
        return userDoc.data()?['fullName'] as String? ?? 'Cliente';
      }
    } catch (e) {
      print('Error cargando nombre del cliente: $e');
    }
    return 'Cliente';
  }

  Future<String> _getClientEmail(String clientId) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(clientId)
          .get();
      
      if (userDoc.exists) {
        return userDoc.data()?['email'] as String? ?? '';
      }
    } catch (e) {
      print('Error cargando email del cliente: $e');
    }
    return '';
  }

  Future<String?> _getClientPhoto(String clientId) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(clientId)
          .get();
      
      if (userDoc.exists) {
        return userDoc.data()?['photoUrl'] as String?;
      }
    } catch (e) {
      print('Error cargando foto del cliente: $e');
    }
    return null;
  }

  // ============================================
  // MÉTODOS DE ACCIÓN DEL FLUJO TEKU
  // ============================================

  /// Iniciar diagnóstico
  void _startDiagnosis(ServiceRequestModel request) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Iniciar diagnóstico'),
        content: const Text(
          '¿Confirmas que vas a iniciar el diagnóstico del servicio?\n\n'
          'Una vez iniciado, podrás confirmar el precio o solicitar un ajuste.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
            child: const Text('Sí, iniciar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _serviceRequestService.startDiagnosis(request.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Diagnóstico iniciado')),
        );
      }
    } catch (e) {
      print('❌ Error al iniciar diagnóstico: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  /// Solicitar ajuste de precio
  void _requestAdjustment(ServiceRequestModel request) {
    final amountController = TextEditingController();
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Solicitar ajuste de precio'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Precio original: S/ ${request.pricing.currentPrice.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Nuevo monto (S/)',
                prefixText: 'S/ ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Motivo del ajuste',
                hintText: 'Explica por qué es necesario...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(amountController.text);
              final reason = reasonController.text.trim();

              if (amount == null || amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ingresa un monto válido')),
                );
                return;
              }

              if (reason.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Explica el motivo del ajuste')),
                );
                return;
              }

              try {
                await _serviceRequestService.requestPriceAdjustment(
                  requestId: request.id,
                  adjustedAmount: amount,
                  reason: reason,
                );
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ Ajuste solicitado')),
                  );
                }
              } catch (e) {
                print('❌ Error al solicitar ajuste: $e');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            child: const Text('Solicitar ajuste'),
          ),
        ],
      ),
    );
  }

  /// Confirmar precio (no hay cambios tras el diagnóstico)
  void _confirmPrice(ServiceRequestModel request) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar precio'),
        content: Text(
          '¿El precio original (S/ ${request.pricing.currentPrice.toStringAsFixed(2)}) '
          'se mantiene sin cambios?\n\n'
          'Esto iniciará la ejecución del servicio.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Sí, confirmar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _serviceRequestService.confirmExecution(request.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Precio confirmado. Iniciando ejecución...')),
        );
      }
    } catch (e) {
      print('❌ Error al confirmar precio: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  /// Completar servicio
  void _completeService(ServiceRequestModel request) async {
    final finalAmountController = TextEditingController(
      text: request.pricing.currentPrice.toStringAsFixed(2),
    );

    final confirm = await showDialog<Map<String, dynamic>?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Completar servicio'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '¿El servicio ha sido completado exitosamente?\n\n'
              'Confirma el monto final cobrado:',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: finalAmountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Monto final (S/)',
                prefixText: 'S/ ',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(finalAmountController.text);
              if (amount == null || amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ingresa un monto válido')),
                );
                return;
              }
              Navigator.pop(context, {'amount': amount});
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Sí, completar'),
          ),
        ],
      ),
    );

    if (confirm == null) return;

    try {
      await _serviceRequestService.completeService(
        requestId: request.id,
        finalAmount: confirm['amount'] as double,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Servicio completado')),
        );
      }
    } catch (e) {
      print('❌ Error al completar servicio: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
