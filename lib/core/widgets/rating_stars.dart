import 'package:flutter/material.dart';

/// Widget para mostrar calificaciones con estrellas
class RatingStars extends StatelessWidget {
  final double rating;
  final double size;
  final Color? color;

  const RatingStars({
    super.key,
    required this.rating,
    this.size = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final starColor = color ?? Colors.amber;
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return Icon(Icons.star, size: size, color: starColor);
        } else if (index < rating) {
          return Icon(Icons.star_half, size: size, color: starColor);
        } else {
          return Icon(Icons.star_outline, size: size, color: starColor);
        }
      }),
    );
  }
}
