import 'package:flutter/material.dart';

/// Marcador circular con foto de perfil del técnico para el mapa
/// El borde cambia de color según el estado de disponibilidad
class TechnicianMapMarker extends StatelessWidget {
  final String? photoUrl;
  final String availabilityStatus; // 'available', 'busy', 'offline'
  final VoidCallback? onTap;
  final bool isSelected;

  const TechnicianMapMarker({
    super.key,
    this.photoUrl,
    this.availabilityStatus = 'offline',
    this.onTap,
    this.isSelected = false,
  });

  /// Obtener color del borde según estado de disponibilidad
  Color _getBorderColor() {
    switch (availabilityStatus) {
      case 'available':
        return const Color(0xFF10B981); // Verde
      case 'busy':
        return const Color(0xFFEF4444); // Rojo
      case 'offline':
      default:
        return const Color(0xFF9CA3AF); // Gris
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: _getBorderColor(),
            width: isSelected ? 4 : 3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipOval(
          child: photoUrl != null && photoUrl!.isNotEmpty
              ? Image.network(
                  photoUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildPlaceholder();
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return _buildPlaceholder();
                  },
                )
              : _buildPlaceholder(),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      child: Icon(
        Icons.person,
        color: Colors.grey.shade400,
        size: 20,
      ),
    );
  }
}
