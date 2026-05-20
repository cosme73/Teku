import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Tarjeta de desempeño del técnico con calificaciones
class PerformanceCard extends StatelessWidget {
  final double rating;
  final int reviewCount;
  final Map<int, double> ratingDistribution; // Distribución de estrellas (5->78%, 4->15%, etc.)

  const PerformanceCard({
    super.key,
    required this.rating,
    required this.reviewCount,
    required this.ratingDistribution,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Calificación principal
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textPrimary,
                  height: 1,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 4),
              _buildStars(rating),
              const SizedBox(height: 4),
              Text(
                '$reviewCount reseñas',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(width: 24),
          // Distribución de estrellas
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildRatingBar(5, ratingDistribution[5] ?? 0),
                const SizedBox(height: 8),
                _buildRatingBar(4, ratingDistribution[4] ?? 0),
                const SizedBox(height: 8),
                _buildRatingBar(3, ratingDistribution[3] ?? 0),
                const SizedBox(height: 8),
                _buildRatingBar(2, ratingDistribution[2] ?? 0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        IconData icon;

        if (rating >= starValue) {
          icon = Icons.star;
        } else if (rating >= starValue - 0.5) {
          icon = Icons.star_half;
        } else {
          icon = Icons.star_border;
        }

        return Icon(
          icon,
          size: 18,
          color: const Color(0xFFFFA726),
        );
      }),
    );
  }

  Widget _buildRatingBar(int stars, double percentage) {
    return Row(
      children: [
        SizedBox(
          width: 12,
          child: Text(
            '$stars',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage / 100,
              child: Container(
                decoration: BoxDecoration(
                  color: stars >= 4
                      ? AppTheme.primaryColor
                      : stars == 3
                          ? AppTheme.primaryColor.withValues(alpha: 0.5)
                          : Colors.grey[400],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
