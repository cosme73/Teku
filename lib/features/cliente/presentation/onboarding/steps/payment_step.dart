import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/widgets/onboarding_step.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../data/client_repository.dart';
import '../../../../auth/data/client_model.dart';

/// Paso 3: Configurar método de pago
class ClientPaymentStep extends StatefulWidget {
  final String clientId;
  final VoidCallback onNext;
  final Function(Map<String, dynamic>) onDataSaved;

  const ClientPaymentStep({
    super.key,
    required this.clientId,
    required this.onNext,
    required this.onDataSaved,
  });

  @override
  State<ClientPaymentStep> createState() => _ClientPaymentStepState();
}

class _ClientPaymentStepState extends State<ClientPaymentStep> {
  final ClientRepository _clientRepo = ClientRepository();
  final TextEditingController _numberController = TextEditingController();
  
  String _selectedType = 'yape'; // yape, plin
  bool _isLoading = false;

  @override
  void dispose() {
    _numberController.dispose();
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

  Future<void> _saveAndContinue() async {
    final number = _numberController.text.trim();

    // Validar que ingresó número
    if (number.isEmpty) {
      _showErrorDialog('Por favor ingresa tu número de teléfono');
      return;
    }

    // Validar formato de número peruano (9 dígitos)
    final digitsOnly = number.replaceAll(RegExp(r'[^0-9]'), '');
    
    if (digitsOnly.length != 9 || !digitsOnly.startsWith('9')) {
      _showErrorDialog('Ingresa un número válido de Perú.\nDebe tener 9 dígitos y comenzar con 9.\nEjemplo: 987654321');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Formatear número con prefijo +51
      String formattedNumber = '+51$digitsOnly';

      // Crear método de pago con validación
      final paymentMethod = PaymentMethodData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: _selectedType.isNotEmpty ? _selectedType : 'yape',
        number: formattedNumber.isNotEmpty ? formattedNumber : null,
        cardToken: null,
        isDefault: true,
      );

      // Guardar en Firestore
      await _clientRepo.addPaymentMethod(widget.clientId, paymentMethod);

      // Guardar datos localmente
      widget.onDataSaved({
        'paymentMethod': paymentMethod.toMap(),
      });

      if (mounted) {
        widget.onNext();
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error al guardar método de pago: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingStep(
      title: '¿Cómo prefieres pagar?',
      subtitle: 'Configura tu método de pago seguro',
      canContinue: _numberController.text.isNotEmpty,
      isLoading: _isLoading,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info de seguridad
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.primaryColor.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lock,
                  color: AppTheme.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pago 100% seguro',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tu dinero se retiene hasta que apruebes el trabajo',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.primaryColor.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Selector de tipo de pago
          const Text(
            'Selecciona tu método de pago',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _PaymentTypeCard(
                  type: 'yape',
                  label: 'Yape',
                  icon: Icons.phone_android,
                  color: const Color(0xFF742384),
                  isSelected: _selectedType == 'yape',
                  onTap: () {
                    setState(() {
                      _selectedType = 'yape';
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _PaymentTypeCard(
                  type: 'plin',
                  label: 'Plin',
                  icon: Icons.phone_android,
                  color: const Color(0xFF00A19C),
                  isSelected: _selectedType == 'plin',
                  onTap: () {
                    setState(() {
                      _selectedType = 'plin';
                    });
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Campo de número
          TextField(
            controller: _numberController,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(9),
            ],
            decoration: InputDecoration(
              labelText: 'Número de teléfono',
              hintText: '987654321',
              prefixText: '+51 ',
              prefixIcon: const Icon(Icons.phone),
              helperText: 'Ingresa 9 dígitos (ejemplo: 987654321)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            onChanged: (value) {
              setState(() {}); // Para actualizar canContinue
            },
          ),

          const SizedBox(height: 12),

          Text(
            'Este número debe coincidir con tu cuenta de ${_selectedType == 'yape' ? 'Yape' : 'Plin'}',
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
      onNext: _saveAndContinue,
    );
  }
}

class _PaymentTypeCard extends StatelessWidget {
  final String type;
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentTypeCard({
    required this.type,
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withValues(alpha: isSelected ? 0.2 : 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 32,
                color: color,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isSelected ? color : AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
