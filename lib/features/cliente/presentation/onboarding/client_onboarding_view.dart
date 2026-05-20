import 'package:flutter/material.dart';
import '../../../../core/widgets/onboarding_progress.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/client_repository.dart';
import 'steps/welcome_step.dart';
import 'steps/location_step.dart';
import 'steps/payment_step.dart';
import 'steps/photo_step.dart';

/// Vista de onboarding para clientes
/// Guía al usuario a completar su perfil en 4 pasos
class ClientOnboardingView extends StatefulWidget {
  final String clientId;

  const ClientOnboardingView({
    super.key,
    required this.clientId,
  });

  @override
  State<ClientOnboardingView> createState() => _ClientOnboardingViewState();
}

class _ClientOnboardingViewState extends State<ClientOnboardingView> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 4;

  // Datos del onboarding
  Map<String, dynamic> _onboardingData = {};

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _currentStep++;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _saveStepData(String key, dynamic value) {
    setState(() {
      _onboardingData[key] = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _currentStep > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
                onPressed: _previousStep,
              )
            : null,
        title: OnboardingProgress(
          currentStep: _currentStep + 1,
          totalSteps: _totalSteps,
        ),
        centerTitle: true,
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          setState(() {
            _currentStep = index;
          });
        },
        children: [
          // Paso 1: Bienvenida
          ClientWelcomeStep(
            onNext: _nextStep,
          ),

          // Paso 2: Ubicación (con mapa)
          ClientLocationStep(
            clientId: widget.clientId,
            onNext: _nextStep,
            onDataSaved: (data) => _saveStepData('location', data),
          ),

          // Paso 3: Método de pago
          ClientPaymentStep(
            clientId: widget.clientId,
            onNext: _nextStep,
            onDataSaved: (data) => _saveStepData('payment', data),
          ),

          // Paso 4: Foto (opcional)
          ClientPhotoStep(
            clientId: widget.clientId,
            onComplete: (data) async {
              _saveStepData('photo', data);
              
              // Marcar perfil como completado
              try {
                final repo = ClientRepository();
                await repo.markProfileAsCompleted(widget.clientId);
              } catch (e) {
                print('Error al marcar perfil completado: $e');
              }
              
              // Navegar al home del cliente
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/cliente/home');
              }
            },
          ),
        ],
      ),
    );
  }
}
