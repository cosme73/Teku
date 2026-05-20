import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Indicador de confianza y pago seguro
class TrustIndicator extends StatelessWidget {
  const TrustIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.verified_user,
            color: Colors.green,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            'PAGO SEGURO & GARANTÍA TEKU',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
