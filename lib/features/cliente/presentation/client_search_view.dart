import 'package:flutter/material.dart';
import 'dart:async';
import '../../../core/theme/app_theme.dart';
import '../data/client_search_service.dart';
import '../widgets/technician_card.dart';
import 'client_nearby_map_view.dart';
import 'technician_detail_view.dart';

/// Pantalla de búsqueda de técnicos con resultados dinámicos
class ClientSearchView extends StatefulWidget {
  final String? initialQuery;

  const ClientSearchView({
    super.key,
    this.initialQuery,
  });

  @override
  State<ClientSearchView> createState() => _ClientSearchViewState();
}

class _ClientSearchViewState extends State<ClientSearchView> {
  final TextEditingController _searchController = TextEditingController();
  final ClientSearchService _searchService = ClientSearchService();
  
  Timer? _debounce;
  List<Map<String, dynamic>> _results = [];
  List<String> _suggestions = [];
  bool _isLoading = false;
  String _selectedFilter = 'rating'; // 'distance', 'rating', 'price', 'available'

  @override
  void initState() {
    super.initState();
    
    // Cargar sugerencias iniciales
    _getSuggestions('');
    
    if (widget.initialQuery != null) {
      _searchController.text = widget.initialQuery!;
      _performSearch(widget.initialQuery!);
    }
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  /// Escuchar cambios en el campo de búsqueda
  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _performSearch(_searchController.text);
    });

    // Obtener sugerencias inmediatamente
    _getSuggestions(_searchController.text);
  }

  /// Realizar búsqueda
  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    final results = await _searchService.searchTechnicians(
      query: query,
      sortBy: _selectedFilter,
      availableOnly: _selectedFilter == 'available',
    );

    setState(() {
      _results = results;
      _isLoading = false;
    });
  }

  /// Obtener sugerencias
  Future<void> _getSuggestions(String query) async {
    final suggestions = await _searchService.getSuggestions(query);
    setState(() => _suggestions = suggestions);
  }

  /// Cambiar filtro y re-buscar
  void _changeFilter(String filter) {
    setState(() => _selectedFilter = filter);
    _performSearch(_searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFe7f2fd),
      body: SafeArea(
        child: Column(
          children: [
            // Header con búsqueda
            _buildHeader(),

            // Sugerencias (pills)
            if (_suggestions.isNotEmpty) _buildSuggestionsPills(),

            // Filtros
            _buildFilters(),

            // Resultados
            Expanded(
              child: _buildResults(),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildMapButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  /// Header con búsqueda
  Widget _buildHeader() {
    return Container(
      color: const Color(0xFFe7f2fd),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          // Botón volver
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppTheme.primaryColor),
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
            ),
          ),

          const SizedBox(width: 12),

          // Campo de búsqueda
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: '¿Qué problema necesitas resolver?',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 15,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.grey.shade600,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: Colors.grey.shade600),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _results = [];
                              _suggestions = [];
                            });
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Pills de sugerencias (siempre visibles)
  Widget _buildSuggestionsPills() {
    return Container(
      color: const Color(0xFFe7f2fd),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _suggestions.map((suggestion) {
            final isActive = _searchController.text.toLowerCase().trim() == 
                           suggestion.toLowerCase().trim();
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Opacity(
                opacity: isActive ? 1.0 : 0.7,
                child: InkWell(
                  onTap: () {
                    _searchController.text = suggestion;
                    _performSearch(suggestion);
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.grey.shade300,
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        suggestion,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  /// Filtros
  Widget _buildFilters() {
    return Container(
      color: const Color(0xFFF6F7F8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip('Más cercanos', 'distance', Icons.location_on),
            const SizedBox(width: 8),
            _buildFilterChip('Mejor calificados', 'rating', Icons.star),
            const SizedBox(width: 8),
            _buildFilterChip('Precio', 'price', Icons.attach_money),
            const SizedBox(width: 8),
            _buildFilterChip('Disponibles', 'available', Icons.check_circle),
          ],
        ),
      ),
    );
  }

  /// Chip de filtro individual
  Widget _buildFilterChip(String label, String value, IconData icon) {
    final isSelected = _selectedFilter == value;
    
    return InkWell(
      onTap: () => _changeFilter(value),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected 
                ? AppTheme.primaryColor
                : AppTheme.primaryColor.withValues(alpha: 0.3),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 2,
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color: isSelected ? Colors.white : AppTheme.textPrimary,
            ),
          ],
        ),
      ),
    );
  }

  /// Resultados de búsqueda
  Widget _buildResults() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_searchController.text.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Busca técnicos por especialidad',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    if (_results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No se encontraron técnicos',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Intenta con otra búsqueda',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      color: const Color(0xFFF6F7F8),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      child: ListView.separated(
        itemCount: _results.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final tech = _results[index];
          return _buildTechnicianCard(tech);
        },
      ),
    );
  }

  /// Card de técnico
  Widget _buildTechnicianCard(Map<String, dynamic> tech) {
    final rating = tech['rating'] as Map<String, dynamic>?;
    final ratingValue = (rating?['average'] as num?)?.toDouble() ?? 0.0;
    final availabilityStatus = tech['availabilityStatus'] as String? ?? 'offline';
    final photoUrl = tech['photoUrl'] as String?;
    final fullName = tech['fullName'] as String? ?? 'Técnico';
    final specialty = (tech['specialty'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['General'];

    // Determinar estado de disponibilidad
    final String availabilityText;
    final Color availabilityColor;
    final Color dotColor;

    switch (availabilityStatus) {
      case 'available':
        availabilityText = 'Disponible ahora';
        availabilityColor = Colors.green.shade700;
        dotColor = Colors.green;
        break;
      case 'busy':
        availabilityText = 'Ocupado'; 
        availabilityColor = Colors.red.shade700;
        dotColor = Colors.red;
        break;
      case 'offline':
      default:
        availabilityText = 'No disponible';
        availabilityColor = Colors.grey.shade600;
        dotColor = Colors.grey.shade400;
        break;
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TechnicianDetailView(
              technicianId: tech['uid'] as String,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Foto de perfil
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade200,
                image: photoUrl != null
                    ? DecorationImage(
                        image: NetworkImage(photoUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: photoUrl == null
                  ? Icon(
                      Icons.person,
                      size: 40,
                      color: Colors.grey.shade400,
                    )
                  : null,
            ),

            const SizedBox(width: 16),

            // Información
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nombre y distancia
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          fullName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '-- km', // TODO: Calcular distancia real
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // Especialidad y rating
                  Row(
                    children: [
                      Text(
                        formatSpecialtyDisplay(specialty),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const Text(
                        ' • ',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const Icon(
                        Icons.star,
                        size: 16,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        ratingValue.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Estado de disponibilidad
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dotColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        availabilityText,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: availabilityColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Botón flotante de mapa
  Widget _buildMapButton() {
    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ClientNearbyMapView(
              initialSpecialty: _searchController.text.trim(),
            ),
          ),
        );
      },
      backgroundColor: AppTheme.primaryColor,
      icon: const Icon(Icons.map, color: Colors.white),
      label: const Text(
        'Ver en mapa',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
