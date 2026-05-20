import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Tipos de banner promocional
enum PromoBannerType {
  firstService, // Descuento primer servicio
  seasonal, // Promoción de temporada
  alert, // Aviso importante
  announcement, // Anuncio general
  emergency, // Servicio de emergencia
}

/// Datos del banner
class PromoBannerData {
  final PromoBannerType type;
  final String title;
  final String? subtitle;
  final String? ctaText;
  final VoidCallback? onTap;
  final IconData? icon;

  const PromoBannerData({
    required this.type,
    required this.title,
    this.subtitle,
    this.ctaText,
    this.onTap,
    this.icon,
  });
}

/// Banner promocional reutilizable
class PromoBanner extends StatelessWidget {
  final PromoBannerData data;

  const PromoBanner({
    super.key,
    required this.data,
  });

  /// Obtiene los colores del gradiente según el tipo
  List<Color> _getGradientColors() {
    switch (data.type) {
      case PromoBannerType.firstService:
        return [
          AppTheme.primaryColor,
          AppTheme.primaryColor.withBlue(255),
        ];
      case PromoBannerType.seasonal:
        return [
          Colors.purple.shade400,
          Colors.deepPurple.shade600,
        ];
      case PromoBannerType.alert:
        return [
          Colors.orange.shade400,
          Colors.deepOrange.shade600,
        ];
      case PromoBannerType.announcement:
        return [
          Colors.teal.shade400,
          Colors.cyan.shade600,
        ];
      case PromoBannerType.emergency:
        return [
          Colors.red.shade500,
          Colors.red.shade700,
        ];
    }
  }

  /// Obtiene el icono por defecto según el tipo
  IconData _getDefaultIcon() {
    switch (data.type) {
      case PromoBannerType.firstService:
        return Icons.local_offer;
      case PromoBannerType.seasonal:
        return Icons.celebration;
      case PromoBannerType.alert:
        return Icons.info_outline;
      case PromoBannerType.announcement:
        return Icons.campaign;
      case PromoBannerType.emergency:
        return Icons.emergency;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = _getGradientColors();
    final icon = data.icon ?? _getDefaultIcon();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: data.onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Icono
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                // Contenido
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (data.subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          data.subtitle!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                      if (data.ctaText != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              data.ctaText!,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 16,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Carrusel de banners promocionales
class PromoBannersCarousel extends StatefulWidget {
  final List<PromoBannerData> banners;
  final bool autoPlay;
  final Duration autoPlayInterval;

  const PromoBannersCarousel({
    super.key,
    required this.banners,
    this.autoPlay = true,
    this.autoPlayInterval = const Duration(seconds: 5),
  });

  @override
  State<PromoBannersCarousel> createState() => _PromoBannersCarouselState();
}

class _PromoBannersCarouselState extends State<PromoBannersCarousel> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    if (widget.autoPlay && widget.banners.length > 1) {
      Future.delayed(widget.autoPlayInterval, _autoPlayNext);
    }
  }

  void _autoPlayNext() {
    if (!mounted) return;

    final nextPage = (_currentPage + 1) % widget.banners.length;
    _pageController.animateToPage(
      nextPage,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );

    Future.delayed(widget.autoPlayInterval, _autoPlayNext);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) {
      return const SizedBox.shrink();
    }

    if (widget.banners.length == 1) {
      return PromoBanner(data: widget.banners[0]);
    }

    return Column(
      children: [
        SizedBox(
          height: 140,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: widget.banners.length,
            itemBuilder: (context, index) {
              return PromoBanner(data: widget.banners[index]);
            },
          ),
        ),
        const SizedBox(height: 8),
        // Indicadores de página
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.banners.length,
            (index) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentPage == index ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? AppTheme.primaryColor
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
