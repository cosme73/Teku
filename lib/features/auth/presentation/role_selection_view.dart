import 'package:flutter/material.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';

/// Pantalla de selección de rol (primera pantalla de la app)
class RoleSelectionView extends StatelessWidget {
  const RoleSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 40),

                // Logo / Header Area
                _buildHeader(),

                const SizedBox(height: 24),

                // Hero Image Section
                _buildHeroImage(),

                const SizedBox(height: 32),

                // Text Content
                _buildTextContent(),

                const SizedBox(height: 48),

                // Actions Area
                _buildActionButtons(context),

                const SizedBox(height: 24),

                // Footer / Login Link
                _buildFooter(context),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Logo con imagen redondeada
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withAlpha(74),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.cover,
            ),
          ),
        ),

        const SizedBox(width: 12),

        // Título TEKU
        const Text(
          'TEKU',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w900,
            color: AppTheme.primaryColor,
            letterSpacing: -1,
            shadows: [
              Shadow(
                blurRadius: 1.0,
                color: AppTheme.primaryColor,
                offset: Offset(0, 0),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroImage() {
    return Container(
      width: double.infinity,
      height: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: const DecorationImage(
          image: NetworkImage(

'https://images.unsplash.com/photo-1749532125405-70950966b0e5?q=80&w=1171&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',          ),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black.withAlpha(25)],
          ),
        ),
      ),
    );
  }

  Widget _buildTextContent() {
    return Column(
      children: [
        const Text(
          'Ayuda profesional para tu hogar.',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF140C1D),
            height: 1.2,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 16),

        Text(
          'Servicios para el hogar simplificados. Conéctate con expertos de confianza o encuentra tu próximo trabajo.',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[600],
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        // Botón Cliente (Primary)
        _buildRoleButton(
          context: context,
          title: 'Soy Cliente',
          subtitle: 'Encuentra un profesional',
          icon: Icons.person,
          isPrimary: true,
          onPressed: () {
            Navigator.pushNamed(context, AppRouter.registerClient);
          },
        ),

        const SizedBox(height: 16),

        // Botón Técnico (Secondary)
        _buildRoleButton(
          context: context,
          title: 'Soy Técnico',
          subtitle: 'Encuentra trabajo',
          icon: Icons.engineering,
          isPrimary: false,
          onPressed: () {
            Navigator.pushNamed(context, AppRouter.registerTechnician);
          },
        ),
      ],
    );
  }

  Widget _buildRoleButton({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isPrimary,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: isPrimary
            ? AppTheme.primaryColor
            : AppTheme.primaryColor.withAlpha(25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPrimary
              ? Colors.transparent
              : AppTheme.primaryColor.withAlpha(51),
          width: 1,
        ),
        boxShadow: isPrimary
            ? [
                BoxShadow(
                  color: AppTheme.primaryColor.withAlpha(74),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                // Icono
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isPrimary
                        ? Colors.white.withAlpha(54)
                        : AppTheme.primaryColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    icon,
                    color: isPrimary ? Colors.white : AppTheme.primaryColor,
                    size: 20,
                  ),
                ),

                const SizedBox(width: 16),

                // Texto
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isPrimary
                              ? Colors.white
                              : const Color(0xFF140C1D),
                        ),
                      ),
                      Text(
                        subtitle.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isPrimary
                              ? Colors.white.withAlpha(190)
                              : Colors.grey[500],
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),

                // Flecha
                Icon(
                  Icons.arrow_forward_ios,
                  color: isPrimary
                      ? Colors.white.withAlpha(180)
                      : Colors.grey[400],
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '¿Ya tienes cuenta?',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () {
                // Navegar a login
                Navigator.pushNamed(context, AppRouter.login);
              },
              child: Text(
                'Iniciar sesión',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
