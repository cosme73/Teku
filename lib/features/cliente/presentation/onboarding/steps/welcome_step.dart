import 'package:flutter/material.dart';
import '../../../../../core/widgets/onboarding_step.dart';
import '../../../../../core/theme/app_theme.dart';

/// Paso 1: Bienvenida al onboarding del cliente
class ClientWelcomeStep extends StatelessWidget {
  final VoidCallback onNext;

  const ClientWelcomeStep({
    super.key,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return OnboardingStep(
      title: '¡Bienvenido a TEKU!',
      subtitle: 'Encuentra técnicos confiables cerca de ti en minutos',
      canContinue: true,
      nextButtonText: 'Empezar',
      content: Column(
        children: [
          // Ilustración
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.home_repair_service,
              size: 100,
              color: AppTheme.primaryColor,
            ),
          ),

          const SizedBox(height: 40),

          // Características
          _FeatureItem(
            icon: Icons.verified_user,
            title: 'Técnicos verificados',
            description: 'Todos con DNI validado y antecedentes limpios',
          ),

          const SizedBox(height: 24),

          _FeatureItem(
            icon: Icons.shield,
            title: 'Pago seguro',
            description: 'Sistema de custodia - paga solo cuando estés satisfecho',
          ),

          const SizedBox(height: 24),

          _FeatureItem(
            icon: Icons.location_on,
            title: 'Cerca de ti',
            description: 'Encuentra técnicos en tu zona rápidamente',
          ),

          const SizedBox(height: 40),

          // Info adicional
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.successColor.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.timer,
                  color: AppTheme.successColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Solo te tomará 2 minutos completar tu perfil',
                    style: TextStyle(
                      color: AppTheme.successColor.withValues(alpha: 0.8),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      onNext: onNext,
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: AppTheme.primaryColor,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
