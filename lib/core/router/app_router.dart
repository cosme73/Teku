import 'package:flutter/material.dart';
import '../../features/auth/presentation/role_selection_view.dart';
import '../../features/auth/presentation/login_view.dart';
import '../../features/auth/presentation/register_view.dart';
import '../../features/auth/presentation/register_client_view.dart';
import '../../features/auth/presentation/register_technician_view.dart';
import '../../features/cliente/presentation/cliente_home_view.dart';
import '../../features/tecnico/presentation/tecnico_home_view.dart';
import '../../features/admin/presentation/admin_login_view.dart';
import '../../features/admin/presentation/admin_home_view.dart';

/// Router principal de la app TEKU
/// Maneja la navegación entre módulos de técnico y cliente
class AppRouter {
  // Rutas de autenticación
  static const String login = '/login';
  static const String register = '/register';
  static const String registerClient = '/register/client';
  static const String registerTechnician = '/register/technician';
  static const String roleSelection = '/role-selection';

  // Rutas compartidas
  static const String perfil = '/perfil';
  static const String chat = '/chat';
  static const String chatDetalle = '/chat/detalle';

  // Rutas TÉCNICO
  static const String tecnicoHome = '/tecnico/home';
  static const String tecnicoAgenda = '/tecnico/agenda';
  static const String tecnicoCotizaciones = '/tecnico/cotizaciones';
  static const String tecnicoGanancias = '/tecnico/ganancias';

  // Rutas CLIENTE
  static const String clienteHome = '/cliente/home';
  static const String clienteBuscador = '/cliente/buscador';
  static const String clienteSolicitud = '/cliente/solicitud';
  static const String clienteCalificacion = '/cliente/calificacion';

  // Rutas de servicios y pagos
  static const String servicioDetalle = '/servicio/detalle';
  static const String pagoConfirmacion = '/pago/confirmacion';

  // Rutas de administración (solo desarrollo)
  static const String adminLogin = '/admin/login';
  static const String adminSeed = '/admin/seed';
  static const String adminHome = '/admin/home';

  /// Genera las rutas de la aplicación
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      roleSelection: (context) => const RoleSelectionView(), // Nueva pantalla inicial
      login: (context) => const LoginView(), // Pantalla de login
      register: (context) => const RegisterView(), // Pantalla de registro (legacy)
      registerClient: (context) => const RegisterClientView(), // Registro de cliente
      registerTechnician: (context) => const RegisterTechnicianView(), // Registro de técnico
      
      // Compartidas
      perfil: (context) => const Placeholder(), // TODO: PerfilView
      chat: (context) => const Placeholder(), // TODO: ChatListView
      
      // Técnico
      tecnicoHome: (context) => const TecnicoHomeView(),
      tecnicoAgenda: (context) => const Placeholder(), // TODO: AgendaView
      tecnicoCotizaciones: (context) => const Placeholder(), // TODO: CotizacionesView
      tecnicoGanancias: (context) => const Placeholder(), // TODO: GananciasView
      
      // Cliente
      clienteHome: (context) => const ClienteHomeView(),
      clienteBuscador: (context) => const Placeholder(), // TODO: BuscadorView
      clienteSolicitud: (context) => const Placeholder(), // TODO: SolicitudView
      clienteCalificacion: (context) => const Placeholder(), // TODO: CalificacionView
      
      // Admin (solo desarrollo)
      adminLogin: (context) => const AdminLoginView(),
      adminSeed: (context) => const AdminHomeView(),
      adminHome: (context) => const AdminHomeView(),
    };
  }

  /// Navega a la ruta inicial según el rol del usuario
  static String getInitialRoute(String? userRole) {
    // Siempre empezar con selección de rol
    return roleSelection;
  }
}
