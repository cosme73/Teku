import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/data/technician_model.dart';
import '../../../auth/data/user_model.dart';
import '../../data/service_request_model.dart';

/// Card de solicitud de servicio para CLIENTE
/// Muestra: foto del técnico, nombre, calificación, estado, etc.
class ClientServiceRequestCard extends StatelessWidget {
  final ServiceRequestModel request;
  final VoidCallback? onTap;
  final VoidCallback? onAcceptQuote;
  final VoidCallback? onRejectQuote;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirmExecution;
  final VoidCallback? onOpenChat;

  const ClientServiceRequestCard({
    super.key,
    required this.request,
    this.onTap,
    this.onAcceptQuote,
    this.onRejectQuote,
    this.onCancel,
    this.onConfirmExecution,
    this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<TechnicianModel?>(
      future: _loadTechnicianData(request.technicianId),
      builder: (context, snapshot) {
        final technician = snapshot.data;
        
        return GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
              border: request.isActive
                  ? Border.all(color: AppTheme.primaryColor.withOpacity(0.3), width: 1.5)
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Estado + ID
                  Row(
                    children: [
                      _buildStatusBadge(),
                      const SizedBox(width: 8),
                      Text(
                        '#${request.id.substring(0, 8).toUpperCase()}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      _buildServiceTypeIcon(),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Título del servicio
                  Text(
                    request.subject,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Fecha y hora programada (si existe)
                  if (request.scheduledDate != null && request.scheduledTime != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.purple.shade200),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.schedule, size: 12, color: Colors.purple.shade700),
                            const SizedBox(width: 4),
                            Text(
                              'Programado: ${request.scheduledDate} ${request.scheduledTime}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.purple.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                  // Dirección
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          request.addressSnapshot.fullAddress,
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
                  
                  const SizedBox(height: 16),
                  
                  // Información del técnico
                  if (technician != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          // Foto del técnico
                          FutureBuilder<String?>(
                            future: _getPhotoUrl(request.technicianId),
                            builder: (context, photoSnapshot) {
                              return CircleAvatar(
                                radius: 22,
                                backgroundImage: photoSnapshot.data != null
                                    ? NetworkImage(photoSnapshot.data!)
                                    : null,
                                backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                                child: photoSnapshot.data == null
                                    ? Text(
                                        technician.specialty.isNotEmpty
                                            ? technician.specialty[0][0].toUpperCase()
                                            : 'T',
                                        style: const TextStyle(
                                          color: AppTheme.primaryColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )
                                    : null,
                              );
                            },
                          ),
                          
                          const SizedBox(width: 12),
                          
                          // Nombre y rating
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FutureBuilder<String>(
                                  future: _getTechnicianName(request.technicianId),
                                  builder: (context, nameSnapshot) {
                                    return Text(
                                      nameSnapshot.data ?? 'Técnico',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    );
                                  },
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      size: 14,
                                      color: Colors.amber,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${technician.rating.average.toStringAsFixed(1)} • ${technician.specialty.isNotEmpty ? technician.specialty[0] : 'General'}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          
                          // Botones de acción (chat y llamada)
                          if (request.isActive) ...[
                            // Chat button - solo visible cuando está aceptado o después
                            if ((request.isAccepted || 
                                 request.isDiagnosing || 
                                 request.isPriceAdjustmentRequired || 
                                 request.isExecutionConfirmed || 
                                 request.isInProgress || 
                                 request.isCompleted) && onOpenChat != null)
                              IconButton(
                                icon: const Icon(Icons.chat_bubble_outline, size: 20),
                                color: AppTheme.primaryColor,
                                onPressed: onOpenChat,
                              ),
                            IconButton(
                              icon: const Icon(Icons.call, size: 20),
                              color: AppTheme.primaryColor,
                              onPressed: () {
                                // TODO: Llamar
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  
                  // Estado específico y acciones
                  _buildStatusSpecificContent(context),
                  
                  // Footer: Precio y fecha
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Precio',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _getPriceDisplay(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Creado',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatDate(request.createdAt),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge() {
    Color bgColor;
    Color textColor;
    
    switch (request.getStatusColor()) {
      case 'blue':
        bgColor = Colors.blue.shade50;
        textColor = Colors.blue.shade700;
        break;
      case 'info':
        bgColor = Colors.cyan.shade50;
        textColor = Colors.cyan.shade700;
        break;
      case 'primary':
        bgColor = AppTheme.primaryColor.withOpacity(0.1);
        textColor = AppTheme.primaryColor;
        break;
      case 'warning':
        bgColor = Colors.orange.shade50;
        textColor = Colors.orange.shade700;
        break;
      case 'success':
        bgColor = Colors.green.shade50;
        textColor = Colors.green.shade700;
        break;
      case 'error':
        bgColor = Colors.red.shade50;
        textColor = Colors.red.shade700;
        break;
      default:
        bgColor = Colors.grey.shade100;
        textColor = Colors.grey.shade700;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        request.getStatusLabelForClient().toUpperCase(), // ⭐ CLIENTE
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: textColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildServiceTypeIcon() {
    if (request.isEmergency) {
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.emergency,
          size: 16,
          color: Colors.red.shade700,
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.schedule,
        size: 16,
        color: Colors.blue.shade700,
      ),
    );
  }

  Widget _buildStatusSpecificContent(BuildContext context) {
    // FASE 1: Intención - Esperando respuesta
    if (request.isRequestSent) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(AppTheme.primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Esperando respuesta del técnico...',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade900,
                ),
              ),
            ),
            if (onCancel != null)
              TextButton(
                onPressed: onCancel,
                child: Text('Cancelar', style: TextStyle(fontSize: 12, color: Colors.red.shade700)),
              ),
          ],
        ),
      );
    }
    
    // FASE 2: Propuesta - Cotización recibida
    if (request.isQuoted) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.attach_money, color: Colors.green.shade700, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Cotización: S/ ${request.pricing.initialQuote?.toStringAsFixed(2) ?? request.pricing.currentPrice.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAcceptQuote,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Aceptar', style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onRejectQuote,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Rechazar', style: TextStyle(fontSize: 13)),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    
    // FASE 3: Aceptación - Esperando que técnico inicie
    if (request.isAccepted) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.blue.shade700, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '✅ Cotización aceptada. Esperando que el técnico confirme...',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade900,
                ),
              ),
            ),
            if (onCancel != null)
              IconButton(
                icon: Icon(Icons.cancel_outlined, color: Colors.red.shade700, size: 20),
                onPressed: onCancel,
                tooltip: 'Cancelar',
              ),
          ],
        ),
      );
    }
    
    // FASE 4: Diagnóstico - Técnico evaluando
    if (request.isDiagnosing) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.engineering, color: Colors.orange.shade700, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '🔍 Técnico realizando diagnóstico en sitio...',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.orange.shade900,
                ),
              ),
            ),
          ],
        ),
      );
    }
    
    // FASE 5: Ajuste de precio requerido
    if (request.isPriceAdjustmentRequired) {
      final adjustedPrice = request.pricing.updatedQuote ?? request.pricing.currentPrice;
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.amber.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber, color: Colors.amber.shade700, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ajuste de precio solicitado',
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
              'Nuevo monto: S/ ${adjustedPrice.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.amber.shade900,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onConfirmExecution,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Aceptar ajuste', style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Cancelar', style: TextStyle(fontSize: 11)),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    
    // FASE 5: Ejecución confirmada
    if (request.isExecutionConfirmed) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.build_circle, color: Colors.green.shade700, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '🔨 Técnico ejecutando el servicio...',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade900,
                ),
              ),
            ),
          ],
        ),
      );
    }
    
    return const SizedBox.shrink();
  }

  String _getPriceDisplay() {
    if (request.pricing.finalAmount != null) {
      return 'S/ ${request.pricing.finalAmount!.toStringAsFixed(2)}';
    }
    if (request.pricing.updatedQuote != null) {
      return 'S/ ${request.pricing.updatedQuote!.toStringAsFixed(2)}';
    }
    if (request.pricing.initialQuote != null) {
      return 'S/ ${request.pricing.initialQuote!.toStringAsFixed(2)}';
    }
    return 'S/ ${request.pricing.baseReference.toStringAsFixed(2)} (Ref.)';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inMinutes < 60) {
      return 'Hace ${diff.inMinutes} min';
    } else if (diff.inHours < 24) {
      return 'Hace ${diff.inHours}h';
    } else if (diff.inDays < 7) {
      return 'Hace ${diff.inDays}d';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Future<TechnicianModel?> _loadTechnicianData(String technicianId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('technicians')
          .doc(technicianId)
          .get();
      
      if (doc.exists) {
        return TechnicianModel.fromFirestore(doc);
      }
    } catch (e) {
      print('Error cargando técnico: $e');
    }
    return null;
  }

  Future<String?> _getPhotoUrl(String technicianId) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(technicianId)
          .get();
      
      if (userDoc.exists) {
        return userDoc.data()?['photoUrl'] as String?;
      }
    } catch (e) {
      print('Error cargando foto: $e');
    }
    return null;
  }

  Future<String> _getTechnicianName(String technicianId) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(technicianId)
          .get();
      
      if (userDoc.exists) {
        return userDoc.data()?['fullName'] as String? ?? 'Técnico';
      }
    } catch (e) {
      print('Error cargando nombre: $e');
    }
    return 'Técnico';
  }
}

/// Card de solicitud de servicio para TÉCNICO
/// Muestra: foto del cliente, nombre, estado, etc.
class TechnicianServiceRequestCard extends StatelessWidget {
  final ServiceRequestModel request;
  final VoidCallback? onTap;
  final VoidCallback? onSendQuote;
  final VoidCallback? onReject;
  final VoidCallback? onStartDiagnosis;
  final VoidCallback? onRequestAdjustment;
  final VoidCallback? onConfirmPrice;
  final VoidCallback? onComplete;
  final VoidCallback? onOpenChat;

  TechnicianServiceRequestCard({
    super.key,
    required this.request,
    this.onTap,
    this.onSendQuote,
    this.onReject,
    this.onStartDiagnosis,
    this.onRequestAdjustment,
    this.onConfirmPrice,
    this.onComplete,
    this.onOpenChat,
  }) {
    // 🔍 DEBUG: Ver qué callbacks se pasan al constructor
    print('🏗️ [TechnicianCard Constructor] ID: ${request.id.substring(0, 8)}, status: ${request.status}, '
        'callbacks: sendQuote=${onSendQuote != null}, reject=${onReject != null}, startDiag=${onStartDiagnosis != null}');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: _loadClientData(request.clientId),
      builder: (context, snapshot) {
        final client = snapshot.data;
        
        return GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
              border: request.isRequestSent
                  ? Border.all(color: Colors.orange.withOpacity(0.5), width: 2)
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Estado + ID + Tiempo
                  Row(
                    children: [
                      _buildStatusBadge(),
                      const SizedBox(width: 8),
                      Text(
                        '#${request.id.substring(0, 8).toUpperCase()}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.access_time, size: 11, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(
                              _getRelativeTime(request.createdAt),
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildServiceTypeIcon(),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Título del servicio
                  Text(
                    request.subject,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Fecha y hora programada (si existe)
                  if (request.scheduledDate != null && request.scheduledTime != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.purple.shade200),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.schedule, size: 12, color: Colors.purple.shade700),
                            const SizedBox(width: 4),
                            Text(
                              'Programado: ${request.scheduledDate} ${request.scheduledTime}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.purple.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                  // Dirección
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          request.addressSnapshot.fullAddress,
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
                  
                  const SizedBox(height: 16),
                  
                  // Información del cliente
                  if (client != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          // Foto del cliente
                          CircleAvatar(
                            radius: 22,
                            backgroundImage: client.photoUrl != null && client.photoUrl!.isNotEmpty
                                ? NetworkImage(client.photoUrl!)
                                : null,
                            backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                            child: client.photoUrl == null || client.photoUrl!.isEmpty
                                ? Text(
                                    client.fullName.isNotEmpty
                                        ? client.fullName[0].toUpperCase()
                                        : 'C',
                                    style: const TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                          
                          const SizedBox(width: 12),
                          
                          // Nombre
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  client.fullName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Cliente TEKU',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          // Botones de acción
                          if (request.isActive) ...[
                            // Chat button - solo visible cuando está aceptado o después
                            if ((request.isAccepted || 
                                 request.isDiagnosing || 
                                 request.isPriceAdjustmentRequired || 
                                 request.isExecutionConfirmed || 
                                 request.isInProgress || 
                                 request.isCompleted) && onOpenChat != null)
                              IconButton(
                                icon: const Icon(Icons.chat_bubble_outline, size: 20),
                                color: AppTheme.primaryColor,
                                onPressed: onOpenChat,
                              ),
                            IconButton(
                              icon: const Icon(Icons.call, size: 20),
                              color: AppTheme.primaryColor,
                              onPressed: () {
                                // TODO: Llamar
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  
                  // Estado específico y acciones
                  _buildStatusSpecificContent(context),
                  
                  // Footer: Precio y fecha
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.pricing.initialQuote != null 
                                ? 'Mi cotización' 
                                : 'Presupuesto ref.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'S/ ${request.pricing.currentPrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Recibido',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatDate(request.createdAt),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge() {
    Color bgColor;
    Color textColor;
    
    switch (request.getStatusColor()) {
      case 'blue':
        bgColor = Colors.blue.shade50;
        textColor = Colors.blue.shade700;
        break;
      case 'info':
        bgColor = Colors.cyan.shade50;
        textColor = Colors.cyan.shade700;
        break;
      case 'primary':
        bgColor = AppTheme.primaryColor.withOpacity(0.1);
        textColor = AppTheme.primaryColor;
        break;
      case 'warning':
        bgColor = Colors.orange.shade50;
        textColor = Colors.orange.shade700;
        break;
      case 'success':
        bgColor = Colors.green.shade50;
        textColor = Colors.green.shade700;
        break;
      case 'error':
        bgColor = Colors.red.shade50;
        textColor = Colors.red.shade700;
        break;
      default:
        bgColor = Colors.grey.shade100;
        textColor = Colors.grey.shade700;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        request.getStatusLabelForTechnician().toUpperCase(), // ⭐ TÉCNICO
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: textColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildServiceTypeIcon() {
    if (request.isEmergency) {
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.emergency,
          size: 16,
          color: Colors.red.shade700,
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.schedule,
        size: 16,
        color: Colors.blue.shade700,
      ),
    );
  }

  Widget _buildStatusSpecificContent(BuildContext context) {
    // FASE 1: Intención - Nueva solicitud recibida
    if (request.isRequestSent) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.notification_important, color: Colors.orange.shade700, size: 20),
                const SizedBox(width: 8),
                Text(
                  '¡Nueva solicitud!',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onSendQuote,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Enviar cotización', style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Rechazar', style: TextStyle(fontSize: 13)),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    
    // FASE 2: Propuesta - Esperando respuesta del cliente
    if (request.isQuoted) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppTheme.primaryColor)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Cotización enviada. Esperando respuesta del cliente...',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade900,
                ),
              ),
            ),
          ],
        ),
      );
    }
    
    // FASE 3: Aceptación - Cliente aceptó, listo para iniciar
    if (request.isAccepted) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: onStartDiagnosis,
              icon: const Icon(Icons.engineering, size: 18),
              label: const Text('Iniciar diagnóstico', style: TextStyle(fontSize: 13)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 10),
                minimumSize: const Size(double.infinity, 0),
              ),
            ),
          ],
        ),
      );
    }
    
    // FASE 4: Diagnóstico - Evaluando en sitio
    if (request.isDiagnosing) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(10),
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
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onConfirmPrice,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Precio OK', style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onRequestAdjustment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.shade600,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Ajustar precio', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    
    // FASE 5: Ajuste solicitado - Esperando confirmación del cliente
    if (request.isPriceAdjustmentRequired) {
      final adjustedPrice = request.pricing.updatedQuote ?? request.pricing.currentPrice;
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.schedule, color: Colors.amber.shade700, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ajuste enviado: S/ ${adjustedPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade900,
                    ),
                  ),
                  Text(
                    'Esperando confirmación del cliente...',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    
    // FASE 5: Ejecución confirmada - Trabajando
    if (request.isExecutionConfirmed) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.build_circle, color: Colors.green.shade700, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '🔨 Ejecutando servicio',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: onComplete,
              icon: const Icon(Icons.check_circle, size: 18),
              label: const Text('Marcar como completado', style: TextStyle(fontSize: 13)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                padding: const EdgeInsets.symmetric(vertical: 10),
                minimumSize: const Size(double.infinity, 0),
              ),
            ),
          ],
        ),
      );
    }
    
    return const SizedBox.shrink();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inMinutes < 60) {
      return 'Hace ${diff.inMinutes} min';
    } else if (diff.inHours < 24) {
      return 'Hace ${diff.inHours}h';
    } else if (diff.inDays < 7) {
      return 'Hace ${diff.inDays}d';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _getRelativeTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inMinutes < 1) {
      return 'Ahora';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h';
    } else if (diff.inDays < 30) {
      return '${diff.inDays}d';
    } else {
      return '${(diff.inDays / 30).floor()}mes';
    }
  }

  Future<UserModel?> _loadClientData(String clientId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(clientId)
          .get();
      
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
    } catch (e) {
      print('Error cargando cliente: $e');
    }
    return null;
  }
}

