import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../presentation/categories_view.dart';
import '../data/specialties_by_category.dart';

/// Modelo de categoría
class ServiceCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color? color;

  const ServiceCategory({
    required this.id,
    required this.name,
    required this.icon,
    this.color,
  });
}

/// Grid de categorías reutilizable
class CategoriesGrid extends StatelessWidget {
  final List<ServiceCategory>? categories;
  final ValueChanged<ServiceCategory>? onCategoryTap;

  const CategoriesGrid({
    super.key,
    this.categories,
    this.onCategoryTap,
  });

  static List<ServiceCategory> _buildDefaultCategories() {
    final categoryInfo = {
      'electricidad': {'icon': Icons.flash_on, 'name': 'Electricidad'},
      'plomeria': {'icon': Icons.water_drop, 'name': 'Plomería'},
      'gasfiteria': {'icon': Icons.fire_extinguisher, 'name': 'Gasfitería'},
      'carpinteria': {'icon': Icons.handyman, 'name': 'Carpintería'},
      'pintura': {'icon': Icons.format_paint, 'name': 'Pintura'},
      'cerrajeria': {'icon': Icons.lock, 'name': 'Cerrajería'},
      'aire_acondicionado': {'icon': Icons.ac_unit, 'name': 'Climatización'},
      'electrodomesticos': {'icon': Icons.settings, 'name': 'Electrodomésticos'},
    };

    // Mostrar solo las primeras 6 categorías en HOME
    return specialtiesByCategory.keys.take(6).map((key) {
      final info = categoryInfo[key];
      return ServiceCategory(
        id: key,
        name: info?['name'] as String? ?? key,
        icon: info?['icon'] as IconData? ?? Icons.category,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final displayCategories = categories ?? _buildDefaultCategories();

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Categorías',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const CategoriesView(),
                      ),
                    );
                  },
                  child: const Text(
                    'Ver todas',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.0,
              ),
              itemCount: displayCategories.length,
              itemBuilder: (context, index) {
                final category = displayCategories[index];
                return _CategoryCard(
                  category: category,
                  onTap: () => onCategoryTap?.call(category),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final ServiceCategory category;
  final VoidCallback? onTap;

  const _CategoryCard({
    required this.category,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade200,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (category.color ?? AppTheme.primaryColor).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                category.icon,
                color: category.color ?? AppTheme.primaryColor,
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              category.name,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
