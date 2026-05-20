import 'package:flutter/material.dart';

class AllCategoriesGrid extends StatelessWidget {
  final Map<String, List<Map<String, String>>> specialtiesByCategory;
  final Map<String, int> techniciansCount;
  final void Function(String category)? onCategoryTap;

  const AllCategoriesGrid({
    Key? key,
    required this.specialtiesByCategory,
    required this.techniciansCount,
    this.onCategoryTap,
  }) : super(key: key);

  /// Retorna datos completos de la categoría (icono, color, nombre display)
  Map<String, dynamic> _getCategoryInfo(String categoryKey) {
    final categoryData = {
      'electricidad': {
        'icon': Icons.flash_on,
        'color': Colors.blue,
        'backgroundColor': const Color(0xFFE3F2FD),
      },
      'plomeria': {
        'icon': Icons.water_drop,
        'color': Colors.cyan,
        'backgroundColor': const Color(0xFFE0F2F1),
      },
      'gasfiteria': {
        'icon': Icons.fire_extinguisher,
        'color': Colors.deepOrange,
        'backgroundColor': const Color(0xFFFFE0B2),
      },
      'carpinteria': {
        'icon': Icons.handyman,
        'color': Colors.orange,
        'backgroundColor': const Color(0xFFFFE0B2),
      },
      'pintura': {
        'icon': Icons.format_paint,
        'color': Colors.indigo,
        'backgroundColor': const Color(0xFFE8EAF6),
      },
      'cerrajeria': {
        'icon': Icons.lock,
        'color': Colors.purple,
        'backgroundColor': const Color(0xFFF3E5F5),
      },
      'aire_acondicionado': {
        'icon': Icons.ac_unit,
        'color': Colors.red,
        'backgroundColor': const Color(0xFFFFEBEE),
      },
      'electrodomesticos': {
        'icon': Icons.settings,
        'color': Colors.teal,
        'backgroundColor': const Color(0xFFE0F2F1),
      },
    };

    return categoryData[categoryKey] ??
        {
          'icon': Icons.category,
          'color': Colors.grey,
          'backgroundColor': Colors.grey.shade200,
        };
  }

  /// Obtiene el nombre display correcto de la categoría
  String _getCategoryDisplayName(String categoryKey) {
    final categoryNames = {
      'electricidad': 'Electricidad',
      'plomeria': 'Plomería',
      'gasfiteria': 'Gasfitería',
      'carpinteria': 'Carpintería',
      'pintura': 'Pintura',
      'cerrajeria': 'Cerrajería',
      'aire_acondicionado': 'Aire Acondicionado',
      'electrodomesticos': 'Electrodomésticos',
    };
    return categoryNames[categoryKey] ?? categoryKey;
  }

  /// Determina si mostrar indicador verde (disponible) o gris (no disponible)
  bool _isAvailable(int count) => count > 0;

  @override
  Widget build(BuildContext context) {
    final keys = specialtiesByCategory.keys.toList();

    return SingleChildScrollView(
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.95,
            ),
            itemCount: keys.length,
            itemBuilder: (context, index) {
              final key = keys[index];
              final count = techniciansCount[key] ?? 0;
              final info = _getCategoryInfo(key);
              final isAvailable = _isAvailable(count);

              return GestureDetector(
                onTap: () => onCategoryTap?.call(key),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Icono con fondo coloreado
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: (info['backgroundColor'] as Color?)?.withOpacity(0.6) ??
                              Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          info['icon'] as IconData? ?? Icons.category,
                          color: info['color'] as Color? ?? Colors.grey,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Nombre de la categoría
                      Text(
                        _getCategoryDisplayName(key),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: Color(0xFF111418),
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Indicador de disponibilidad
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isAvailable
                                  ? Colors.green
                                  : Colors.grey.shade400,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '$count Pro disponibles',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isAvailable
                                    ? Colors.green.shade700
                                    : Colors.grey.shade600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          // Sección de confianza al final
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
            child: Column(
              children: [
                // Badge de verificación
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.verified, color: Colors.green.shade700, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Respaldo Total TEKU',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Todos nuestros técnicos cuentan con antecedentes '
                  'verificados y garantía de satisfacción de 30 días.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
