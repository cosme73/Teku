import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/onboarding_progress.dart';
import '../../../../core/router/app_router.dart';
import 'steps/welcome_tech_step.dart';
import 'steps/dni_verification_step.dart';
import 'steps/professional_data_step.dart';
import 'steps/service_area_step.dart';
import 'steps/pricing_step.dart';
import 'steps/availability_step.dart';
import 'steps/payment_tech_step.dart';

/// Vista de onboarding para técnicos (7 pasos)
class TechnicianOnboardingView extends StatefulWidget {
  final String technicianId;

  const TechnicianOnboardingView({
    super.key,
    required this.technicianId,
  });

  @override
  State<TechnicianOnboardingView> createState() => _TechnicianOnboardingViewState();
}

class _TechnicianOnboardingViewState extends State<TechnicianOnboardingView> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 7;

  // Datos recolectados durante el onboarding
  final Map<String, dynamic> _onboardingData = {};

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _saveData(String key, dynamic value) {
    setState(() {
      _onboardingData[key] = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header con progreso
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (_currentStep > 0)
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: _previousStep,
                        )
                      else
                        const SizedBox(width: 48),
                      Text(
                        'Paso $_currentStep de $_totalSteps',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 16),
                  OnboardingProgress(
                    currentStep: _currentStep,
                    totalSteps: _totalSteps,
                  ),
                ],
              ),
            ),

            // Contenido de los pasos
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  // Paso 0: Bienvenida
                  WelcomeTechStep(
                    onNext: _nextStep,
                  ),

                  // Paso 1: Verificación DNI (3 fotos)
                  DniVerificationStep(
                    technicianId: widget.technicianId,
                    onNext: (data) {
                      _saveData('verification', data);
                      _nextStep();
                    },
                    onBack: _previousStep,
                  ),

                  // Paso 2: Datos profesionales
                  ProfessionalDataStep(
                    technicianId: widget.technicianId,
                    onNext: (data) {
                      _saveData('professional', data);
                      _nextStep();
                    },
                    onBack: _previousStep,
                  ),

                  // Paso 3: Área de servicio (mapa)
                  ServiceAreaStep(
                    technicianId: widget.technicianId,
                    onNext: (data) {
                      _saveData('serviceArea', data);
                      _nextStep();
                    },
                    onBack: _previousStep,
                  ),

                  // Paso 4: Precios
                  PricingStep(
                    technicianId: widget.technicianId,
                    onNext: (data) {
                      _saveData('pricing', data);
                      _nextStep();
                    },
                    onBack: _previousStep,
                  ),

                  // Paso 5: Disponibilidad
                  AvailabilityStep(
                    technicianId: widget.technicianId,
                    onNext: (data) {
                      _saveData('availability', data);
                      _nextStep();
                    },
                    onBack: _previousStep,
                  ),

                  // Paso 6: Métodos de pago
                  PaymentTechStep(
                    technicianId: widget.technicianId,
                    onComplete: (data) {
                      _saveData('payment', data);
                      // Onboarding completo - redirigir al home del técnico
                      if (mounted) {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          AppRouter.tecnicoHome,
                          (route) => false,
                        );
                      }
                    },
                    onBack: _previousStep,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
