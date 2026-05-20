import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/image_viewer.dart';
import '../../servicios/presentation/widgets/service_location_map_view.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../servicios/data/service_request_model.dart';
import '../../servicios/data/service_request_service.dart';
import '../../servicios/presentation/widgets/service_request_card.dart';
import '../../chat/presentation/chat_conversation_view.dart';

/// Vista de Avisos del Técnico
/// Muestra todas las solicitudes de servicio recibidas por el técnico
class TechnicianAlertsView extends StatefulWidget {
  final bool embedded; // ⭐ Si es true, no muestra Scaffold ni AppBar
  
  const TechnicianAlertsView({
    super.key,
    this.embedded = false,
  });

  @override
  State<TechnicianAlertsView> createState() => _TechnicianAlertsViewState();
}

class _TechnicianAlertsViewState extends State<TechnicianAlertsView> with SingleTickerProviderStateMixin {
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
    final technicianId = authProvider.user?.uid;

    print('🔍 [TechnicianAlertsView] Usuario autenticado: ${authProvider.user?.email}');
    print('🔍 [TechnicianAlertsView] TechnicianId: $technicianId');

    if (technicianId == null) {
      return Center(child: Text('Error: Usuario no autenticado'));
    }

    // ⭐ Si está embebida, retornar solo el contenido sin Scaffold
    if (widget.embedded) {
      return _buildBody(technicianId);
    }

    // ⭐ Si NO está embebida, retornar Scaffold completo con AppBar
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Avisos de Servicio',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          StreamBuilder<List<ServiceRequestModel>>(
            stream: _serviceRequestService.getTechnicianRequests(technicianId),
            builder: (context, snapshot) {
              final requests = snapshot.data ?? [];
              final newRequestsCount = requests.where((r) => r.isRequestSent).length;
              
              return IconButton(
                icon: Stack(
                  children: [
                    const Icon(Icons.notifications_outlined, color: AppTheme.textPrimary),
                    if (newRequestsCount > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            newRequestsCount > 9 ? '9+' : '$newRequestsCount',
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
                onPressed: () {
                  // TODO: Abrir notificaciones
                },
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(technicianId),
    );
  }

  /// ⭐ Contenido principal (tabs y listas)
  Widget _buildBody(String technicianId) {
    return Column(
      children: [
        // Header con título para modo embebido
        if (widget.embedded)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                const Text(
                  'Avisos de Servicio',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                StreamBuilder<List<ServiceRequestModel>>(
                  stream: _serviceRequestService.getTechnicianRequests(technicianId),
                  builder: (context, snapshot) {
                    final requests = snapshot.data ?? [];
                    final newRequestsCount = requests.where((r) => r.isRequestSent).length;
                    
                    if (newRequestsCount == 0) return const SizedBox.shrink();
                    
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$newRequestsCount ${newRequestsCount == 1 ? 'Nueva' : 'Nuevas'}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        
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
                _buildActiveRequests(technicianId),
                _buildHistoryRequests(technicianId),
              ],
            ),
          ),
        ],
      );
  }

  /// Tab de solicitudes activas
  Widget _buildActiveRequests(String technicianId) {
    return StreamBuilder<List<ServiceRequestModel>>(
      stream: _serviceRequestService.getTechnicianRequests(technicianId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          print('❌ [TechnicianAlertsView] Error en snapshot: ${snapshot.error}');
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
        
        // Ordenar: nuevas (request_sent) primero
        activeRequests.sort((a, b) {
          if (a.isRequestSent && !b.isRequestSent) return -1;
          if (!a.isRequestSent && b.isRequestSent) return 1;
          return b.createdAt.compareTo(a.createdAt);
        });

        if (activeRequests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.work_outline,
                  size: 80,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  'No tienes solicitudes activas',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Las solicitudes de clientes aparecerán aquí',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        // Contador de nuevas solicitudes
        final newRequestsCount = activeRequests.where((r) => r.isRequestSent).length;

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          child: Column(
            children: [
              // Badge de nuevas solicitudes
              if (newRequestsCount > 0)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.notification_important,
                        color: Colors.orange.shade700,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Tienes $newRequestsCount ${newRequestsCount == 1 ? 'solicitud nueva' : 'solicitudes nuevas'} pendientes',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.orange.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Lista de solicitudes
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: activeRequests.length,
                  itemBuilder: (context, index) {
                    final request = activeRequests[index];
                    
                    return TechnicianServiceRequestCard(
                      request: request,
                      onTap: () {
                        print('💆 [TechnicianAlertsView] Tap en card: ${request.id}');
                        try {
                          _showRequestDetail(request);
                        } catch (e, stackTrace) {
                          print('❌ [TechnicianAlertsView] Error al mostrar detalle: $e');
                          print('Stack: $stackTrace');
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error al abrir detalle: $e')),
                          );
                        }
                      },
                      // Chat disponible cuando está aceptado o después
                      onOpenChat: (request.isAccepted || 
                                   request.isDiagnosing || 
                                   request.isPriceAdjustmentRequired || 
                                   request.isExecutionConfirmed || 
                                   request.isInProgress ||
                                   request.isCompleted) ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatConversationView(
                              serviceRequestId: request.id,
                            ),
                          ),
                        );
                      } : null,
                      // FASE 1: Solo si es nueva solicitud
                      onSendQuote: request.isRequestSent ? () {
                        _sendQuote(request);
                      } : null,
                      onReject: request.isRequestSent ? () {
                        _rejectRequest(request);
                      } : null,
                      // FASE 3: Solo si cliente aceptó cotización
                      onStartDiagnosis: request.isAccepted ? () {
                        _startDiagnosis(request);
                      } : null,
                      // FASE 4: Solo si está en diagnóstico
                      onRequestAdjustment: request.isDiagnosing ? () {
                        _requestAdjustment(request);
                      } : null,
                      onConfirmPrice: request.isDiagnosing ? () {
                        _confirmPrice(request);
                      } : null,
                      // FASE 5: Solo si ejecución fue confirmada
                      onComplete: request.isExecutionConfirmed ? () {
                        _completeService(request);
                      } : null,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Tab de historial
  Widget _buildHistoryRequests(String technicianId) {
    return StreamBuilder<List<ServiceRequestModel>>(
      stream: _serviceRequestService.getTechnicianRequests(technicianId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          print('❌ [TechnicianAlertsView] Error en historial: ${snapshot.error}');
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
              child: TechnicianServiceRequestCard(
                request: request,
                onTap: () {
                  _showRequestDetail(request);
                },
                // Chat solo disponible si está completado
                onOpenChat: request.isCompleted ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatConversationView(
                        serviceRequestId: request.id,
                      ),
                    ),
                  );
                } : null,
              ),
            );
          },
        );
      },
    );
  }

  /// Mostrar detalle de solicitud y permitir responder
  void _showRequestDetail(ServiceRequestModel request) {
    print('👁️ [TechnicianAlertsView] Mostrando detalle de: ${request.id}');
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
                        'Detalle de Solicitud',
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusBgColor(request.getStatusColor()),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              request.getStatusLabelForTechnician().toUpperCase(), // ⭐ PERSPECTIVA TÉCNICO
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _getStatusTextColor(request.getStatusColor()),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Fecha de creación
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
                              'Recibida: ${_formatDate(request.createdAt)}',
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
                        'Asunto del servicio',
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
                      
                      // Fotos de evidencia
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
                      
                      // Presupuesto referencial del cliente
                      const Text(
                        'Presupuesto referencial del cliente',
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Precio base',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'S/ ${request.pricing.baseReference.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Timeline de progreso
                      if (request.acceptedAt != null || request.startedAt != null || request.completedAt != null) ...[
                        const Text(
                          'Línea de tiempo',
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
                                label: 'Solicitud recibida',
                                date: request.createdAt,
                                isCompleted: true,
                              ),
                              if (request.acceptedAt != null)
                                _buildTimelineItem(
                                  icon: Icons.check_circle,
                                  label: 'Cliente aceptó cotización',
                                  date: request.acceptedAt!,
                                  isCompleted: true,
                                ),
                              if (request.startedAt != null)
                                _buildTimelineItem(
                                  icon: Icons.engineering,
                                  label: 'Diagnóstico iniciado',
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
                          'Historial de cotizaciones',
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
                              typeLabel = 'Cotización inicial';
                              break;
                            case 'adjustment':
                              icon = Icons.published_with_changes;
                              color = Colors.orange;
                              typeLabel = 'Ajuste de precio';
                              break;
                            case 'final':
                              icon = Icons.paid;
                              color = Colors.green;
                              typeLabel = 'Monto final';
                              break;
                            default:
                              icon = Icons.attach_money;
                              color = Colors.grey;
                              typeLabel = 'Cotización';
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
                      
                      // Acciones según el estado
                      if (request.isRequestSent) ...[
                        // Debug: verificar estado
                        Builder(builder: (context) {
                          print('🎯 [TechnicianAlerts] Mostrando botones para solicitud: ${request.id}, estado: ${request.status}, isRequestSent: ${request.isRequestSent}');
                          return const SizedBox.shrink();
                        }),
                        const Text(
                          'Responder solicitud',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  print('🔘 [TechnicianAlerts] Botón Cotizar presionado para: ${request.id}');
                                  Navigator.pop(context);
                                  _showQuoteDialog(request);
                                },
                                icon: const Icon(Icons.attach_money, size: 20),
                                label: const Text('Enviar Cotización'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  print('🔘 [TechnicianAlerts] Botón Rechazar presionado para: ${request.id}');
                                  Navigator.pop(context);
                                  _showRejectDialog(request);
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                                child: const Text('Rechazar'),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  /// Diálogo para enviar cotización
  void _showQuoteDialog(ServiceRequestModel request) {
    print('💬 [TechnicianAlerts] Mostrando diálogo de cotización');
    final quoteController = TextEditingController(
      text: request.pricing.baseReference.toStringAsFixed(2),
    );
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enviar Cotización'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: quoteController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Monto (S/)',
                prefixText: 'S/ ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Mensaje (opcional)',
                hintText: 'Explica tu cotización...',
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
              print('📤 [TechnicianAlerts] Enviando cotización...');
              final amount = double.tryParse(quoteController.text);
              if (amount == null || amount <= 0) {
                print('❌ [TechnicianAlerts] Monto inválido: ${quoteController.text}');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ingresa un monto válido')),
                );
                return;
              }

              try {
                print('✅ [TechnicianAlerts] Llamando addInitialQuote: requestId=${request.id}, amount=$amount');
                await _serviceRequestService.addInitialQuote(
                  requestId: request.id,
                  amount: amount,
                  message: messageController.text.trim(),
                );
                print('✅ [TechnicianAlerts] Cotización enviada exitosamente');

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cotización enviada exitosamente'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                print('❌ [TechnicianAlerts] Error al enviar cotización: $e');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
  }

  /// Diálogo para rechazar solicitud
  void _showRejectDialog(ServiceRequestModel request) {
    print('💬 [TechnicianAlerts] Mostrando diálogo de rechazo');
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rechazar Solicitud'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Motivo (opcional)',
            hintText: 'Explica por qué no puedes atender...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                print('📤 [TechnicianAlerts] Rechazando solicitud: ${request.id}');
                await _serviceRequestService.updateRequestStatus(
                  request.id,
                  'rejected_by_technician',
                );
                print('✅ [TechnicianAlerts] Solicitud rechazada exitosamente');

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Solicitud rechazada'),
                    ),
                  );
                }
              } catch (e) {
                print('❌ [TechnicianAlerts] Error al rechazar: $e');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Rechazar'),
          ),
        ],
      ),
    );
  }

  Color _getStatusBgColor(String colorName) {
    switch (colorName) {
      case 'blue':
        return Colors.blue.shade50;
      case 'info':
        return Colors.cyan.shade50;
      case 'primary':
        return AppTheme.primaryColor.withOpacity(0.1);
      case 'warning':
        return Colors.orange.shade50;
      case 'success':
        return Colors.green.shade50;
      case 'error':
        return Colors.red.shade50;
      default:
        return Colors.grey.shade100;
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

  // ============================================
  // MÉTODOS DE ACCIÓN DEL TÉCNICO
  // ============================================

  /// Enviar cotización
  void _sendQuote(ServiceRequestModel request) {
    print('💬 [TechnicianAlerts] Abriendo diálogo de cotización');
    _showQuoteDialog(request);
  }

  /// Rechazar solicitud
  void _rejectRequest(ServiceRequestModel request) {
    print('❌ [TechnicianAlerts] Abriendo diálogo de rechazo');
    _showRejectDialog(request);
  }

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
      print('❌ [TechnicianAlerts] Error al iniciar diagnóstico: $e');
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
