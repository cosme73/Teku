import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/onboarding_step.dart';
import '../../../data/technician_onboarding_service.dart';

/// Paso 4: Precios y tarifas
class PricingStep extends StatefulWidget {
  final String technicianId;
  final Function(Map<String, dynamic>) onNext;
  final VoidCallback onBack;

  const PricingStep({
    super.key,
    required this.technicianId,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<PricingStep> createState() => _PricingStepState();
}

class _PricingStepState extends State<PricingStep> {
  final TechnicianOnboardingService _onboardingService = TechnicianOnboardingService();
  final TextEditingController _hourlyRateController = TextEditingController(text: '50');
  final TextEditingController _minimumChargeController = TextEditingController(text: '30');
  final TextEditingController _visitFeeController = TextEditingController(text: '20');
  
  double _emergencyMultiplier = 1.5;
  
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _hourlyRateController.dispose();
    _minimumChargeController.dispose();
    _visitFeeController.dispose();
    super.dispose();
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 28),
            SizedBox(width: 12),
            Text('Error de validación'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Entendido'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleNext() async {
    // Validar
    if (_hourlyRateController.text.isEmpty || 
        _minimumChargeController.text.isEmpty || 
        _visitFeeController.text.isEmpty) {
      _showErrorDialog('Completa todos los campos de precios');
      return;
    }

    final hourlyRate = double.tryParse(_hourlyRateController.text);
    final minimumCharge = double.tryParse(_minimumChargeController.text);
    final visitFee = double.tryParse(_visitFeeController.text);

    if (hourlyRate == null || hourlyRate <= 0) {
      _showErrorDialog('Tarifa por hora inválida');
      return;
    }

    if (minimumCharge == null || minimumCharge <= 0) {
      _showErrorDialog('Cobro mínimo inválido');
      return;
    }

    if (visitFee == null || visitFee < 0) {
      _showErrorDialog('Costo de visita inválido');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Guardar en Firestore
      await _onboardingService.savePricing(
        technicianId: widget.technicianId,
        baseRate: hourlyRate,
        emergencyRate: hourlyRate * _emergencyMultiplier,
      );

      // Pasar al siguiente paso
      widget.onNext({
        'baseRate': hourlyRate,
        'emergencyRate': hourlyRate * _emergencyMultiplier,
      });
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error al guardar: ${e.toString()}');
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingStep(
      title: 'Precios y tarifas',
      subtitle: 'Define cuánto cobrarás por tus servicios',
      isLoading: _isLoading,
      onNext: _handleNext,
      onBack: widget.onBack,
      showBack: true,
      nextButtonText: 'Continuar',
      backButtonText: 'Atrás',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),

          // Tarifa por hora
          Text(
            'Tarifa por hora (S/.)',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          TextField(
            controller: _hourlyRateController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              prefixText: 'S/. ',
              hintText: '50.00',
              suffixText: '/hora',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Cobro mínimo
          Text(
            'Cobro mínimo por servicio (S/.)',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          TextField(
            controller: _minimumChargeController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              prefixText: 'S/. ',
              hintText: '30.00',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Costo de visita
          Text(
            'Costo de visita/diagnóstico (S/.)',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          TextField(
            controller: _visitFeeController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              prefixText: 'S/. ',
              hintText: '20.00',
              helperText: 'Se descuenta si el cliente acepta el trabajo',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Multiplicador de emergencia
          Text(
            'Multiplicador de emergencia: ${_emergencyMultiplier.toStringAsFixed(1)}x',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: _emergencyMultiplier,
                  min: 1.0,
                  max: 3.0,
                  divisions: 20,
                  activeColor: AppTheme.primaryColor,
                  label: '${_emergencyMultiplier.toStringAsFixed(1)}x',
                  onChanged: (value) {
                    setState(() => _emergencyMultiplier = value);
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${_emergencyMultiplier.toStringAsFixed(1)}x',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '1.0x (normal)',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '3.0x (triple)',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Vista previa de cálculo
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.green.withOpacity(0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calculate, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Ejemplo de cobro (2 horas de trabajo)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.green.shade800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildPriceExample('Normal', false),
                const SizedBox(height: 8),
                _buildPriceExample('Emergencia', true),
              ],
            ),
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade300),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: Colors.red.shade700, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPriceExample(String label, bool isEmergency) {
    final hourlyRate = double.tryParse(_hourlyRateController.text) ?? 50.0;
    final visitFee = double.tryParse(_visitFeeController.text) ?? 20.0;
    
    final multiplier = isEmergency ? _emergencyMultiplier : 1.0;
    final total = (hourlyRate * 2 * multiplier) + visitFee;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$label:',
          style: TextStyle(
            fontSize: 13,
            color: Colors.green.shade800,
          ),
        ),
        Text(
          'S/. ${total.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.green.shade800,
          ),
        ),
      ],
    );
  }
}
