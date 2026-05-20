import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/presentation/auth_provider.dart';
import '../data/client_home_service.dart';
import '../widgets/client_header.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/emergency_button.dart';
import '../widgets/trust_indicator.dart';
import '../widgets/categories_grid.dart';
import '../widgets/technician_card.dart';
import '../widgets/promo_banner.dart';
import '../widgets/cliente_bottom_navigation.dart';
import 'client_search_view.dart';
import 'client_nearby_map_view.dart';
import 'client_profile_view.dart';
import 'client_requests_view.dart';
import 'technician_detail_view.dart';
import '../../chat/data/chat_service.dart';
import '../../chat/presentation/client_chats_list_view.dart';

/// Vista principal del Home del Cliente
class ClienteHomeView extends StatefulWidget {
  const ClienteHomeView({super.key});

  @override
  State<ClienteHomeView> createState() => _ClienteHomeViewState();
}

class _ClienteHomeViewState extends State<ClienteHomeView> {
  final ClientHomeService _homeService = ClientHomeService();
  final ChatService _chatService = ChatService();
  ClienteTab _currentTab = ClienteTab.home;

  // Datos dinámicos
  List<TechnicianCardData> _recommendedTechnicians = [];
  List<PromoBannerData> _promoBanners = [];
  int _notificationCount = 0;
  bool _isLoading = true;
  String? _userDistrict;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  /// Cargar todos los datos dinámicos del home
  Future<void> _loadHomeData() async {
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.user?.uid;
    
    if (userId == null) return;

    setState(() => _isLoading = true);

    try {
      // Cargar datos en paralelo
      final results = await Future.wait([
        _homeService.getClientPreferredDistrict(userId),
        _homeService.getUnreadNotificationsCount(userId),
      ]);

      _userDistrict = results[0] as String?;
      _notificationCount = results[1] as int;

      // Cargar técnicos recomendados
      final technicians = await _homeService.getRecommendedTechnicians(
        district: _userDistrict,
        limit: 10,
      );

      // Cargar banners promocionales
      final banners = await _homeService.getActivePromoBanners();

      setState(() {
        _recommendedTechnicians = _convertToTechnicianCardData(technicians);
        _promoBanners = _convertToPromoBannerData(banners);
        _isLoading = false;
      });
    } catch (e) {
      print('Error cargando datos del home: $e');
      setState(() => _isLoading = false);
    }
  }

  /// Convertir Map de Firestore a TechnicianCardData
  List<TechnicianCardData> _convertToTechnicianCardData(List<Map<String, dynamic>> technicians) {
    return technicians.map((tech) {
      // Obtener datos anidados de forma segura
      final rating = tech['rating'] as Map<String, dynamic>?;
      final verification = tech['verification'] as Map<String, dynamic>?;
      final availabilityStatus = tech['availabilityStatus'] as String? ?? 'offline';
      
      return TechnicianCardData(
        id: tech['uid'] as String? ?? tech['id'] as String? ?? '',
        name: tech['fullName'] as String? ?? 'Técnico',
        specialty: (tech['specialty'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['General'],
        rating: (rating?['average'] as num?)?.toDouble() ?? 0.0,
        reviewsCount: (rating?['totalReviews'] as int?) ?? 0,
        distance: '-- km', // TODO: Calcular distancia real
        isVerified: (verification?['dniVerified'] as bool?) ?? false,
        trustScore: (tech['trustScore'] as num?)?.toDouble() ?? 0.0,
        photoUrl: tech['photoUrl'] as String?,
        availabilityStatus: availabilityStatus,
      );
    }).toList();
  }

  /// Convertir banners de Firestore a PromoBannerData
  List<PromoBannerData> _convertToPromoBannerData(List<Map<String, dynamic>> banners) {
    return banners.map((banner) {
      return PromoBannerData(
        type: _getPromoBannerType(banner['type'] as String?),
        title: banner['title'] as String? ?? '',
        subtitle: banner['message'] as String? ?? '',
        ctaText: banner['ctaText'] as String? ?? 'Ver más',
        onTap: () {
          // TODO: Navegar según el tipo de banner
          debugPrint('Banner tap: ${banner['id']}');
        },
      );
    }).toList();
  }

  PromoBannerType _getPromoBannerType(String? type) {
    switch (type) {
      case 'discount':
        return PromoBannerType.firstService;
      case 'alert':
        return PromoBannerType.alert;
      default:
        return PromoBannerType.firstService;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final fullName = authProvider.userName ?? 'Usuario';
    final firstName = fullName.split(' ').first; // Solo primer nombre
    final photoUrl = authProvider.userPhotoUrl; // Foto de perfil
    final userId = authProvider.user?.uid;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _buildCurrentTab(firstName, photoUrl),
            ),
            // Navbar con contador de chats en tiempo real
            if (userId != null)
              StreamBuilder<int>(
                stream: _chatService.getTotalUnreadCountStream(userId),
                builder: (context, snapshot) {
                  final unreadCount = snapshot.data ?? 0;
                  return ClienteBottomNavigation(
                    currentTab: _currentTab,
                    onTabChanged: (tab) {
                      setState(() {
                        _currentTab = tab;
                      });
                    },
                    unreadChatsCount: unreadCount > 0 ? unreadCount : null,
                  );
                },
              )
            else
              ClienteBottomNavigation(
                currentTab: _currentTab,
                onTabChanged: (tab) {
                  setState(() {
                    _currentTab = tab;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentTab(String userName, String? photoUrl) {
    switch (_currentTab) {
      case ClienteTab.home:
        return _buildHomeTab(userName, photoUrl);
      case ClienteTab.orders:
        return const ClientRequestsView(embedded: true); // Embebida sin AppBar
      case ClienteTab.chats:
        return const ClientChatsListView(); // Vista de lista de chats
      case ClienteTab.profile:
        return const ClientProfileView();
    }
  }

  Widget _buildHomeTab(String userName, String? photoUrl) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          ClientHeader(
            userName: userName,
            photoUrl: photoUrl,
            notificationCount: _notificationCount, // Dinámico
            onNotificationTap: () {
              // TODO: Navegar a notificaciones
            },
          ),

          const SizedBox(height: 16),

          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SearchBarWidget(
              hintText: '¿Qué servicio necesitas?',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ClientSearchView(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Botón de emergencia
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: EmergencyButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ClientNearbyMapView(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Indicador de confianza
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: TrustIndicator(),
          ),

          const SizedBox(height: 24),

          // Grid de categorías
          CategoriesGrid(
            onCategoryTap: (category) {
              // TODO: Navegar a categoría seleccionada
              debugPrint('Categoría seleccionada: ${category.name}');
            },
          ),

          const SizedBox(height: 8),

          // Técnicos recomendados (dinámico)
          if (_recommendedTechnicians.isNotEmpty)
            TechniciansCarousel(
              title:  'Técnicos recomendados',
              technicians: _recommendedTechnicians,
              onTechnicianTap: (technician) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TechnicianDetailView(
                      technicianId: technician.id,
                    ),
                  ),
                );
              },
            )
          else
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No hay técnicos disponibles en tu zona'),
            ),

          const SizedBox(height: 8),

          // Banners promocionales (dinámico)
          if (_promoBanners.isNotEmpty)
            PromoBannersCarousel(
              banners: _promoBanners,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 6),
            ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
