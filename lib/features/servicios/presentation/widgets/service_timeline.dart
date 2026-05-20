import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/service_request_model.dart';

/// Timeline visual del progreso del servicio
/// Muestra el estado actual y siguientes pasos en el flujo TEKU
class ServiceTimeline extends StatelessWidget {
  final ServiceRequestModel request;

  const ServiceTimeline({
    super.key,
    required this.request,
  });

  @override
  Widget build(BuildContext context) {
    final steps = _getTimelineSteps();
    final currentStepIndex = _getCurrentStepIndex();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.timeline,
                color: AppTheme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Progreso del servicio',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...List.generate(steps.length, (index) {
            final step = steps[index];
            final isCompleted = index < currentStepIndex;
            final isCurrent = index == currentStepIndex;
            final isLast = index == steps.length - 1;

            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Indicador
                    Column(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isCompleted || isCurrent
                                ? AppTheme.primaryColor
                                : Colors.grey.shade300,
                            shape: BoxShape.circle,
                            border: isCurrent
                                ? Border.all(
                                    color: AppTheme.primaryColor,
                                    width: 3,
                                  )
                                : null,
                          ),
                          child: Center(
                            child: isCompleted
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 18,
                                  )
                                : isCurrent
                                    ? Container(
                                        width: 12,
                                        height: 12,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                      )
                                    : Text(
                                        '${index + 1}',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                          ),
                        ),
                        if (!isLast)
                          Container(
                            width: 2,
                            height: 40,
                            color: isCompleted
                                ? AppTheme.primaryColor
                                : Colors.grey.shade300,
                          ),
                      ],
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Contenido
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            step['title']!,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                              color: isCompleted || isCurrent
                                  ? AppTheme.textPrimary
                                  : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            step['description']!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          if (step['timestamp'] != null) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 12,
                                  color: Colors.grey.shade500,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  step['timestamp']!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500,
                                    fontStyle: FontStyle.italic,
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
                if (!isLast) const SizedBox(height: 8),
              ],
            );
          }),
          
          // Siguiente paso esperado
          if (currentStepIndex < steps.length - 1) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue.shade700,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _getNextStepMessage(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Map<String, String?>> _getTimelineSteps() {
    // Pasos básicos del flujo TEKU
    final baseSteps = <Map<String, String?>>[
      {
        'title': 'Solicitud enviada',
        'description': 'El técnico recibió tu solicitud',
        'timestamp': _formatTimestamp(request.createdAt),
      },
      {
        'title': 'Cotización recibida',
        'description': 'El técnico envió su propuesta',
        'timestamp': request.pricing.initialQuote != null &&
                request.quoteHistory.isNotEmpty
            ? _formatTimestamp(request.quoteHistory.first.createdAt)
            : null,
      },
      {
        'title': 'Propuesta aceptada',
        'description': 'Acuerdo inicial confirmado',
        'timestamp':
            request.acceptedAt != null ? _formatTimestamp(request.acceptedAt!) : null,
      },
    ];

    // Agregar diagnóstico si aplica
    if (!request.isEmergency) {
      baseSteps.add({
        'title': 'Diagnóstico en sitio',
        'description': 'Evaluación de condiciones reales',
        'timestamp': request.startedAt != null
            ? _formatTimestamp(request.startedAt!)
            : null,
      });
    }

    // Paso final
    baseSteps.add({
      'title': 'Servicio completado',
      'description': 'Trabajo finalizado exitosamente',
      'timestamp': request.completedAt != null
          ? _formatTimestamp(request.completedAt!)
          : null,
    });

    return baseSteps;
  }

  int _getCurrentStepIndex() {
    if (request.isCompleted) return _getTimelineSteps().length - 1;
    if (request.isExecutionConfirmed || request.isDiagnosing) {
      return request.isEmergency ? 3 : 4;
    }
    if (request.isAccepted) return 2;
    if (request.isQuoted) return 1;
    return 0;
  }

  String _getNextStepMessage() {
    if (request.isRequestSent) {
      return 'Esperando que el técnico revise y envíe su cotización';
    } else if (request.isQuoted) {
      return 'Revisa y acepta la cotización para continuar';
    } else if (request.isAccepted) {
      return 'El técnico se dirigirá a tu ubicación pronto';
    } else if (request.isDiagnosing) {
      return 'El técnico está evaluando. Puede confirmar el precio o solicitar ajuste';
    } else if (request.isPriceAdjustmentRequired) {
      return 'Revisa el ajuste económico propuesto por el técnico';
    } else if (request.isExecutionConfirmed) {
      return 'Servicio en ejecución. El técnico te notificará al finalizar';
    }
    return 'En proceso...';
  }

  String _formatTimestamp(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) {
      return 'Justo ahora';
    } else if (diff.inMinutes < 60) {
      return 'Hace ${diff.inMinutes} min';
    } else if (diff.inHours < 24) {
      return 'Hace ${diff.inHours}h';
    } else if (diff.inDays == 1) {
      return 'Ayer ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays < 7) {
      return 'Hace ${diff.inDays} días';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
