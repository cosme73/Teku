import 'package:flutter/material.dart';

/// Marcador de casa para ubicación registrada del usuario
class HomeIconMarker extends StatelessWidget {
  final Color color;
  final double size;

  const HomeIconMarker({
    super.key,
    this.color = const Color(0xFFEF4444), // Rojo
    this.size = 32.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Icon(
        Icons.home,
        color: color,
        size: size,
      ),
    );
  }
}
