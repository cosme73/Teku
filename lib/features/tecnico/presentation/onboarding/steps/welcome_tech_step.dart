import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/onboarding_step.dart';

/// Paso 0: Bienvenida al técnico
class WelcomeTechStep extends StatelessWidget {
  final VoidCallback onNext;

  const WelcomeTechStep({
    super.key,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return OnboardingStep(
      title: '¡Bienvenido a TEKU!',
      subtitle: 'Configura tu perfil profesional en 7 pasos',
      onNext: onNext,
      nextButtonText: 'Comenzar',
      content: Column(
        children: [
          const SizedBox(height: 32),
          
          // Icono principal
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.engineering,
              size: 80,
              color: AppTheme.primaryColor,
            ),
          ),

          const SizedBox(height: 32),

          // Lista de características
          _buildFeatureItem(
            icon: Icons.verified_user,
            title: 'Verificación de identidad',
            description: 'DNI y selfie para seguridad',
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            icon: Icons.work,
            title: 'Datos profesionales',
            description: 'Especialidad y experiencia',
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            icon: Icons.map,
            title: 'Área de servicio',
            description: 'Define tu radio de cobertura',
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            icon: Icons.attach_money,
            title: 'Precios y tarifas',
            description: 'Establece tus honorarios',
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            icon: Icons.calendar_today,
            title: 'Disponibilidad',
            description: 'Horarios de atención',
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            icon: Icons.payment,
            title: 'Métodos de pago',
            description: 'Yape, Plin o cuenta bancaria',
          ),

          const SizedBox(height: 32),

          // Tiempo estimado
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.amber.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time, color: Colors.amber, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tiempo estimado: 5-7 minutos',
                    style: TextStyle(
                      color: Colors.amber.shade800,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primaryColor, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 13,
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
