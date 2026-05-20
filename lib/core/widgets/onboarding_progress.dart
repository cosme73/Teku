import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Indicador de progreso del onboarding
/// Muestra puntos o números indicando el paso actual
class OnboardingProgress extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final bool showNumbers; // Si es true, muestra "2/5", si es false muestra puntos

  const OnboardingProgress({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    this.showNumbers = false,
  });

  @override
  Widget build(BuildContext context) {
    if (showNumbers) {
      return _buildNumberProgress();
    } else {
      return _buildDotProgress();
    }
  }

  Widget _buildNumberProgress() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$currentStep / $totalSteps',
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppTheme.primaryColor,
        ),
      ),
    );
  }

  Widget _buildDotProgress() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        totalSteps,
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: index == currentStep - 1 ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: index == currentStep - 1
                ? AppTheme.primaryColor
                : AppTheme.primaryColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}
