import 'package:flutter/material.dart';
import '../data/specialties_by_category.dart';
import '../widgets/all_categories_grid.dart';
import '../data/client_home_service.dart';
import 'client_search_view.dart';

class CategoriesView extends StatefulWidget {
  const CategoriesView({Key? key}) : super(key: key);

  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView> {
  final ClientHomeService _homeService = ClientHomeService();
  late Future<Map<String, int>> _countsFuture;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _countsFuture = _homeService.getAvailableTechniciansCountByCategory(specialtiesByCategory);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onCategoryTap(String categoryKey) {
    final firstLabel = specialtiesByCategory[categoryKey]?[0]['label'] ?? categoryKey;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClientSearchView(initialQuery: firstLabel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // AppBar personalizado con buscador
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.arrow_back, size: 24),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Todas las categorías',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111418),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Grid de categorías
            Expanded(
              child: FutureBuilder<Map<String, int>>(
                future: _countsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Center(child: Text('Error cargando categorías'));
                  }
                  final counts = snapshot.data ?? {};
                  return AllCategoriesGrid(
                    specialtiesByCategory: specialtiesByCategory,
                    techniciansCount: counts,
                    onCategoryTap: _onCategoryTap,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
