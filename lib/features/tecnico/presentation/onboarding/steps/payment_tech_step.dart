import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/onboarding_step.dart';
import '../../../data/technician_onboarding_service.dart';

/// Paso 6: Métodos de pago del técnico
class PaymentTechStep extends StatefulWidget {
  final String technicianId;
  final Function(Map<String, dynamic>) onComplete;
  final VoidCallback onBack;

  const PaymentTechStep({
    super.key,
    required this.technicianId,
    required this.onComplete,
    required this.onBack,
  });

  @override
  State<PaymentTechStep> createState() => _PaymentTechStepState();
}

class _PaymentTechStepState extends State<PaymentTechStep> {
  final TechnicianOnboardingService _onboardingService = TechnicianOnboardingService();
  final TextEditingController _phoneController = TextEditingController(); // Número para Yape/Plin
  final TextEditingController _bankAccountController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  
  bool _hasDigitalPayment = false; // Yape/Plin juntos
  bool _hasCash = false; // Efectivo
  bool _hasBank = false; // Transferencia bancaria
  
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _phoneController.dispose();
    _bankAccountController.dispose();
    _bankNameController.dispose();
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

  Future<void> _handleComplete() async {
    // Validar que al menos un método esté configurado
    if (!_hasDigitalPayment && !_hasCash && !_hasBank) {
      _showErrorDialog('Configura al menos un método de pago');
      return;
    }

    // Validar número si tiene pago digital (9 dígitos peruanos)
    if (_hasDigitalPayment) {
      final phone = _phoneController.text.trim();
      final digitsOnly = phone.replaceAll(RegExp(r'[^0-9]'), '');
      
      if (digitsOnly.length != 9 || !digitsOnly.startsWith('9')) {
        _showErrorDialog('Ingresa un número válido de Perú.\nDebe tener 9 dígitos y comenzar con 9.\nEjemplo: 987654321');
        return;
      }
    }

    if (_hasBank && (_bankAccountController.text.trim().isEmpty || _bankNameController.text.trim().isEmpty)) {
      _showErrorDialog('Completa los datos bancarios');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Crear lista de métodos aceptados
      final List<String> acceptedMethods = [];
      String? phoneNumber;
      
      if (_hasDigitalPayment) {
        acceptedMethods.add('yape');
        acceptedMethods.add('plin');
        // Formatear número con prefijo +51
        final digitsOnly = _phoneController.text.trim().replaceAll(RegExp(r'[^0-9]'), '');
        phoneNumber = '+51$digitsOnly';
      }
      if (_hasCash) acceptedMethods.add('efectivo');
      if (_hasBank) acceptedMethods.add('transferencia');

      // Guardar métodos de pago con número de teléfono
      await _onboardingService.savePaymentMethods(
        technicianId: widget.technicianId,
        acceptedMethods: acceptedMethods,
        phoneNumber: phoneNumber,
        bankAccount: _hasBank ? _bankAccountController.text.trim() : null,
        bankName: _hasBank ? _bankNameController.text.trim() : null,
      );

      // Marcar onboarding como completado
      await _onboardingService.completeOnboarding(widget.technicianId);

      // Completar onboarding
      widget.onComplete({
        'acceptedMethods': acceptedMethods,
        'completed': true,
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
      title: 'Métodos de pago',
      subtitle: 'Configura cómo recibirás tus pagos',
      isLoading: _isLoading,
      onNext: _handleComplete,
      onBack: widget.onBack,
      showBack: true,
      nextButtonText: 'Finalizar',
      backButtonText: 'Atrás',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),

          // Pago digital (Yape/Plin)
          CheckboxListTile(
            value: _hasDigitalPayment,
            onChanged: (value) {
              setState(() => _hasDigitalPayment = value ?? false);
            },
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B1E78).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.phone_android, color: Color(0xFF6B1E78)),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Yape / Plin', style: TextStyle(fontWeight: FontWeight.w600)),
                    Text('Pagos digitales', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
            activeColor: AppTheme.primaryColor,
            contentPadding: EdgeInsets.zero,
          ),
          
          if (_hasDigitalPayment) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(9),
              ],
              decoration: InputDecoration(
                labelText: 'Número de celular',
                hintText: '987654321',
                prefixText: '+51 ',
                helperText: 'El mismo número sirve para Yape y Plin (9 dígitos)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                counterText: '',
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Efectivo
          CheckboxListTile(
            value: _hasCash,
            onChanged: (value) {
              setState(() => _hasCash = value ?? false);
            },
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.attach_money, color: Colors.green),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Efectivo', style: TextStyle(fontWeight: FontWeight.w600)),
                    Text('Pago en el momento', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
            activeColor: AppTheme.primaryColor,
            contentPadding: EdgeInsets.zero,
          ),

          const SizedBox(height: 16),

          // Cuenta bancaria (opcional)
          CheckboxListTile(
            value: _hasBank,
            onChanged: (value) {
              setState(() => _hasBank = value ?? false);
            },
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.account_balance, color: Colors.blue),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Transferencia bancaria', style: TextStyle(fontWeight: FontWeight.w600)),
                    Text('Opcional', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
            activeColor: AppTheme.primaryColor,
            contentPadding: EdgeInsets.zero,
          ),
          
          if (_hasBank) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _bankNameController,
              decoration: InputDecoration(
                labelText: 'Nombre del banco',
                hintText: 'BCP, Interbank, Scotiabank, etc.',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bankAccountController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                labelText: 'Número de cuenta',
                hintText: '123456789012345',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.blue.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Los pagos se coordinan directamente con el cliente. TEKU no procesa pagos.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ),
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
        ],
      ),
    );
  }

}
