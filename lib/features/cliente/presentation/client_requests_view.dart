import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../servicios/data/service_request_model.dart';
import '../../servicios/data/service_request_service.dart';
import '../../servicios/presentation/widgets/service_request_card.dart';
import '../../../core/widgets/image_viewer.dart';
import '../../servicios/presentation/widgets/service_location_map_view.dart';
import '../../chat/presentation/chat_conversation_view.dart';

/// Vista de Pedidos del Cliente
/// Muestra todas las solicitudes de servicio creadas por el cliente
class ClientRequestsView extends StatefulWidget {
  final bool embedded; // Si es true, no muestra AppBar
  
  const ClientRequestsView({super.key, this.embedded = false});

  @override
  State<ClientRequestsView> createState() => _ClientRequestsViewState();
}

class _ClientRequestsViewState extends State<ClientRequestsView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _serviceRequestService = ServiceRequestService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final clientId = authProvider.user?.uid;

    print('🔍 [ClientRequestsView] Usuario autenticado: ${authProvider.user?.email}');
    print('🔍 [ClientRequestsView] ClientId: $clientId');

    if (clientId == null) {
      return const Center(child: Text('Error: Usuario no autenticado'));
    }

    // Si está embebida, retornar solo el contenido sin Scaffold
    if (widget.embedded) {
      return _buildContent(clientId);
    }

    // Si NO está embebida, retornar Scaffold completo con AppBar
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Mis Pedidos',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_outlined, color: AppTheme.textPrimary),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            onPressed: () {
              // TODO: Abrir notificaciones
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildContent(clientId),
    );
  }

  Widget _buildContent(String clientId) {
    return Column(
      children: [
        // Tabs
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(25),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: AppTheme.primaryColor,
              unselectedLabelColor: Colors.grey.shade600,
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'Activos'),
                Tab(text: 'Historial'),
              ],
            ),
          ),
        ),

        // Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildActiveRequests(clientId),
              _buildHistoryRequests(clientId),
            ],
          ),
        ),
      ],
    );
  }

  /// Tab de solicitudes activas
  Widget _buildActiveRequests(String clientId) {
    return StreamBuilder<List<ServiceRequestModel>>(
      stream: _serviceRequestService.getClientRequests(clientId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          print('❌ [ClientRequestsView] Error en snapshot: ${snapshot.error}');
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar solicitudes',
                    style: TextStyle(
                      color: Colors.grey.shade800,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => setState(() {}),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        final allRequests = snapshot.data ?? [];
        final activeRequests = allRequests.where((r) => r.isActive).toList();

        if (activeRequests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.assignment_outlined,
                  size: 80,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  'No tienes pedidos activos',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tus solicitudes activas aparecerán aquí',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.search),
                  label: const Text('Buscar Técnicos'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: activeRequests.length,
            itemBuilder: (context, index) {
              final request = activeRequests[index];
              return ClientServiceRequestCard(
                request: request,
                onTap: () {
                  print('💆 [ClientRequestsView] Tap en card: ${request.id}');
                  try {
                    _showRequestDetail(request);
                  } catch (e, stackTrace) {
                    print('❌ [ClientRequestsView] Error al mostrar detalle: $e');
                    print('Stack: $stackTrace');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error al abrir detalle: $e')),
                    );
                  }
                },
                onAcceptQuote: request.isQuoted ? () => _acceptQuote(request.id) : null,
                onRejectQuote: request.isQuoted ? () => _rejectQuote(request.id) : null,
                onCancel: (request.isRequestSent || request.isQuoted || request.isAccepted || request.isPriceAdjustmentRequired)
                    ? () => _cancelRequest(request)
                    : null,
                onConfirmExecution: request.isPriceAdjustmentRequired ? () => _confirmExecution(request.id) : null,
                onOpenChat: (request.isAccepted || request.isDiagnosing || request.isPriceAdjustmentRequired || request.isExecutionConfirmed || request.isInProgress || request.isCompleted)
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatConversationView(
                              serviceRequestId: request.id,
                            ),
                          ),
                        );
                      }
                    : null,
              );
            },
          ),
        );
      },
    );
  }

  /// Tab de historial
  Widget _buildHistoryRequests(String clientId) {
    return StreamBuilder<List<ServiceRequestModel>>(
      stream: _serviceRequestService.getClientRequests(clientId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          print('❌ [ClientRequestsView] Error en historial: ${snapshot.error}');
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar historial',
                    style: TextStyle(
                      color: Colors.grey.shade800,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => setState(() {}),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        final allRequests = snapshot.data ?? [];
        final finishedRequests = allRequests.where((r) => r.isFinished).toList();

        if (finishedRequests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.history,
                  size: 80,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  'No tienes historial aún',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tus servicios completados aparecerán aquí',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: finishedRequests.length,
          itemBuilder: (context, index) {
            final request = finishedRequests[index];
            return Opacity(
              opacity: 0.8,
              child: ClientServiceRequestCard(
                request: request,
                onTap: () {
                  _showRequestDetail(request);
                },
                onOpenChat: request.isCompleted
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatConversationView(
                              serviceRequestId: request.id,
                            ),
                          ),
                        );
                      }
                    : null,
              ),
            );
          },
        );
      },
    );
  }

  /// Mostrar detalle de solicitud
  void _showRequestDetail(ServiceRequestModel request) {
    print('👁️ [ClientRequestsView] Mostrando detalle de: ${request.id}');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Detalle del Pedido',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              
              const Divider(),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ID y Estado
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '#${request.id.substring(0, 12).toUpperCase()}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            request.getStatusLabelForClient(), // ⭐ PERSPECTIVA CLIENTE
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _getStatusTextColor(request.getStatusColor()),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Fecha de creación y tipo
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.access_time, size: 16, color: Colors.blue.shade700),
                            const SizedBox(width: 8),
                            Text(
                              'Creada: ${_formatDate(request.createdAt)}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Colors.blue.shade900,
                              ),
                            ),
                            if (request.serviceType == 'emergency') ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade100,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'EMERGENCIA',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Título
                      const Text(
                        'Asunto',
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
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Fecha programada (si existe)
                      if (request.scheduledDate != null && request.scheduledTime != null) ...[
                        const Text(
                          'Fecha y hora programada',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.purple.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.purple.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.event, color: Colors.purple.shade700, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _formatScheduledDate(request.scheduledDate!),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.purple.shade900,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Hora: ${request.scheduledTime}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.purple.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      
                      // Descripción
                      const Text(
                        'Descripción del problema',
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
                      
                      // Dirección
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
                                // ⭐ Abrir vista de mapa estilo búsqueda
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
                          'Evidencias',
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
                              return GestureDetector(
                                onTap: () {
                                  // ⭐ Abrir visor de imágenes en pantalla completa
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
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.grey.shade200,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                    request.photos[index],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      print('❌ Error cargando imagen: $error');
                                      print('URL: ${request.photos[index]}');
                                      return Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.broken_image, color: Colors.grey.shade400, size: 32),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Error',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    loadingBuilder: (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Center(
                                        child: CircularProgressIndicator(
                                          value: loadingProgress.expectedTotalBytes != null
                                              ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                              : null,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      
                      // Timeline de progreso
                      if (request.acceptedAt != null || request.startedAt != null || request.completedAt != null) ...[
                        const Text(
                          'Progreso del servicio',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            children: [
                              _buildTimelineItem(
                                icon: Icons.send,
                                label: 'Solicitud enviada',
                                date: request.createdAt,
                                isCompleted: true,
                              ),
                              if (request.acceptedAt != null)
                                _buildTimelineItem(
                                  icon: Icons.check_circle,
                                  label: 'Aceptaste la cotización',
                                  date: request.acceptedAt!,
                                  isCompleted: true,
                                ),
                              if (request.startedAt != null)
                                _buildTimelineItem(
                                  icon: Icons.engineering,
                                  label: 'Técnico en diagnóstico',
                                  date: request.startedAt!,
                                  isCompleted: true,
                                ),
                              if (request.completedAt != null)
                                _buildTimelineItem(
                                  icon: Icons.task_alt,
                                  label: 'Servicio completado',
                                  date: request.completedAt!,
                                  isCompleted: true,
                                  isLast: true,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      
                      // Historial de cotizaciones
                      if (request.quoteHistory.isNotEmpty) ...[
                        const Text(
                          'Historial de precios',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...request.quoteHistory.map((quote) {
                          IconData icon;
                          Color color;
                          String typeLabel;
                          
                          switch (quote.type) {
                            case 'initial':
                              icon = Icons.request_quote;
                              color = Colors.blue;
                              typeLabel = 'Cotización del técnico';
                              break;
                            case 'adjustment':
                              icon = Icons.published_with_changes;
                              color = Colors.orange;
                              typeLabel = 'Ajuste solicitado';
                              break;
                            case 'final':
                              icon = Icons.paid;
                              color = Colors.green;
                              typeLabel = 'Monto pagado';
                              break;
                            default:
                              icon = Icons.attach_money;
                              color = Colors.grey;
                              typeLabel = 'Precio';
                          }
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: (color as MaterialColor)[50],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: color[200]!),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(icon, size: 18, color: color[700]),
                                    const SizedBox(width: 8),
                                    Text(
                                      typeLabel,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: color[900],
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      'S/ ${quote.amount.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: color[700],
                                      ),
                                    ),
                                  ],
                                ),
                                if (quote.message.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    quote.message,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade700,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Text(
                                  _formatDate(quote.createdAt),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        const SizedBox(height: 20),
                      ],
                      
                      // Presupuesto
                      const Text(
                        'Información económica',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Precio base (referencial)',
                                  style: TextStyle(fontSize: 13),
                                ),
                                Text(
                                  'S/ ${request.pricing.baseReference.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            if (request.pricing.initialQuote != null) ...[
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Cotización del técnico',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'S/ ${request.pricing.initialQuote!.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Aceptar cotización del técnico
  Future<void> _acceptQuote(String requestId) async {
    try {
      print('✅ [ClientRequestsView] Aceptando cotización: $requestId');
      
      // Mostrar diálogo de confirmación
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Aceptar cotización'),
          content: const Text('¿Confirmas que deseas aceptar esta cotización?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
              ),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await _serviceRequestService.acceptQuote(requestId);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Cotización aceptada'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ [ClientRequestsView] Error al aceptar cotización: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al aceptar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Rechazar cotización del técnico
  Future<void> _rejectQuote(String requestId) async {
    try {
      print('❌ [ClientRequestsView] Rechazando cotización: $requestId');
      
      // Mostrar diálogo de confirmación con campo de razón
      String? reason;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Rechazar cotización'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('¿Por qué deseas rechazar esta cotización?'),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Razón (opcional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                onChanged: (value) => reason = value,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Rechazar'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await _serviceRequestService.rejectQuoteByClient(
          requestId: requestId,
          reason: reason,
        );
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cotización rechazada'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ [ClientRequestsView] Error al rechazar cotización: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al rechazar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Confirmar ejecución tras ajuste de precio
  Future<void> _confirmExecution(String requestId) async {
    try {
      print('✅ [ClientRequestsView] Confirmando ejecución: $requestId');
      
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmar ejecución'),
          content: const Text('¿Aceptas el ajuste de precio y confirmas la ejecución del servicio?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
              ),
              child: const Text('Confirmar'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await _serviceRequestService.confirmExecution(requestId);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Ejecución confirmada'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ [ClientRequestsView] Error al confirmar ejecución: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Cancelar solicitud según fase TEKU
  Future<void> _cancelRequest(ServiceRequestModel request) async {
    try {
      print('❌ [ClientRequestsView] Cancelando solicitud: ${request.id} | Estado: ${request.status}');
      
      // Determinar mensaje según fase
      String dialogTitle;
      String dialogMessage;
      bool requiresReason = false;
      
      if (request.isRequestSent || request.isQuoted) {
        // FASE 1-2: Sin compromiso
        dialogTitle = 'Cancelar solicitud';
        dialogMessage = 'Esta acción no tiene penalidad.';
        requiresReason = false;
      } else if (request.isAccepted) {
        // FASE 3: Compromiso preliminar
        dialogTitle = 'Cancelar servicio';
        dialogMessage = 'Ya aceptaste la cotización. Puede aplicarse un cargo mínimo según política.';
        requiresReason = true;
      } else if (request.isPriceAdjustmentRequired) {
        // FASE 5: Diagnóstico realizado
        dialogTitle = 'Cancelar servicio';
        dialogMessage = 'El técnico ya realizó diagnóstico. Se aplicará cargo de servicio mínimo.';
        requiresReason = true;
      } else {
        dialogTitle = 'Cancelar';
        dialogMessage = '¿Confirmas la cancelación?';
        requiresReason = false;
      }
      
      String? reason;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(dialogTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(dialogMessage),
              if (requiresReason) ...[
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Motivo de cancelación',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  onChanged: (value) => reason = value,
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Volver'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Cancelar servicio'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await _serviceRequestService.cancelRequest(
          requestId: request.id,
          cancelledBy: 'client',
          reason: reason ?? 'Cancelado por el cliente',
          currentStatus: request.status,
        );
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Servicio cancelado'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ [ClientRequestsView] Error al cancelar: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getStatusTextColor(String colorName) {
    switch (colorName) {
      case 'blue':
        return Colors.blue.shade700;
      case 'info':
        return Colors.cyan.shade700;
      case 'primary':
        return AppTheme.primaryColor;
      case 'warning':
        return Colors.orange.shade700;
      case 'success':
        return Colors.green.shade700;
      case 'error':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  // ============================================
  // HELPERS DE UI
  // ============================================

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inMinutes < 1) {
      return 'Hace un momento';
    } else if (diff.inMinutes < 60) {
      return 'Hace ${diff.inMinutes} min';
    } else if (diff.inHours < 24) {
      return 'Hace ${diff.inHours}h';
    } else if (diff.inDays < 7) {
      return 'Hace ${diff.inDays}d';
    } else {
      final months = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    }
  }

  String _formatScheduledDate(String dateStr) {
    // dateStr formato: "2026-02-10"
    try {
      final parts = dateStr.split('-');
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);
      
      final months = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
                     'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
      final weekdays = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
      
      final date = DateTime(year, month, day);
      final weekday = weekdays[date.weekday - 1];
      
      return '$weekday, $day de ${months[month - 1]} de $year';
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildTimelineItem({
    required IconData icon,
    required String label,
    required DateTime date,
    required bool isCompleted,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isCompleted ? Colors.green.shade100 : Colors.grey.shade200,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted ? Colors.green.shade400 : Colors.grey.shade300,
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                size: 16,
                color: isCompleted ? Colors.green.shade700 : Colors.grey.shade500,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 30,
                color: Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isCompleted ? AppTheme.textPrimary : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatDate(date),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
