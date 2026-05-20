# 🚀 Próximos Pasos - TEKU MVP

## ✅ Completado

- [x] Estructura de carpetas modular
- [x] Configuración de router básico
- [x] Tema de la aplicación
- [x] Modelos de datos (User, Técnico, Servicio, Pago, Calificación)
- [x] Widgets compartidos básicos
- [x] Documentación de arquitectura

---

## 📋 Fase 1: Configuración Firebase (URGENTE)

### 1.1 Configurar Firebase Project
```bash
# 1. Crear proyecto en console.firebase.google.com
# 2. Activar servicios:
#    - Authentication (Email/Password)
#    - Cloud Firestore
#    - Storage
#    - Analytics (opcional)

# 3. Instalar FlutterFire CLI
dart pub global activate flutterfire_cli

# 4. Configurar Firebase en el proyecto
flutterfire configure
```

### 1.2 Actualizar pubspec.yaml
```yaml
dependencies:
  # Firebase
  firebase_core: ^2.24.2
  firebase_auth: ^4.16.0
  cloud_firestore: ^4.14.0
  firebase_storage: ^11.6.0
  
  # Estado (elige uno)
  flutter_riverpod: ^2.4.9  # Recomendado
  # provider: ^6.1.1
  
  # UI
  cached_network_image: ^3.3.1
  shimmer: ^3.0.0
```

### 1.3 Configurar Security Rules
Ver archivo: `firestore.rules` (crear en raíz)

---

## 📋 Fase 2: Autenticación

### 2.1 Implementar vistas
- [ ] `LoginView` - Inicio de sesión
- [ ] `RegisterView` - Registro
- [ ] `RoleSelectionView` - Selección técnico/cliente

### 2.2 Crear repositorio
- [ ] `auth_repository.dart` - Lógica Firebase Auth
- [ ] Gestión de sesión persistente

### 2.3 Navegación condicional
- [ ] Detectar usuario logueado en `main.dart`
- [ ] Redirigir según rol

---

## 📋 Fase 3: Perfil Técnico (MVP Core)

### 3.1 Perfil Digital Verificado
- [ ] Formulario de registro extendido
- [ ] Upload de foto de perfil (Firebase Storage)
- [ ] Selección de especialidad
- [ ] Años de experiencia
- [ ] Descripción breve

### 3.2 Portafolio (Antes/Después)
- [ ] ImagePicker para fotos
- [ ] Grid de imágenes
- [ ] Upload a Storage
- [ ] URLs en Firestore

### 3.3 Insignias de Verificación
- [ ] UI para mostrar DNI verificado
- [ ] UI para antecedentes limpios
- [ ] (Backend futuro: verificación real)

---

## 📋 Fase 4: Dashboard Técnico

### 4.1 Home
- [ ] `TecnicoHomeView`
- [ ] Lista de servicios activos
- [ ] Notificaciones básicas

### 4.2 Agenda "Un Toque"
- [ ] Calendario simplificado
- [ ] Toggle Disponible/Ocupado
- [ ] Bloqueo automático al aceptar trabajo

### 4.3 Cotizador Rápido
- [ ] Plantillas de items por especialidad
- [ ] Generación de PDF (paquete `pdf`)
- [ ] Compartir por share_plus

### 4.4 Tablero de Ganancias
- [ ] Consultar collection `pagos/`
- [ ] Gráfico con fl_chart
- [ ] Totales diarios/semanales

---

## 📋 Fase 5: Dashboard Cliente

### 5.1 Home Cliente
- [ ] `ClienteHomeView`
- [ ] Servicios activos
- [ ] Historial

### 5.2 Buscador de Urgencias
- [ ] Pedir permisos de ubicación (geolocator)
- [ ] Query Firestore con geohash (geoflutterfire)
- [ ] Mapa con google_maps_flutter
- [ ] Lista ordenada por distancia

### 5.3 Solicitud con Evidencia
- [ ] ImagePicker (fotos)
- [ ] image_picker (video 15s)
- [ ] record (notas de voz, opcional)
- [ ] Upload a Storage

### 5.4 Calificación 360°
- [ ] Vista con 3 criterios (estrellas)
- [ ] Campo de comentario
- [ ] Guardar en Firestore
- [ ] Actualizar promedio del técnico

---

## 📋 Fase 6: Servicios y Chat

### 6.1 Flujo de Servicio
- [ ] Cliente crea solicitud → Firestore
- [ ] Técnicos cercanos reciben notificación
- [ ] Técnico acepta → estado cambia
- [ ] Cliente marca completado

### 6.2 Chat In-App
- [ ] Stream de mensajes (Firestore)
- [ ] Envío de texto
- [ ] (Opcional: Imágenes)
- [ ] Filtro de palabras ofensivas

---

## 📋 Fase 7: Pagos (Simulado)

### 7.1 Sistema Escrow Básico
- [ ] Cliente "paga" (simulado, botón)
- [ ] Estado: `retenido`
- [ ] Cliente marca completado → `liberado`
- [ ] Historial en dashboard

### 7.2 Deep Linking (Yape/Plin)
```dart
// Ejemplo:
final yapeUrl = 'yape://payment?number=999888777&amount=50';
launchUrl(Uri.parse(yapeUrl));
```

### 7.3 Integración Real (Futuro)
- [ ] Culqi (Perú)
- [ ] Mercado Pago
- [ ] Webhooks con Firebase Functions

---

## 🔐 Seguridad (CRÍTICO)

### Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Solo usuarios autenticados
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Técnicos: lectura pública, escritura propia
    match /tecnicos/{tecnicoId} {
      allow read: if true;  // Público para búsqueda
      allow write: if request.auth != null && 
                      request.auth.uid == resource.data.userId;
    }
    
    // Servicios: solo cliente y técnico asignado
    match /servicios/{servicioId} {
      allow read: if request.auth != null &&
                     (request.auth.uid == resource.data.clienteId ||
                      request.auth.uid == resource.data.tecnicoId);
      allow create: if request.auth != null;
      allow update: if request.auth != null &&
                       (request.auth.uid == resource.data.clienteId ||
                        request.auth.uid == resource.data.tecnicoId);
    }
    
    // Pagos: solo involucrados
    match /pagos/{pagoId} {
      allow read: if request.auth != null &&
                     (request.auth.uid == resource.data.clienteId ||
                      request.auth.uid == resource.data.tecnicoId);
      allow write: if false;  // Solo backend/functions
    }
  }
}
```

---

## 📱 Testing

### Crear usuarios de prueba
```
Técnico 1:
- Email: tecnico1@test.com
- Password: Test1234
- Especialidad: Electricista

Cliente 1:
- Email: cliente1@test.com
- Password: Test1234
```

### Flujo a testear
1. Registro técnico → Crear perfil
2. Registro cliente
3. Cliente busca técnico cercano
4. Cliente crea solicitud
5. Técnico acepta
6. Chat básico
7. Cliente marca completado
8. Cliente califica

---

## 🚀 Deployment

### Android
```bash
flutter build apk --release
# APK en: build/app/outputs/flutter-apk/app-release.apk
```

### iOS (requiere Mac)
```bash
flutter build ios --release
```

---

## 📊 Métricas de Éxito (MVP)

- [ ] 10 técnicos registrados
- [ ] 20 clientes registrados
- [ ] 50 servicios completados
- [ ] Promedio de calificación > 4.0
- [ ] Tiempo de respuesta < 5 min

---

**Prioridad**: Fase 1 (Firebase) → Fase 2 (Auth) → Fase 3 (Perfil Técnico) → Fase 5.2 (Buscador)

¡Éxito con TEKU! 🔧⚡
