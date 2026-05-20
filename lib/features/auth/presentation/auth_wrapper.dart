import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/firebase/firebase_config.dart';
import 'auth_provider.dart';
import 'role_selection_view.dart';
import '../../cliente/presentation/cliente_home_view.dart';
import '../../cliente/presentation/onboarding/client_onboarding_view.dart';
import '../../tecnico/presentation/tecnico_home_view.dart';
import '../../tecnico/presentation/onboarding/technician_onboarding_view.dart';
import '../../admin/presentation/admin_home_view.dart';

/// Widget que maneja la navegación inicial según el estado de autenticación
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Mostrar loading mientras se verifica el estado
        if (authProvider.isLoading) {
          return const Scaffold(
            backgroundColor: AppTheme.backgroundColor,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Verificando sesión...',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Si está autenticado, verificar si completó onboarding
        if (authProvider.isAuthenticated && authProvider.userRole != null) {
          final role = authProvider.userRole!;
          final uid = authProvider.user?.uid;

          if (uid == null) {
            return const RoleSelectionView();
          }
          
          if (role == 'admin') {
            return const AdminHomeView();
          } else if (role == 'client') {
            // Verificar si completó onboarding
            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection(FirebaseConfig.clientsCollection)
                  .doc(uid)
                  .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    backgroundColor: AppTheme.backgroundColor,
                    body: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
                  return const ClienteHomeView();
                }

                final data = snapshot.data!.data() as Map<String, dynamic>;
                final profileCompleted = data['profileCompleted'] ?? false;

                if (!profileCompleted) {
                  return ClientOnboardingView(clientId: uid);
                }

                return const ClienteHomeView();
              },
            );
          } else if (role == 'technician' || role == 'both') {
            // Verificar si completó onboarding
            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection(FirebaseConfig.techniciansCollection)
                  .doc(uid)
                  .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    backgroundColor: AppTheme.backgroundColor,
                    body: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
                  return const TecnicoHomeView();
                }

                final data = snapshot.data!.data() as Map<String, dynamic>;
                final profileCompleted = data['profileCompleted'] ?? false;

                if (!profileCompleted) {
                  return TechnicianOnboardingView(technicianId: uid);
                }

                return const TecnicoHomeView();
              },
            );
          }
        }

        // Si no está autenticado o no tiene rol, mostrar selección
        return const RoleSelectionView();
      },
    );
  }
}
