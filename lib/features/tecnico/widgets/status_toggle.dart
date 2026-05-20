import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

enum TechnicianStatus {
  available,  // Disponible - acepta pedidos
  busy,       // Ocupado - no acepta pedidos temporalmente
  offline,    // No disponible - fuera de servicio
}

/// Toggle para el estado del técnico (Disponible/Ocupado/No disponible)
class StatusToggle extends StatelessWidget {
  final TechnicianStatus currentStatus;
  final ValueChanged<TechnicianStatus> onStatusChanged;
  final bool isLoading;

  const StatusToggle({
    super.key,
    required this.currentStatus,
    required this.onStatusChanged,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 56,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              // Disponible
              Expanded(
                child: _ToggleButton(
                  icon: Icons.check_circle_outline,
                  activeIcon: Icons.check_circle,
                  label: 'Disponible',
                  isSelected: currentStatus == TechnicianStatus.available,
                  onTap: isLoading ? null : () => onStatusChanged(TechnicianStatus.available),
                  selectedColor: const Color(0xFF2E7D32), // Verde
                  unselectedColor: Colors.grey[400]!,
                ),
              ),
              const SizedBox(width: 8),
              // Ocupado
              Expanded(
                child: _ToggleButton(
                  icon: Icons.do_not_disturb_on_outlined,
                  activeIcon: Icons.do_not_disturb_on,
                  label: 'Ocupado',
                  isSelected: currentStatus == TechnicianStatus.busy,
                  onTap: isLoading ? null : () => onStatusChanged(TechnicianStatus.busy),
                  selectedColor: const Color(0xFFD32F2F), // Rojo
                  unselectedColor: Colors.grey[400]!,
                ),
              ),
              const SizedBox(width: 8),
              // No disponible
              Expanded(
                child: _ToggleButton(
                  icon: Icons.power_settings_new,
                  activeIcon: Icons.power_settings_new,
                  label: 'Offline',
                  isSelected: currentStatus == TechnicianStatus.offline,
                  onTap: isLoading ? null : () => onStatusChanged(TechnicianStatus.offline),
                  selectedColor: Colors.grey[700]!, // Gris oscuro
                  unselectedColor: Colors.grey[400]!,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (isLoading)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.grey[600]),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Actualizando...',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          )
        else
          Text(
            _getStatusDescription(currentStatus),
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }

  String _getStatusDescription(TechnicianStatus status) {
    switch (status) {
      case TechnicianStatus.available:
        return 'Recibirás solicitudes de clientes';
      case TechnicianStatus.busy:
        return 'No recibirás nuevas solicitudes';
      case TechnicianStatus.offline:
        return 'Desconectado del sistema';
    }
  }
}

class _ToggleButton extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final Color selectedColor;
  final Color unselectedColor;

  const _ToggleButton({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.selectedColor,
    required this.unselectedColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isSelected ? selectedColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? null
              : Border.all(color: Colors.grey[300]!, width: 1),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: selectedColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              size: 20,
              color: isSelected ? Colors.white : unselectedColor,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : unselectedColor,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
