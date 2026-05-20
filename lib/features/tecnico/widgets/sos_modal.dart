import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Tipos de emergencia disponibles
enum EmergencyType {
  danger,
  conflictiveClient,
  medical,
  support,
}

/// Modal de SOS para emergencias del técnico
class SosModal extends StatefulWidget {
  final VoidCallback onCancel;
  final Function(EmergencyType type, bool shareLocation) onConfirm;

  const SosModal({
    super.key,
    required this.onCancel,
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required Function(EmergencyType type, bool shareLocation) onConfirm,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (context) => SosModal(
        onCancel: () => Navigator.of(context).pop(),
        onConfirm: (type, shareLocation) {
          Navigator.of(context).pop();
          onConfirm(type, shareLocation);
        },
      ),
    );
  }

  @override
  State<SosModal> createState() => _SosModalState();
}

class _SosModalState extends State<SosModal> with SingleTickerProviderStateMixin {
  EmergencyType? _selectedType = EmergencyType.danger;
  bool _shareLocation = true;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          color: const Color(0xFF1C2127),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF3B4754),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header con animación
            _buildHeader(),
            // Grid de opciones de emergencia
            _buildEmergencyGrid(),
            // Toggle de compartir ubicación
            _buildLocationToggle(),
            // Botones de acción
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        border: Border(
          bottom: BorderSide(
            color: Colors.red.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Icono pulsante
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.red.withValues(
                    alpha: 0.2 + (_pulseController.value * 0.1),
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emergency,
                  color: Colors.red,
                  size: 30,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          const Text(
            'Centro de Emergencia',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Selecciona el tipo de incidente',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyGrid() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.1,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _EmergencyOption(
            icon: Icons.security,
            label: 'Me siento en\npeligro',
            type: EmergencyType.danger,
            isSelected: _selectedType == EmergencyType.danger,
            color: Colors.red,
            onTap: () => setState(() => _selectedType = EmergencyType.danger),
          ),
          _EmergencyOption(
            icon: Icons.warning_amber_rounded,
            label: 'Cliente\nconflictivo',
            type: EmergencyType.conflictiveClient,
            isSelected: _selectedType == EmergencyType.conflictiveClient,
            color: Colors.orange,
            onTap: () => setState(() => _selectedType = EmergencyType.conflictiveClient),
          ),
          _EmergencyOption(
            icon: Icons.medical_services,
            label: 'Emergencia\nmédica',
            type: EmergencyType.medical,
            isSelected: _selectedType == EmergencyType.medical,
            color: Colors.blue,
            onTap: () => setState(() => _selectedType = EmergencyType.medical),
          ),
          _EmergencyOption(
            icon: Icons.support_agent,
            label: 'Contactar\nsoporte',
            type: EmergencyType.support,
            isSelected: _selectedType == EmergencyType.support,
            color: Colors.green,
            onTap: () => setState(() => _selectedType = EmergencyType.support),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationToggle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF111418),
          border: Border.all(
            color: const Color(0xFF3B4754),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.share_location,
                color: AppTheme.primaryColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Compartir ubicación',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Tiempo real',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9DABB9),
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: _shareLocation,
              onChanged: (value) => setState(() => _shareLocation = value),
              activeColor: AppTheme.primaryColor,
              activeTrackColor: AppTheme.primaryColor.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      decoration: const BoxDecoration(
        color: Color(0xFF1C2127),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _selectedType == null
                  ? null
                  : () => widget.onConfirm(_selectedType!, _shareLocation),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey[800],
                elevation: 4,
                shadowColor: Colors.red.withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_active, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'CONFIRMAR EMERGENCIA',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: widget.onCancel,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF9DABB9),
            ),
            child: const Text(
              'Cancelar',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmergencyOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final EmergencyType type;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _EmergencyOption({
    required this.icon,
    required this.label,
    required this.type,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : const Color(0xFF252A31),
          border: Border.all(
            color: isSelected ? color : const Color(0xFF3B4754),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            // Checkmark para selección
            if (isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            // Contenido
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: isSelected ? color : color.withValues(alpha: 0.7),
                    size: 24,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF9DABB9),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
