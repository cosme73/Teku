import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Helper para formatear especialidades
String formatSpecialtyDisplay(List<String> specialties) {
  if (specialties.isEmpty) return 'General';
  if (specialties.length == 1) return specialties[0];
  return '${specialties[0]}...';
}

/// Modelo simple de técnico para UI
class TechnicianCardData {
  final String id;
  final String name;
  final List<String> specialty;
  final String? photoUrl;
  final double rating;
  final int reviewsCount;
  final String? distance;
  final bool isVerified;
  final double? trustScore;
  final String availabilityStatus; // 'available', 'busy', 'offline'

  const TechnicianCardData({
    required this.id,
    required this.name,
    required this.specialty,
    this.photoUrl,
    required this.rating,
    required this.reviewsCount,
    this.distance,
    this.isVerified = false,
    this.trustScore,
    this.availabilityStatus = 'offline',
  });
}

/// Tarjeta de técnico reutilizable
class TechnicianCard extends StatelessWidget {
  final TechnicianCardData technician;
  final VoidCallback? onTap;
  final VoidCallback? onContact;
  final bool showDistance;
  final bool showContactButton;

  const TechnicianCard({
    super.key,
    required this.technician,
    this.onTap,
    this.onContact,
    this.showDistance = true,
    this.showContactButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade200,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Contenido principal
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Foto de perfil
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage:
                          technician.photoUrl != null ? NetworkImage(technician.photoUrl!) : null,
                      child: technician.photoUrl == null
                          ? Icon(
                              Icons.person,
                              size: 32,
                              color: Colors.grey.shade400,
                            )
                          : null,
                    ),
                    if (technician.isVerified)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.verified,
                            color: AppTheme.successColor,
                            size: 18,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                // Información
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        technician.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatSpecialtyDisplay(technician.specialty),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  const SizedBox(height: 8),
                  // Rating y distancia
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            technician.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${technician.reviewsCount})',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      if (showDistance && technician.distance != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Colors.grey.shade600,
                              size: 14,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              technician.distance!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  // Trust Score (opcional)
                  if (technician.trustScore != null && !showContactButton) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.security,
                            color: AppTheme.successColor,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Confianza: ${(technician.trustScore! * 100).toInt()}%',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.successColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        
        // Badge de disponibilidad (parte superior derecha)
        Positioned(
          top: 0,
          right: 0,
          child: _buildStatusBadge(technician.availabilityStatus),
        ),
        
        // Botón de contacto pequeño (derecha)
        if (showContactButton)
          Positioned(
            bottom: 0,
            right: 0,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onContact,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.chat_bubble_outline,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

  /// Badge de estado de disponibilidad
  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status) {
      case 'available':
        bgColor = const Color(0xFF10B981);
        textColor = Colors.white;
        label = 'Disponible';
        break;
      case 'busy':
        bgColor = const Color(0xFFEF4444);
        textColor = Colors.white;
        label = 'Ocupado';
        break;
      case 'offline':
      default:
        bgColor = const Color(0xFF9CA3AF);
        textColor = Colors.white;
        label = 'No disponible';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

/// Lista horizontal de técnicos (para carrusel)
class TechniciansCarousel extends StatelessWidget {
  final String title;
  final List<TechnicianCardData> technicians;
  final ValueChanged<TechnicianCardData>? onTechnicianTap;

  const TechniciansCarousel({
    super.key,
    required this.title,
    required this.technicians,
    this.onTechnicianTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade50,
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // TODO: Ver todos los técnicos
                  },
                  child: const Text(
                    'Ver todos',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 145,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: technicians.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final technician = technicians[index];
                return TechnicianCard(
                  technician: technician,
                  onTap: () => onTechnicianTap?.call(technician),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
