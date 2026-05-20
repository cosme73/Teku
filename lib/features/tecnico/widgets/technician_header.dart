import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/sos_modal.dart';

/// Header reutilizable para pantallas del técnico
class TechnicianHeader extends StatelessWidget {
  final String firstName;
  final String? photoUrl;
  final bool showOnlineStatus;
  final VoidCallback? onSOSPressed;
  final VoidCallback? onSettingsPressed;
  final String? title;
  final Color? backgroundColor;

  const TechnicianHeader({
    super.key,
    required this.firstName,
    this.photoUrl,
    this.showOnlineStatus = true,
    this.onSOSPressed,
    this.onSettingsPressed,
    this.title,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor ?? const Color(0xFFE8F4FF),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          // Avatar con estado online
          Stack(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  color: Colors.grey[300],
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: photoUrl != null
                      ? Image.network(
                          photoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.person, size: 24),
                        )
                      : const Icon(Icons.person, size: 24),
                ),
              ),
              if (showOnlineStatus)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          // Título con nombre del técnico
          Expanded(
            child: Text(
              title ?? '$firstName — Mi panel',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Botón SOS
          if (onSOSPressed != null) ...[
            _buildSOSButton(context),
            const SizedBox(width: 8),
          ],
          // Botón settings
          if (onSettingsPressed != null)
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.settings, size: 20),
                color: AppTheme.primaryColor,
                onPressed: onSettingsPressed,
                padding: EdgeInsets.zero,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSOSButton(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.red[50],
            shape: BoxShape.circle,
            border: Border.all(color: Colors.red[100]!),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.sos, size: 20),
            color: const Color(0xFFD32F2F),
            padding: EdgeInsets.zero,
            onPressed: onSOSPressed,
          ),
        ),
        // Indicador pulsante
        Positioned(
          top: -1,
          right: -1,
          child: _PulsingIndicator(),
        ),
      ],
    );
  }
}

/// Indicador pulsante animado para el botón SOS
class _PulsingIndicator extends StatefulWidget {
  @override
  State<_PulsingIndicator> createState() => _PulsingIndicatorState();
}

class _PulsingIndicatorState extends State<_PulsingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 12,
      height: 12,
      child: Stack(
        children: [
          // Ping animado
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: 1 + _controller.value,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.red.withValues(
                      alpha: 0.75 * (1 - _controller.value),
                    ),
                  ),
                ),
              );
            },
          ),
          // Punto fijo
          Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: Color(0xFFEF4444),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
