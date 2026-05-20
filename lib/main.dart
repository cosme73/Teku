import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/firebase/firebase_config.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/auth/presentation/auth_wrapper.dart';
import 'features/tecnico/presentation/technician_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase
  await FirebaseConfig.initialize();

  runApp(const TekuApp());
}

class TekuApp extends StatelessWidget {
  const TekuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TechnicianProvider()),
      ],
      child: MaterialApp(
        title: 'TEKU - Servicios Técnicos',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,

        // Pantalla inicial que verifica autenticación
        home: const AuthWrapper(),

        // Todas las rutas de la app
        routes: AppRouter.getRoutes(),
      ),
    );
  }
}
