import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/onboarding_step.dart';
import '../../../data/technician_onboarding_service.dart';

/// Paso 5: Disponibilidad semanal
class AvailabilityStep extends StatefulWidget {
  final String technicianId;
  final Function(Map<String, dynamic>) onNext;
  final VoidCallback onBack;

  const AvailabilityStep({
    super.key,
    required this.technicianId,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<AvailabilityStep> createState() => _AvailabilityStepState();
}

class _AvailabilityStepState extends State<AvailabilityStep> {
  final TechnicianOnboardingService _onboardingService = TechnicianOnboardingService();
  
  final Map<String, Map<String, dynamic>> _availability = {
    'monday': {'available': true, 'start': '08:00', 'end': '18:00'},
    'tuesday': {'available': true, 'start': '08:00', 'end': '18:00'},
    'wednesday': {'available': true, 'start': '08:00', 'end': '18:00'},
    'thursday': {'available': true, 'start': '08:00', 'end': '18:00'},
    'friday': {'available': true, 'start': '08:00', 'end': '18:00'},
    'saturday': {'available': true, 'start': '09:00', 'end': '14:00'},
    'sunday': {'available': false, 'start': '09:00', 'end': '14:00'},
  };

  final Map<String, String> _dayNames = {
    'monday': 'Lunes',
    'tuesday': 'Martes',
    'wednesday': 'Miércoles',
    'thursday': 'Jueves',
    'friday': 'Viernes',
    'saturday': 'Sábado',
    'sunday': 'Domingo',
  };
  
  bool _isLoading = false;
  String? _errorMessage;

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
    // Validar que al menos un día esté disponible
    final hasAvailableDay = _availability.values.any((day) => day['available'] == true);
    
    if (!hasAvailableDay) {
      _showErrorDialog('Debes estar disponible al menos un día');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Guardar en Firestore
      await _onboardingService.saveAvailability(
        technicianId: widget.technicianId,
        schedule: _availability,
        acceptsEmergencies: true,
      );

      // Pasar al siguiente paso
      widget.onNext({
        'availability': _availability,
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

  void _toggleDay(String day) {
    setState(() {
      _availability[day]!['available'] = !_availability[day]!['available'];
    });
  }

  Future<void> _selectTime(String day, String type) async {
    final currentTime = _availability[day]![type] as String;
    final parts = currentTime.split(':');
    
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _availability[day]![type] = 
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingStep(
      title: 'Disponibilidad',
      subtitle: 'Define tu horario de atención semanal',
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

          // Lista de días (sin Expanded)
          ..._availability.keys.map((day) {
                final dayData = _availability[day]!;
                final isAvailable = dayData['available'] as bool;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isAvailable
                        ? AppTheme.surfaceColor
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isAvailable
                          ? AppTheme.primaryColor.withOpacity(0.3)
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _dayNames[day]!,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isAvailable
                                  ? AppTheme.textPrimary
                                  : AppTheme.textSecondary,
                              ),
                            ),
                          ),
                          Switch(
                            value: isAvailable,
                            activeColor: AppTheme.primaryColor,
                            onChanged: (_) => _toggleDay(day),
                          ),
                        ],
                      ),
                      
                      if (isAvailable) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _selectTime(day, 'start'),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey.shade300),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.access_time, size: 18),
                                      const SizedBox(width: 8),
                                      Text(
                                        dayData['start'] as String,
                                        style: const TextStyle(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                'a',
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () => _selectTime(day, 'end'),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey.shade300),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.access_time, size: 18),
                                      const SizedBox(width: 8),
                                      Text(
                                        dayData['end'] as String,
                                        style: const TextStyle(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),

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
                    'Podrás modificar tu horario en cualquier momento desde tu perfil.',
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

          const SizedBox(height: 16),

        ],
      ),
    );
  }
}
