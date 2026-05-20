import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/status_toggle.dart';
import '../widgets/current_service_card.dart';
import '../widgets/performance_card.dart';
import '../widgets/technician_bottom_navigation.dart';
import '../widgets/technician_header.dart';
import '../widgets/sos_modal.dart';
import 'technician_provider.dart';
import 'technician_profile_view.dart';
import 'technician_schedule_view.dart';
import 'technician_alerts_view.dart';
import '../../chat/data/chat_service.dart';
import '../../servicios/data/service_request_service.dart';
import '../../servicios/data/service_request_model.dart';

/// Vista principal del Home del Técnico
class TecnicoHomeView extends StatefulWidget {
  const TecnicoHomeView({super.key});

  @override
  State<TecnicoHomeView> createState() => _TecnicoHomeViewState();
}

class _TecnicoHomeViewState extends State<TecnicoHomeView> {
  TechnicianTab _currentTab = TechnicianTab.panel;
  bool _isUpdatingStatus = false;
  final _chatService = ChatService();
  final _serviceRequestService = ServiceRequestService();

  @override
  void initState() {
    super.initState();
    _loadTechnicianData();
  }

  Future<void> _loadTechnicianData() async {
    final authProvider = context.read<AuthProvider>();
    final techProvider = context.read<TechnicianProvider>();
    final uid = authProvider.user?.uid;

    if (uid != null) {
      // Cargar datos iniciales
      await techProvider.loadTechnicianData(uid);
      // Iniciar listener en tiempo real
      techProvider.startListeningToTechnician(uid);
    }
  }

  @override
  void dispose() {
    // El provider se encarga de cancelar el listener
    super.dispose();
  }

  TechnicianStatus _stringToStatus(String status) {
    switch (status) {
      case 'available':
        return TechnicianStatus.available;
      case 'busy':
        return TechnicianStatus.busy;
      case 'offline':
      default:
        return TechnicianStatus.offline;
    }
  }

  String _statusToString(TechnicianStatus status) {
    switch (status) {
      case TechnicianStatus.available:
        return 'available';
      case TechnicianStatus.busy:
        return 'busy';
      case TechnicianStatus.offline:
        return 'offline';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userId = authProvider.user?.uid;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: _buildTabContent(),
      ),
      // ✅ FAB removido - acceso directo desde avisos
      bottomNavigationBar: userId != null
          ? StreamBuilder<int>(
              stream: _chatService.getTotalUnreadCountStream(userId),
              builder: (context, snapshot) {
                final unreadCount = snapshot.data ?? 0;
                return TechnicianBottomNavigation(
                  currentTab: _currentTab,
                  onTabChanged: (tab) {
                    setState(() => _currentTab = tab);
                    _handleTabNavigation(tab);
                  },
                  notificationCount: 2,
                  chatUnreadCount: unreadCount > 0 ? unreadCount : null,
                );
              },
            )
          : TechnicianBottomNavigation(
              currentTab: _currentTab,
              onTabChanged: (tab) {
                setState(() => _currentTab = tab);
                _handleTabNavigation(tab);
              },
              notificationCount: 2,
            ),
    );
  }

  Widget _buildTabContent() {
    switch (_currentTab) {
      case TechnicianTab.panel:
        return _buildContent();
      case TechnicianTab.notifications:
        return const TechnicianAlertsView(embedded: true); // ⭐ Embebida sin Scaffold
      case TechnicianTab.profile:
        return const TechnicianProfileView();
      default:
        return Container(); // Otros tabs se manejan con navegación
    }
  }

  void _handleTabNavigation(TechnicianTab tab) {
    switch (tab) {
      case TechnicianTab.panel:
      case TechnicianTab.notifications: // ⭐ Ahora se maneja en _buildTabContent
      case TechnicianTab.profile:
        // Ya se manejan en _buildTabContent
        break;
      case TechnicianTab.agenda:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const TechnicianScheduleView(),
          ),
        ).then((selectedTab) {
          // Si regresa con un tab específico, cambiar a ese tab
          if (selectedTab is TechnicianTab) {
            setState(() => _currentTab = selectedTab);
          } else {
            // Si cierra sin seleccionar, volver al panel
            setState(() => _currentTab = TechnicianTab.panel);
          }
        });
        break;
    }
  }

  Widget _buildContent() {
    final authProvider = context.watch<AuthProvider>();
    final techProvider = context.watch<TechnicianProvider>();
    final userId = authProvider.user?.uid;
    final fullName = authProvider.userName ?? 'Técnico';
    final firstName = fullName.split(' ').first;

    if (userId == null) {
      return const Center(child: Text('Error: Usuario no autenticado'));
    }

    return Column(
      children: [
        // Header
        TechnicianHeader(
          firstName: firstName,
          photoUrl: authProvider.userPhotoUrl,
          onSOSPressed: _showSOSModal,
          onSettingsPressed: () {
            // TODO: Abrir configuración
          },
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _loadTechnicianData(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Toggle de estado destacado
                  _buildStatusCard(userId, techProvider),
                  const SizedBox(height: 16),

                  // Solicitudes pendientes (StreamBuilder)
                  StreamBuilder<List<ServiceRequestModel>>(
                    stream: _serviceRequestService.getTechnicianRequests(userId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final allRequests = snapshot.data ?? [];
                      final newRequests = allRequests.where((r) => r.isRequestSent).toList();
                      final activeRequests = allRequests.where((r) => 
                        r.isAccepted || r.isDiagnosing || r.isExecutionConfirmed || r.isInProgress
                      ).toList();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Solicitudes nuevas
                          if (newRequests.isNotEmpty) ...[
                            _buildSectionHeader(
                              'Solicitudes Nuevas',
                              badge: '${newRequests.length}',
                              badgeColor: Colors.orange,
                            ),
                            const SizedBox(height: 12),
                            ...newRequests.take(3).map((request) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildRequestPreviewCard(request, isNew: true),
                            )),
                            if (newRequests.length > 3)
                              Center(
                                child: TextButton.icon(
                                  onPressed: () {
                                    setState(() => _currentTab = TechnicianTab.notifications);
                                  },
                                  icon: const Icon(Icons.visibility),
                                  label: Text('Ver ${newRequests.length - 3} más'),
                                ),
                              ),
                            const SizedBox(height: 24),
                          ],

                          // Servicios en curso
                          if (activeRequests.isNotEmpty) ...[
                            _buildSectionHeader(
                              'En Curso',
                              badge: '${activeRequests.length}',
                              badgeColor: AppTheme.primaryColor,
                            ),
                            const SizedBox(height: 12),
                            ...activeRequests.take(2).map((request) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildRequestPreviewCard(request, isNew: false),
                            )),
                            const SizedBox(height: 24),
                          ],

                          // Estadísticas del día
                          _buildTodayStats(allRequests),
                          const SizedBox(height: 24),

                          // Desempeño
                          _buildSectionHeader('Mi Desempeño'),
                          const SizedBox(height: 12),
                          PerformanceCard(
                            rating: 4.8,
                            reviewCount: 42,
                            ratingDistribution: {
                              5: 78,
                              4: 15,
                              3: 5,
                              2: 2,
                            },
                          ),
                          const SizedBox(height: 24),

                          // Accesos rápidos
                          _buildQuickActions(),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard(String technicianId, TechnicianProvider techProvider) {
    final currentStatus = _stringToStatus(techProvider.availabilityStatus);
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.work_outline,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estado de Servicio',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getStatusLabel(currentStatus),
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          StatusToggle(
            currentStatus: currentStatus,
            isLoading: _isUpdatingStatus,
            onStatusChanged: (newStatus) async {
              setState(() => _isUpdatingStatus = true);

              final success = await techProvider.updateAvailabilityStatus(
                technicianId,
                _statusToString(newStatus),
              );

              if (mounted) {
                setState(() => _isUpdatingStatus = false);

                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_getStatusMessage(newStatus)),
                      backgroundColor: _getStatusColor(newStatus),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(TechnicianStatus status) {
    switch (status) {
      case TechnicianStatus.available:
        return 'Disponible';
      case TechnicianStatus.busy:
        return 'Ocupado';
      case TechnicianStatus.offline:
        return 'Desconectado';
    }
  }

  Widget _buildRequestPreviewCard(ServiceRequestModel request, {required bool isNew}) {
    return InkWell(
      onTap: () {
        setState(() => _currentTab = TechnicianTab.notifications);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isNew
              ? Border.all(color: Colors.orange.withOpacity(0.3), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isNew)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.orange,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'NUEVA',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      request.getStatusLabelForTechnician().toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                const Spacer(),
                Text(
                  'S/ ${request.pricing.currentPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    request.addressSnapshot.alias,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (request.scheduledDate != null && request.scheduledTime != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    '${request.scheduledDate} ${request.scheduledTime}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTodayStats(List<ServiceRequestModel> allRequests) {
    final completedToday = allRequests.where((r) => r.isCompleted).length;
    final activeToday = allRequests.where((r) => 
      r.isAccepted || r.isDiagnosing || r.isExecutionConfirmed || r.isInProgress
    ).length;
    final totalEarnings = allRequests
        .where((r) => r.isCompleted)
        .fold(0.0, (sum, r) => sum + r.pricing.currentPrice);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Resumen de Hoy',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  // Ir a agenda
                  setState(() => _currentTab = TechnicianTab.agenda);
                  _handleTabNavigation(TechnicianTab.agenda);
                },
                child: const Text('Ver agenda'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  icon: Icons.check_circle_outline,
                  label: 'Completados',
                  value: completedToday.toString(),
                  color: Colors.green,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.work_outline,
                  label: 'En curso',
                  value: activeToday.toString(),
                  color: AppTheme.primaryColor,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.account_balance_wallet,
                  label: 'Ganado',
                  value: 'S/ ${totalEarnings.toStringAsFixed(0)}',
                  color: Colors.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _QuickActionButton(
            icon: Icons.calendar_today,
            label: 'Agenda',
            color: AppTheme.primaryColor,
            onTap: () {
              setState(() => _currentTab = TechnicianTab.agenda);
              _handleTabNavigation(TechnicianTab.agenda);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.payments,
            label: 'Pagos',
            color: Colors.purple,
            onTap: () {
              // TODO: Ir a pagos
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.history,
            label: 'Historial',
            color: Colors.orange,
            onTap: () {
              // TODO: Ir a historial
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMainCard(String? technicianId) {
    // Leer estado actual desde Firebase en tiempo real usando context.watch para reconstruir cuando cambie
    final techProvider = context.watch<TechnicianProvider>();
    final currentStatus = _stringToStatus(techProvider.availabilityStatus);
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Balance y Agenda
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.account_balance_wallet,
                  label: 'Balance actual',
                  value: 'S/ 450.00',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.calendar_today,
                  label: 'Agenda hoy',
                  value: '3 citas',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Toggle de estado conectado con Firebase en tiempo real
          StatusToggle(
            currentStatus: currentStatus,
            isLoading: _isUpdatingStatus,
            onStatusChanged: (newStatus) async {
              if (technicianId == null) return;

              setState(() => _isUpdatingStatus = true);

              final techProvider = context.read<TechnicianProvider>();
              final success = await techProvider.updateAvailabilityStatus(
                technicianId,
                _statusToString(newStatus),
              );

              if (mounted) {
                setState(() => _isUpdatingStatus = false);

                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_getStatusMessage(newStatus)),
                      backgroundColor: _getStatusColor(newStatus),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Error al actualizar estado'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }

  String _getStatusMessage(TechnicianStatus status) {
    switch (status) {
      case TechnicianStatus.available:
        return '✅ Ahora estás disponible para recibir solicitudes';
      case TechnicianStatus.busy:
        return '🔴 Marcado como ocupado';
      case TechnicianStatus.offline:
        return '⚫ Desconectado del sistema';
    }
  }

  Color _getStatusColor(TechnicianStatus status) {
    switch (status) {
      case TechnicianStatus.available:
        return const Color(0xFF2E7D32);
      case TechnicianStatus.busy:
        return const Color(0xFFD32F2F);
      case TechnicianStatus.offline:
        return Colors.grey[700]!;
    }
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xFF1E88E5)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppTheme.primaryColor,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {String? badge, Color? badgeColor, String? actionText}) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        if (badge != null) ...[
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: (badgeColor ?? AppTheme.primaryColor).withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badge,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: badgeColor ?? AppTheme.primaryColor,
              ),
            ),
          ),
        ],
        const Spacer(),
        if (actionText != null)
          TextButton(
            onPressed: () {
              // TODO: Acción
            },
            child: Text(
              actionText,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
      ],
    );
  }

  void _showSOSModal() {
    SosModal.show(
      context,
      onConfirm: (type, shareLocation) {
        // TODO: Manejar emergencia
        String message = '';
        switch (type) {
          case EmergencyType.danger:
            message = 'Emergencia: Me siento en peligro';
            break;
          case EmergencyType.conflictiveClient:
            message = 'Emergencia: Cliente conflictivo';
            break;
          case EmergencyType.medical:
            message = 'Emergencia médica';
            break;
          case EmergencyType.support:
            message = 'Solicitud de soporte';
            break;
        }

        if (shareLocation) {
          message += ' (con ubicación compartida)';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red[700],
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }
}

/// Botón de acción rápida
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
