# Guía de Widgets Reutilizables - Técnico

Esta guía documenta los widgets reutilizables creados para el módulo de técnico de TEKU.

## 📋 Índice

1. [TechnicianProvider](#technicianprovider)
2. [TechnicianHeader](#technicianheader)
3. [StatusToggle](#statustoggle)
4. [CurrentServiceCard](#currentservicecard)
5. [PerformanceCard](#performancecard)
6. [TechnicianBottomNavigation](#technicianbottomnavigation)
7. [SosModal](#sosmodal)
8. [TechnicianHomeView](#technicianhomeview)

---

## TechnicianProvider

**Ubicación:** `lib/features/tecnico/presentation/technician_provider.dart`

Provider que maneja el estado y datos del técnico conectado con Firebase.

### Uso

```dart
// En main.dart (ya configurado)
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => TechnicianProvider()),
  ],
)

// En un widget
final techProvider = context.watch<TechnicianProvider>();
final status = techProvider.availabilityStatus; // 'available', 'busy', 'offline'
```

### Métodos Principales

```dart
// Cargar datos del técnico
await techProvider.loadTechnicianData(technicianId);

// Stream en tiempo real
techProvider.getTechnicianStream(technicianId).listen((data) {
  // Reaccionar a cambios
});

// Actualizar estado de disponibilidad
final success = await techProvider.updateAvailabilityStatus(
  technicianId,
  'available', // 'available', 'busy', 'offline'
);
```

### Características

- ✅ Gestión automática de estado con Firebase
- ✅ Stream en tiempo real para actualizaciones
- ✅ Actualización de `availabilityStatus` en Firestore
- ✅ Manejo de errores y loading states

---

## TechnicianHeader

**Ubicación:** `lib/features/tecnico/widgets/technician_header.dart`

Header reutilizable para todas las pantallas del técnico.

### Uso

```dart
TechnicianHeader(
  firstName: 'Juan',
  photoUrl: authProvider.userPhotoUrl,
  onSOSPressed: () => _showSOSModal(),
  onSettingsPressed: () => Navigator.push(...),
  showOnlineStatus: true, // opcional
)
```

### Parámetros

- **firstName** (String): Primer nombre del técnico (se muestra en lugar de "TEKU")
- **photoUrl** (String?): URL de la foto de perfil
- **showOnlineStatus** (bool): Mostrar indicador verde de online (default: true)
- **onSOSPressed** (VoidCallback?): Callback del botón SOS
- **onSettingsPressed** (VoidCallback?): Callback del botón de configuración
- **title** (String?): Título personalizado (default: "{firstName} — Mi panel")
- **backgroundColor** (Color?): Color de fondo (default: #E8F4FF)

### Características

- ✅ Reutilizable en múltiples pantallas
- ✅ Avatar con indicador de estado online
- ✅ Botón SOS con animación de ping
- ✅ Botón de configuración
- ✅ Título personalizable con nombre del técnico

---

## StatusToggle

**Ubicación:** `lib/features/tecnico/widgets/status_toggle.dart`

Toggle avanzado con 3 estados de disponibilidad que se sincroniza con Firebase.

### Uso

```dart
StatusToggle(
  currentStatus: TechnicianStatus.available,
  isLoading: false,
  onStatusChanged: (newStatus) async {
    // Actualizar en Firebase
    await techProvider.updateAvailabilityStatus(
      technicianId,
      _statusToString(newStatus),
    );
  },
)
```

### Parámetros

- **currentStatus** (TechnicianStatus): Estado actual del técnico
- **onStatusChanged** (ValueChanged<TechnicianStatus>): Callback cuando cambia
- **isLoading** (bool): Muestra indicador de carga (default: false)

### Enum TechnicianStatus

```dart
enum TechnicianStatus {
  available,  // Disponible - acepta pedidos (Verde)
  busy,       // Ocupado - no acepta pedidos (Rojo)
  offline,    // No disponible - fuera de servicio (Gris)
}
```

### Mapeo con Firebase

```dart
// TechnicianStatus -> String (Firebase)
TechnicianStatus.available  -> 'available'
TechnicianStatus.busy       -> 'busy'
TechnicianStatus.offline    -> 'offline'
```

### Características

- ✅ **3 estados** con colores diferenciados:
  - **Disponible**: Verde (#2E7D32)
  - **Ocupado**: Rojo (#D32F2F)
  - **Offline**: Gris oscuro
- ✅ Diseño mejorado con borders y sombras
- ✅ Iconos outlined/filled según estado
- ✅ Indicador de carga integrado
- ✅ Descripción dinámica por estado
- ✅ Actualización en tiempo real a Firebase

---

## CurrentServiceCard

**Ubicación:** `lib/features/tecnico/widgets/current_service_card.dart`

Tarjeta que muestra el servicio actualmente en progreso.

### Uso

```dart
CurrentServiceCard(
  serviceTitle: 'Reparación de Aire Acondicionado',
  address: 'Calle Los Pinos 142, Miraflores',
  elapsedTime: '00:45 min',
  onRoutePressed: () {
    // Abrir mapa con ruta
  },
  onFinishPressed: () {
    // Finalizar servicio
  },
)
```

### Parámetros

- **serviceTitle** (String): Título del servicio
- **address** (String): Dirección del servicio
- **elapsedTime** (String): Tiempo transcurrido (formato: "HH:MM min")
- **onRoutePressed** (VoidCallback): Callback para ver ruta
- **onFinishPressed** (VoidCallback): Callback para finalizar servicio

### Características

- ✅ Icono de ingeniería con sombra de color
- ✅ Border izquierdo de color primario
- ✅ Temporizador con color naranja
- ✅ Botones de Ruta y Finalizar
- ✅ Indicador de ubicación

---

## PerformanceCard

**Ubicación:** `lib/features/tecnico/widgets/performance_card.dart`

Tarjeta de desempeño con calificación y distribución de estrellas.

### Uso

```dart
PerformanceCard(
  rating: 4.8,
  reviewCount: 42,
  ratingDistribution: {
    5: 78,  // 78% de calificaciones de 5 estrellas
    4: 15,  // 15% de 4 estrellas
    3: 5,   // 5% de 3 estrellas
    2: 2,   // 2% de 2 estrellas
  },
)
```

### Parámetros

- **rating** (double): Calificación promedio (0.0 - 5.0)
- **reviewCount** (int): Número total de reseñas
- **ratingDistribution** (Map<int, double>): Distribución porcentual de estrellas

### Características

- ✅ Calificación grande y visible (tipografía bold)
- ✅ Sistema de estrellas con half-star
- ✅ Barras de progreso por nivel de calificación
- ✅ Código de colores: 
  - 5-4 estrellas: Color primario
  - 3 estrellas: Color primario semi-transparente
  - 2-1 estrellas: Gris

---

## TechnicianBottomNavigation

**Ubicación:** `lib/features/tecnico/widgets/technician_bottom_navigation.dart`

Barra de navegación inferior con 4 tabs: Panel, Agenda, Avisos y Perfil.

### Uso

```dart
class _TechnicianHomeViewState extends State<TechnicianHomeView> {
  TechnicianTab _currentTab = TechnicianTab.panel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildCurrentTab(),
      bottomNavigationBar: TechnicianBottomNavigation(
        currentTab: _currentTab,
        onTabChanged: (tab) {
          setState(() => _currentTab = tab);
        },
        notificationCount: 3, // Opcional
      ),
    );
  }
}
```

### Parámetros

- **currentTab** (TechnicianTab): Tab actualmente seleccionado
- **onTabChanged** (ValueChanged<TechnicianTab>): Callback cuando cambia el tab
- **notificationCount** (int?): Número de notificaciones (opcional)

### Enum TechnicianTab

```dart
enum TechnicianTab {
  panel,          // Panel principal
  agenda,         // Agenda de citas
  notifications,  // Notificaciones/Avisos
  profile,        // Perfil del técnico
}
```

### Características

- ✅ Iconos outlined/filled según estado
- ✅ Badge de notificaciones con contador
- ✅ Animaciones de color
- ✅ Altura de 84px con SafeArea
- ✅ Sombra superior sutil

---

## SosModal

**Ubicación:** `lib/features/tecnico/widgets/sos_modal.dart`

Modal de emergencia SOS con opciones de incidente y compartir ubicación.

### Uso

```dart
// Mostrar modal
SosModal.show(
  context,
  onConfirm: (type, shareLocation) {
    // Manejar emergencia
    print('Tipo: $type, Ubicación: $shareLocation');
  },
);
```

### Parámetros del método show

- **context** (BuildContext): Contexto de la aplicación
- **onConfirm** (Function(EmergencyType, bool)): Callback al confirmar emergencia

### Enum EmergencyType

```dart
enum EmergencyType {
  danger,             // Me siento en peligro
  conflictiveClient,  // Cliente conflictivo
  medical,            // Emergencia médica
  support,            // Contactar soporte
}
```

### Características

- ✅ Grid 2x2 de opciones de emergencia
- ✅ Animación de pulse en icono de emergencia
- ✅ Selección visual con checkmark
- ✅ Toggle de compartir ubicación
- ✅ Colores diferenciados por tipo:
  - Peligro: Rojo
  - Cliente conflictivo: Naranja
  - Emergencia médica: Azul
  - Soporte: Verde
- ✅ Fondo oscuro semi-transparente
- ✅ Tema oscuro (dark theme)
- ✅ Botón rojo prominente de confirmación

---

## TechnicianHomeView

**Ubicación:** `lib/features/tecnico/presentation/tecnico_home_view.dart`

Vista principal del panel del técnico completamente funcional con Firebase.

### Estructura

```dart
TechnicianHomeView
├── TechnicianHeader (Reutilizable)
│   ├── Avatar con estado online
│   ├── Título "{firstName} — Mi panel"
│   ├── Botón SOS (con ping animado)
│   └── Botón Settings
├── Contenido (Scroll)
│   ├── MainCard
│   │   ├── Balance actual (S/ 450.00)
│   │   ├── Agenda hoy (3 citas)
│   │   └── StatusToggle (3 estados + Firebase)
│   ├── Estado Actual
│   │   └── CurrentServiceCard (condicional)
│   ├── Mi Desempeño
│   │   └── PerformanceCard
│   └── Botones de acción rápida
│       ├── Pagos
│       └── Historial
├── FAB "Nuevo servicio"
└── TechnicianBottomNavigation
```

### Características Implementadas

#### ✅ Funcionalidad Completa

1. **Nombre del Técnico**: Muestra el **primer nombre** del usuario en lugar de "TEKU"
2. **Estado Sincronizado**: 
   - 3 estados (disponible/ocupado/offline)
   - Actualización en tiempo real a Firebase
   - Confirmación visual con SnackBar
3. **Provider Pattern**: Usa `TechnicianProvider` para gestión de estado
4. **Widgets Reutilizables**: 
   - `TechnicianHeader` para el encabezado
   - `StatusToggle` para cambiar disponibilidad
   - Todos los componentes son modulares

#### Cambios de Estado en Firebase

```dart
// Al cambiar estado
StatusToggle(
  currentStatus: currentStatus,
  isLoading: _isUpdatingStatus,
  onStatusChanged: (newStatus) async {
    // Actualiza en technicians/{uid}/availabilityStatus
    final success = await techProvider.updateAvailabilityStatus(
      technicianId,
      'available', // o 'busy' o 'offline'
    );
    
    // Muestra confirmación
    if (success) {
      ScaffoldMessenger.show(
        '✅ Ahora estás disponible para recibir solicitudes'
      );
    }
  },
)
```

### Mensajes de Confirmación

- **Disponible**: ✅ Ahora estás disponible para recibir solicitudes
- **Ocupado**: 🔴 Marcado como ocupado
- **Offline**: ⚫ Desconectado del sistema

---

## 🎨 Temas y Colores

### Paleta de Colores Técnico

```dart
// Colores principales
Color background = Color(0xFFE8F4FF);  // Azul claro
Color primary = Color(0xFF0B57A2);     // Azul TEKU
Color success = Color(0xFF10B981);     // Verde (disponible)
Color danger = Color(0xFFD32F2F);      // Rojo (SOS)
Color warning = Color(0xFFED6C02);     // Naranja (en progreso)
Color accent = Color(0xFF1E88E5);      // Azul acento

// Colores de tarjetas
Color cardBackground = Colors.white;
Color statCardBg = Colors.grey[50];

// Dark theme (para SOS Modal)
Color darkBg = Color(0xFF1C2127);
Color darkBorder = Color(0xFF3B4754);
Color darkSecondary = Color(0xFF252A31);
Color darkText = Color(0xFF9DABB9);
```

### Sombras

```dart
// Sombra suave para tarjetas
BoxShadow(
  color: AppTheme.primaryColor.withValues(alpha: 0.08),
  blurRadius: 20,
  offset: Offset(0, 4),
)

// Sombra para FAB
BoxShadow(
  color: AppTheme.primaryColor.withValues(alpha: 0.2),
  blurRadius: 12,
  offset: Offset(0, 4),
)
```

---

## 📱 Ejemplo de Vista Completa

```dart
import 'package:flutter/material.dart';
import 'package:teku/features/tecnico/presentation/tecnico_home_view.dart';

void main() {
  runApp(MaterialApp(
    home: TecnicoHomeView(),
  ));
}
```

---

## 🔄 Próximos Pasos

### Funcionalidades Pendientes

- [ ] Integrar con backend para datos reales
- [ ] Implementar temporizador real para servicio activo
- [ ] Conectar botón de ruta con Google Maps
- [ ] Implementar lógica de finalizar servicio
- [ ] Crear vistas para tabs de Agenda, Avisos y Perfil
- [ ] Agregar animaciones de transición entre tabs
- [ ] Implementar notificaciones push
- [ ] Conectar sistema SOS con backend
- [ ] Agregar geolocalización en tiempo real

### Mejoras de UX

- [ ] Agregar skeleton loaders
- [ ] Implementar pull-to-refresh
- [ ] Añadir haptic feedback en botones importantes
- [ ] Crear animaciones de entrada para tarjetas
- [ ] Optimizar rendimiento del scroll

---

## 📝 Notas de Implementación

### Animaciones

1. **SOS Ping**: TweenAnimationBuilder con loop manual
2. **Status Toggle**: AnimatedContainer con duration de 300ms
3. **Modal**: Utiliza `AnimatedBuilder` para el pulse del icono

### Gestión de Estado

Actualmente usando `setState` local. Para producción, considerar:
- Provider para estado global del técnico
- Bloc/Cubit para lógica de negocio
- GetX para navegación y dependencias

### Accesibilidad

- Todos los botones tienen labels semánticos
- Tamaño mínimo de tap: 40x40
- Contraste de colores WCAG AA compliant
- Soporte para lectores de pantalla

---

**Última actualización:** 7 de febrero de 2026
**Versión:** 1.0.0
**Autor:** TEKU Development Team
