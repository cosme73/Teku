# 🔧 TEKU - Plataforma de Servicios Técnicos

## 📁 Estructura del Proyecto

Este proyecto sigue una arquitectura modular basada en **features**, ideal para un MVP escalable con Firebase.

### 🎯 Principios de Arquitectura

- **Separación por rol**: Features específicas para técnicos y clientes
- **Features compartidas**: Código reutilizable (auth, perfil, chat, etc.)
- **Clean Architecture**: Separación de presentación y datos
- **Firebase directo**: Sin backend intermedio (ideal para MVP)

---

## 📂 Estructura de Carpetas

```
lib/
 ├── core/                      # Funcionalidades transversales
 │   ├── router/                # Navegación de la app
 │   ├── firebase/              # Configuración Firebase
 │   ├── theme/                 # Temas y estilos
 │   ├── widgets/               # Widgets reutilizables
 │   ├── constants/             # Constantes globales
 │   └── utils/                 # Utilidades
 │
 ├── features/                  # Módulos funcionales
 │   ├── auth/                  # Autenticación (compartido)
 │   ├── perfil/                # Perfil de usuario (compartido)
 │   ├── servicios/             # Gestión de servicios (compartido)
 │   ├── pagos/                 # Pagos y billetera (compartido)
 │   ├── chat/                  # Chat in-app (compartido)
 │   │
 │   ├── tecnico/               # Módulo SOLO para técnicos
 │   │   ├── presentation/
 │   │   │   ├── home/          # Dashboard del técnico
 │   │   │   ├── agenda/        # Gestor de citas
 │   │   │   ├── cotizaciones/  # Generador de presupuestos
 │   │   │   └── ganancias/     # Tablero financiero
 │   │   └── data/              # Modelos y repositorios
 │   │
 │   └── cliente/               # Módulo SOLO para clientes
 │       ├── presentation/
 │       │   ├── home/          # Dashboard del cliente
 │       │   ├── buscador/      # Búsqueda de técnicos
 │       │   ├── solicitud/     # Solicitud de servicio
 │       │   └── calificacion/  # Sistema de calificación
 │       └── data/              # Modelos y repositorios
 │
 └── main.dart                  # Punto de entrada
```

---

## 🚀 Features Principales

### MÓDULO TÉCNICO

1. **Perfil Digital Verificado** - CV autogenerado con portafolio
2. **Gestor de Citas "Un Toque"** - Agenda simplificada
3. **Cotizador Rápido** - Presupuestos en PDF
4. **Billetera Digital** - Integración Yape/Plin
5. **Tablero de Ganancias** - Visualización de ingresos

### MÓDULO CLIENTE

1. **Buscador de Urgencias** - Geolocalización de técnicos
2. **Solicitud con Evidencia** - Fotos/videos del problema
3. **Sistema Escrow** - Pago seguro retenido
4. **Chat In-App** - Comunicación segura
5. **Calificación 360°** - Puntualidad, limpieza, calidad

---

## 🔥 Configuración Firebase

### Collections Principales

```
users/                     # Usuarios base (técnicos + clientes)
tecnicos/                  # Datos específicos de técnicos
servicios/                 # Solicitudes de servicio
pagos/                     # Transacciones (escrow)
calificaciones/            # Sistema de reputación
chats/                     # Conversaciones
  └── mensajes/            # Mensajes de chat
cotizaciones/              # Presupuestos generados
```

### Storage

```
perfil_fotos/              # Fotos de perfil
portafolio/                # Imágenes antes/después
evidencias/                # Fotos/videos de problemas
cotizaciones_pdf/          # PDFs generados
```

---

## 📱 Navegación

La navegación está centralizada en `core/router/app_router.dart`

- **Rutas de autenticación**: `/login`, `/register`
- **Rutas técnico**: `/tecnico/home`, `/tecnico/agenda`, etc.
- **Rutas cliente**: `/cliente/home`, `/cliente/buscador`, etc.
- **Rutas compartidas**: `/perfil`, `/chat`, etc.

---

## 🛠️ Próximos Pasos

1. ✅ Estructura de carpetas creada
2. ⏳ Implementar autenticación con Firebase Auth
3. ⏳ Crear vistas básicas de técnico y cliente
4. ⏳ Integrar Firestore para datos en tiempo real
5. ⏳ Configurar Firebase Storage para multimedia
6. ⏳ Implementar geolocalización con geoflutterfire
7. ⏳ Integrar pasarelas de pago (Yape/Plin)

---

## 📦 Dependencias Recomendadas

```yaml
dependencies:
  # Firebase
  firebase_core: ^latest
  firebase_auth: ^latest
  cloud_firestore: ^latest
  firebase_storage: ^latest
  
  # Estado
  flutter_riverpod: ^latest  # o provider
  
  # Navegación
  go_router: ^latest  # (opcional, mejorar AppRouter)
  
  # Ubicación
  geolocator: ^latest
  google_maps_flutter: ^latest
  
  # Multimedia
  image_picker: ^latest
  video_player: ^latest
  
  # Generación PDF
  pdf: ^latest
  printing: ^latest
  
  # Deep linking (Yape/Plin)
  url_launcher: ^latest
```

---

## 💡 Notas Importantes

- **MVP sin backend**: Toda la lógica va en Firebase Functions (opcional) o en el cliente
- **Seguridad**: Configurar Firestore Security Rules desde el inicio
- **Escalabilidad**: Esta estructura permite agregar backend después sin refactorizar
- **Testing**: Cada feature debe tener su carpeta `test/` correspondiente

---

Creado para **TEKU** - Conectando técnicos con clientes de forma segura 🔧⚡
