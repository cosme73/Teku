import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Widget genérico para cada paso del onboarding
/// Proporciona estructura consistente con título, contenido y botones
class OnboardingStep extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget content;
  final VoidCallback? onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final String nextButtonText;
  final String? backButtonText;
  final String? skipButtonText;
  final bool showSkip;
  final bool showBack;
  final bool isLoading;
  final bool canContinue; // Habilita/deshabilita botón siguiente

  const OnboardingStep({
    super.key,
    required this.title,
    this.subtitle,
    required this.content,
    this.onNext,
    this.onBack,
    this.onSkip,
    this.nextButtonText = 'Siguiente',
    this.backButtonText = 'Atrás',
    this.skipButtonText = 'Omitir',
    this.showSkip = false,
    this.showBack = false,
    this.isLoading = false,
    this.canContinue = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),

          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 16,
                color: AppTheme.textSecondary,
              ),
            ),
          ],

          const SizedBox(height: 32),

          // Contenido
          Expanded(
            child: SingleChildScrollView(
              child: content,
            ),
          ),

          const SizedBox(height: 24),

          // Botones
          Row(
            children: [
              // Botón de omitir (si aplica)
              if (showSkip)
                TextButton(
                  onPressed: isLoading ? null : onSkip,
                  child: Text(
                    skipButtonText!,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ),

              // Botón de atrás (si aplica)
              if (showBack && onBack != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: isLoading ? null : onBack,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: const BorderSide(color: AppTheme.primaryColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Text(
                        backButtonText!,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),

              if (showBack && onBack != null) const SizedBox(width: 16),

              if (!showBack || onBack == null) const Spacer(),

              // Botón siguiente
              if (showBack && onBack != null)
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: (canContinue && !isLoading) ? onNext : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              nextButtonText,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                )
              else
                SizedBox(
                  width: 160,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: (canContinue && !isLoading) ? onNext : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            nextButtonText,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
