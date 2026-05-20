# Guía de Widgets Reutilizables - Cliente

Esta guía documenta los widgets reutilizables creados para el módulo de cliente de TEKU.

## 📋 Índice

1. [ClientHeader](#clientheader)
2. [SearchBarWidget](#searchbarwidget)
3. [EmergencyButton](#emergencybutton)
4. [TrustIndicator](#trustindicator)
5. [CategoriesGrid](#categoriesgrid)
6. [TechnicianCard](#techniciancard)
7. [PromoBanner](#promobanner)
8. [ClienteBottomNavigation](#clientebottomnavigation)

---

## ClientHeader

**Ubicación:** `lib/features/cliente/widgets/client_header.dart`

Widget de encabezado que muestra la foto de perfil del usuario, saludo personalizado y notificaciones.

### Uso

```dart
ClientHeader(
  userName: 'Juan Pérez',
  photoUrl: 'https://example.com/photo.jpg', // Opcional
  notificationCount: 5,
  onNotificationTap: () {
    // Navegar a notificaciones
  },
)
```

### Parámetros

- `userName` (required): Nombre del usuario para el saludo
- `photoUrl` (optional): URL de la foto de perfil
- `notificationCount` (default: 0): Número de notificaciones sin leer
- `onNotificationTap` (optional): Callback cuando se toca el botón de notificaciones

---

## SearchBarWidget

**Ubicación:** `lib/features/cliente/widgets/search_bar_widget.dart`

Barra de búsqueda reutilizable con icono y placeholder personalizable.

### Uso

```dart
SearchBarWidget(
  hintText: '¿Qué servicio necesitas?',
  onTap: () {
    // Navegar a pantalla de búsqueda
  },
  onChanged: (text) {
    // Filtrar resultados en tiempo real
  },
)
```

### Parámetros

- `hintText` (default: 'Buscar...'): Texto placeholder
- `onTap` (optional): Callback cuando se toca la barra
- `onChanged` (optional): Callback cuando cambia el texto

---

## EmergencyButton

**Ubicación:** `lib/features/cliente/widgets/emergency_button.dart`

Botón de emergencia destacado para solicitudes urgentes.

### Uso

```dart
EmergencyButton(
  onPressed: () {
    // Navegar a búsqueda de emergencia
  },
)
```

### Parámetros

- `onPressed` (optional): Callback cuando se presiona el botón

---

## TrustIndicator

**Ubicación:** `lib/features/cliente/widgets/trust_indicator.dart`

Indicador de confianza y seguridad de la plataforma.

### Uso

```dart
TrustIndicator()
```

### Parámetros

Ninguno. Es un widget estático que muestra el mensaje de seguridad TEKU.

---

## CategoriesGrid

**Ubicación:** `lib/features/cliente/widgets/categories_grid.dart`

Grid de categorías de servicios con iconos y nombres.

### Uso

```dart
// Con categorías por defecto
CategoriesGrid(
  onCategoryTap: (category) {
    Navigator.pushNamed(
      context, 
      '/category/${category.id}',
    );
  },
)

// Con categorías personalizadas
CategoriesGrid(
  categories: [
    ServiceCategory(
      id: 'custom',
      name: 'Mi Categoría',
      icon: Icons.build,
      color: Colors.blue,
    ),
  ],
  onCategoryTap: (category) {
    // Manejar selección
  },
)
```

### Parámetros

- `categories` (optional): Lista de categorías personalizadas. Si no se proporciona, usa las 6 categorías por defecto
- `onCategoryTap` (optional): Callback cuando se selecciona una categoría

### Modelo ServiceCategory

```dart
ServiceCategory(
  id: 'electricidad',        // ID único
  name: 'Luz',              // Nombre a mostrar
  icon: Icons.bolt,         // Icono
  color: Colors.amber,      // Color opcional
)
```

### Categorías por defecto

1. Luz (Electricidad)
2. Plomería
3. Madera (Carpintería)
4. Pintura
5. Limpieza
6. Clima (A/C)

---

## TechnicianCard

**Ubicación:** `lib/features/cliente/widgets/technician_card.dart`

Tarjeta horizontal de técnico con foto, nombre, especialidad, rating y distancia.

### Uso Individual

```dart
TechnicianCard(
  technician: TechnicianCardData(
    id: '1',
    name: 'Carlos Mendoza',
    specialty: 'Electricista',
    rating: 4.9,
    reviewsCount: 127,
    distance: '2.3 km',
    isVerified: true,
    trustScore: 0.95,
  ),
  onTap: () {
    // Navegar al perfil
  },
  showDistance: true,
)
```

### Uso en Carrusel

```dart
TechniciansCarousel(
  title: 'Técnicos recomendados',
  technicians: listaTecnicos,
  onTechnicianTap: (technician) {
    Navigator.pushNamed(
      context,
      '/technician/${technician.id}',
    );
  },
)
```

### Modelo TechnicianCardData

```dart
TechnicianCardData(
  id: '1',                  // ID único (required)
  name: 'Juan Pérez',       // Nombre (required)
  specialty: 'Plomero',     // Especialidad (required)
  rating: 4.8,              // Rating 0-5 (required)
  reviewsCount: 98,         // Número de reseñas (required)
  photoUrl: 'https://...',  // URL foto (optional)
  distance: '1.5 km',       // Distancia (optional)
  isVerified: true,         // Verificado (default: false)
  trustScore: 0.92,         // Score 0-1 (optional)
)
```

---

## PromoBanner

**Ubicación:** `lib/features/cliente/widgets/promo_banner.dart`

Banner promocional dinámico que puede mostrar diferentes tipos de avisos.

### Tipos de Banner

```dart
enum PromoBannerType {
  firstService,  // Descuento primer servicio (azul)
  seasonal,      // Promoción de temporada (morado)
  alert,         // Aviso importante (naranja)
  announcement,  // Anuncio general (teal)
  emergency,     // Servicio de emergencia (rojo)
}
```

### Uso Individual

```dart
PromoBanner(
  data: PromoBannerData(
    type: PromoBannerType.firstService,
    title: '¡25% OFF en tu primer servicio!',
    subtitle: 'Usa el código TEKU25',
    ctaText: 'Aprovechar ahora',
    icon: Icons.local_offer, // Opcional
    onTap: () {
      // Navegar a promoción
    },
  ),
)
```

### Uso en Carrusel

```dart
PromoBannersCarousel(
  banners: [
    PromoBannerData(
      type: PromoBannerType.firstService,
      title: '¡25% OFF!',
      subtitle: 'Código TEKU25',
      ctaText: 'Ver más',
      onTap: () {},
    ),
    PromoBannerData(
      type: PromoBannerType.alert,
      title: 'Nuevas medidas',
      subtitle: 'Técnicos verificados',
      ctaText: 'Más info',
      onTap: () {},
    ),
  ],
  autoPlay: true,
  autoPlayInterval: Duration(seconds: 6),
)
```

### Colores por Tipo

- `firstService`: Azul gradiente (tema primario)
- `seasonal`: Morado gradiente
- `alert`: Naranja gradiente
- `announcement`: Teal gradiente
- `emergency`: Rojo gradiente

### Iconos por Defecto

- `firstService`: Icons.local_offer
- `seasonal`: Icons.celebration
- `alert`: Icons.info_outline
- `announcement`: Icons.campaign
- `emergency`: Icons.emergency

---

## ClienteBottomNavigation

**Ubicación:** `lib/features/cliente/widgets/cliente_bottom_navigation.dart`

Barra de navegación inferior con 4 tabs: Inicio, Pedidos, Chats y Perfil.

### Uso

```dart
class _ClienteHomeViewState extends State<ClienteHomeView> {
  ClienteTab _currentTab = ClienteTab.home;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildCurrentTab(),
      bottomNavigationBar: ClienteBottomNavigation(
        currentTab: _currentTab,
        onTabChanged: (tab) {
          setState(() {
            _currentTab = tab;
          });
        },
        unreadChatsCount: 3, // Opcional
      ),
    );
  }

  Widget _buildCurrentTab() {
    switch (_currentTab) {
      case ClienteTab.home:
        return HomeContent();
      case ClienteTab.orders:
        return OrdersContent();
      case ClienteTab.chats:
        return ChatsContent();
      case ClienteTab.profile:
        return ProfileContent();
    }
  }
}
```

### Parámetros

- `currentTab` (required): Tab actualmente seleccionado
- `onTabChanged` (required): Callback cuando cambia el tab
- `unreadChatsCount` (optional): Badge con número de chats sin leer

### Enum ClienteTab

```dart
enum ClienteTab {
  home,     // Inicio
  orders,   // Pedidos
  chats,    // Chats (con badge opcional)
  profile,  // Perfil
}
```

---

## 🎨 Temas y Colores

Todos los widgets usan colores definidos en `AppTheme`:

```dart
AppTheme.primaryColor      // Azul TEKU principal
AppTheme.secondaryColor    // Verde éxito
AppTheme.successColor      // Verde éxito (alias)
AppTheme.accentColor       // Naranja acción
AppTheme.errorColor        // Rojo error
AppTheme.backgroundColor   // Gris claro fondo
AppTheme.surfaceColor      // Blanco superficie
AppTheme.textPrimary       // Gris oscuro texto
AppTheme.textSecondary     // Gris medio texto
```

---

## 📱 Ejemplo de Vista Completa

Ver `lib/features/cliente/presentation/cliente_home_view.dart` para un ejemplo completo de cómo combinar todos estos widgets.

```dart
SingleChildScrollView(
  child: Column(
    children: [
      ClientHeader(userName: userName),
      SearchBarWidget(hintText: '¿Qué servicio necesitas?'),
      EmergencyButton(onPressed: () {}),
      TrustIndicator(),
      CategoriesGrid(onCategoryTap: (category) {}),
      TechniciansCarousel(
        title: 'Recomendados',
        technicians: tecnicos,
      ),
      PromoBannersCarousel(banners: banners),
    ],
  ),
)
```

---

## 🔄 Próximos Pasos

1. **Conectar con Firestore:**
   - Cargar categorías desde `services` collection
   - Cargar técnicos desde `technicians` collection
   - Cargar banners desde `ads` collection
   
2. **Implementar navegación:**
   - Búsqueda de servicios
   - Perfil de técnico
   - Detalle de categoría
   
3. **Agregar funcionalidad:**
   - Favoritos
   - Historial de búsqueda
   - Filtros avanzados

---

**Última actualización:** Diciembre 2024
