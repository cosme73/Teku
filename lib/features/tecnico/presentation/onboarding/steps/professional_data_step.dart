import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/onboarding_step.dart';
import '../../../data/technician_onboarding_service.dart';

/// Paso 2: Datos profesionales
class ProfessionalDataStep extends StatefulWidget {
  final String technicianId;
  final Function(Map<String, dynamic>) onNext;
  final VoidCallback onBack;

  const ProfessionalDataStep({
    super.key,
    required this.technicianId,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<ProfessionalDataStep> createState() => _ProfessionalDataStepState();
}

class _ProfessionalDataStepState extends State<ProfessionalDataStep> {
  final TechnicianOnboardingService _onboardingService = TechnicianOnboardingService();
  final TextEditingController _descriptionController = TextEditingController();
  
  final List<String> _selectedSpecialties = [];
  int _yearsExperience = 0;
  
  bool _isLoading = false;
  String? _errorMessage;

  final List<Map<String, dynamic>> _specialties = [
    {'value': 'electricidad', 'label': 'Electricidad', 'icon': Icons.flash_on},
    {'value': 'plomeria', 'label': 'Plomería', 'icon': Icons.water_drop},
    {'value': 'gasfiteria', 'label': 'Gasfitería', 'icon': Icons.fire_extinguisher},
    {'value': 'carpinteria', 'label': 'Carpintería', 'icon': Icons.handyman},
    {'value': 'pintura', 'label': 'Pintura', 'icon': Icons.format_paint},
    {'value': 'cerrajeria', 'label': 'Cerrajería', 'icon': Icons.lock},
    {'value': 'aire_acondicionado', 'label': 'Aire Acondicionado', 'icon': Icons.ac_unit},
    {'value': 'electrodomesticos', 'label': 'Electrodomésticos', 'icon': Icons.settings},
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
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
    if (_selectedSpecialties.isEmpty) {
      _showErrorDialog('Selecciona al menos una especialidad');
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      _showErrorDialog('Describe brevemente tu experiencia');
      return;
    }

    if (_descriptionController.text.trim().length < 20) {
      _showErrorDialog('La descripción debe tener al menos 20 caracteres');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Guardar en Firestore
      await _onboardingService.saveProfessionalData(
        technicianId: widget.technicianId,
        specialty: _selectedSpecialties,
        yearsExperience: _yearsExperience,
        description: _descriptionController.text.trim(),
      );

      // Pasar al siguiente paso
      widget.onNext({
        'specialty': _selectedSpecialties,
        'yearsExperience': _yearsExperience,
        'description': _descriptionController.text.trim(),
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
      title: 'Datos profesionales',
      subtitle: 'Cuéntanos sobre tu experiencia y especialidad',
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

          // Especialidad
          Text(
            'Especialidades (máximo 3)',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (_selectedSpecialties.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${_selectedSpecialties.length}/3 seleccionadas',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          const SizedBox(height: 12),
          
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _specialties.map((specialty) {
              final isSelected = _selectedSpecialties.contains(specialty['value']);
              final canSelect = _selectedSpecialties.length < 3 || isSelected;
              return InkWell(
                onTap: canSelect ? () {
                  setState(() {
                    if (isSelected) {
                      _selectedSpecialties.remove(specialty['value']);
                    } else {
                      _selectedSpecialties.add(specialty['value']);
                    }
                  });
                } : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : canSelect ? AppTheme.surfaceColor : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryColor
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        specialty['icon'],
                        size: 20,
                        color: isSelected ? Colors.white : canSelect ? AppTheme.textPrimary : Colors.grey.shade400,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        specialty['label'],
                        style: TextStyle(
                          color: isSelected ? Colors.white : canSelect ? AppTheme.textPrimary : Colors.grey.shade400,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Años de experiencia
          Text(
            'Años de experiencia',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          Row(
            children: [
              IconButton(
                onPressed: _yearsExperience > 0
                    ? () => setState(() => _yearsExperience--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
                color: AppTheme.primaryColor,
              ),
              
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    '$_yearsExperience ${_yearsExperience == 1 ? "año" : "años"}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              
              IconButton(
                onPressed: _yearsExperience < 50
                    ? () => setState(() => _yearsExperience++)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
                color: AppTheme.primaryColor,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Descripción
          Text(
            'Descripción de tu servicio',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          TextField(
            controller: _descriptionController,
            maxLines: 4,
            maxLength: 200,
            decoration: InputDecoration(
              hintText: 'Ejemplo: "Electricista certificado con 5 años de experiencia en instalaciones residenciales y comerciales. Especializado en reparaciones de emergencia y mantenimiento preventivo."',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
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
