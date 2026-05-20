# Configuración de Firebase en TEKU

## ✅ Configuración Completada

La autenticación con Firebase y la conexión a Firestore Database han sido implementadas con una **estructura profesional y escalable**.

## 🏗️ Arquitectura de Base de Datos

### Estructura de Colecciones

```
users/              → Información base de todos los usuarios
technicians/        → Perfiles de técnicos con datos profesionales
clients/            → Perfiles de clientes
services/           → Servicios ofrecidos por técnicos
requests/           → Solicitudes de servicio de clientes
escrow_payments/    → Sistema de pagos en garantía
reviews/            → Calificaciones y reseñas
notifications/      → Notificaciones del sistema
chats/              → Conversaciones entre usuarios
  └─ messages/      → Mensajes dentro de chats
ads/                → Anuncios promocionales de técnicos
admin/              → Configuración administrativa
```

## 📋 Características Implementadas

### 1. Firebase Authentication
- ✅ Registro de usuarios (email/contraseña)
- ✅ Roles flexibles: `client`, `technician`, `both`
- ✅ Inicio de sesión con actualización de lastLogin
- ✅ Cierre de sesión
- ✅ Recuperación de contraseña
- ✅ Gestión de estado de autenticación

### 2. Cloud Firestore Database
- ✅ Estructura de base de datos profesional y escalable
- ✅ Separación de concerns (users, technicians, clients)
- ✅ Sistema de referencias para relacionar documentos
- ✅ Campos calculados (trustScore, ratings, earnings)
- ✅ Creación automática de documentos al registrarse

### 3. State Management
- ✅ Provider implementado para gestión de estado
- ✅ AuthProvider con manejo de errores en español
- ✅ Código reutilizable y modular

## 📁 Estructura de Datos

### users/{uid}
```dart
{
  uid: "abc123",
  role: "technician" | "client" | "both",
  fullName: "Juan Pérez",
  phone: "+51987654321",
  email: "juan@email.com",
  photoURL: "https://...",
  createdAt: Timestamp,
  lastLogin: Timestamp,
  status: "active" | "suspended",
  trustScore: 87, // calculado (NO editable)
}
```

### technicians/{uid}
```dart
{
  userRef: "users/abc123",
  specialty: "electricidad",
  yearsExperience: 8,
  description: "Instalaciones eléctricas y emergencias",
  profileCompleted: false, // ⭐ NUEVO: Control de onboarding
  verification: {
    dniVerified: false,
    dniNumberHash: "hash_sha256",
    dniFrontPhoto: "url", // ⭐ NUEVO
    dniBackPhoto: "url",  // ⭐ NUEVO
    selfiePhoto: "url",   // ⭐ NUEVO
    criminalRecord: "clean" | "pending" | "failed",
    verifiedAt: Timestamp
  },
  serviceArea: { // ⭐ NUEVO
    baseDistrict: "San Isidro",
    maxRadius: 15.0, // km
    serviceDistricts: ["San Isidro", "Miraflores", "San Borja"]
  },
  pricing: { // ⭐ NUEVO
    hourlyRate: 50.00,
    emergencyMultiplier: 1.5,
    minimumCharge: 30.00,
    visitFee: 20.00
  },
  payment: { // ⭐ NUEVO
    yapeNumber: "+51987654321",
    plinNumber: "+51987654321",
    bankAccount: "19123456789012",
    bankName: "BCP"
  },
  availability: { // ⭐ NUEVO
    monday: {available: true, start: "08:00", end: "18:00"},
    tuesday: {available: true, start: "08:00", end: "18:00"},
    // ... otros días
  },
  badges: ["dni_verificado", "antecedentes_limpios", "top_rated"],
  portfolio: ["url1", "url2"], // ⭐ Simplificado a URLs
  rating: {
    average: 4.8,
    totalReviews: 124
  },
  availabilityStatus: "available" | "busy" | "offline",
  location: GeoPoint(-12.04, -77.03),
  earnings: {
    today: 120.00,
    week: 780.00,
    month: 2400.00
  },
  createdAt: Timestamp,
  updatedAt: Timestamp
}
```

### clients/{uid}
```dart
{
  userRef: "users/abc123",
  addresses: [],
  favoritesTechnicians: [],
  paymentMethods: [],
  profileCompleted: false, // ⭐ NUEVO: Control de onboarding
  totalRequests: 0,
  createdAt: Timestamp,
  updatedAt: Timestamp
}
```

## 🚀 Cómo Usar

### Registro de Usuario
```dart
final authProvider = Provider.of<AuthProvider>(context, listen: false);

await authProvider.signUp(
  email: 'usuario@example.com',
  password: 'contraseña123',
  nombre: 'Juan Pérez',
  telefono: '3001234567',
  rol: 'cliente', // o 'tecnico'
);
```

### Inicio de Sesión
```dart
final authProvider = Provider.of<AuthProvider>(context, listen: false);

await authProvider.signIn(
  email: 'usuario@example.com',
  password: 'contraseña123',
);
```

### Cerrar Sesión
```dart
final authProvider = Provider.of<AuthProvider>(context, listen: false);
await authProvider.signOut();
```

### Verificar Estado de Autenticación
```dart
final authProvider = Provider.of<AuthProvider>(context);

if (authProvider.isAuthenticated) {
  // Usuario está autenticado
  String? rol = authProvider.userRole; // 'cliente' o 'tecnico'
  String? nombre = authProvider.userData?['nombre'];
}
```

## ⚙️ Configuración en Firebase Console

### 1. Activar Authentication
1. Ve a Firebase Console: https://console.firebase.google.com
2. Selecciona el proyecto "teku-8ec02"
3. Ve a "Authentication" > "Sign-in method"
4. Habilita "Email/Password"

### 2. Configurar Firestore Database
1. Ve a "Firestore Database"
2. Crear base de datos en modo **producción** (o prueba si prefieres)
3. Selecciona la ubicación más cercana (por ejemplo: southamerica-east1)

### 3. Reglas de Seguridad de Firestore (Básicas)

**⚠️ IMPORTANTE: Todos los nombres de colecciones están en INGLÉS**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Usuarios pueden leer y escribir sus propios documentos
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Técnicos (INGLÉS: technicians)
    match /technicians/{technicianId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == technicianId;
    }
    
    // Clientes (INGLÉS: clients)
    match /clients/{clientId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == clientId;
    }
    
    // Servicios (INGLÉS: services)
    match /services/{serviceId} {
      allow read, write: if request.auth != null;
    }
    
    // Otras colecciones...
  }
}
```

### 4. Configurar Storage (Opcional)
Si vas a usar Firebase Storage para imágenes:
1. Ve a "Storage"
2. Comenzar
3. Usar reglas en modo de prueba o configurar reglas personalizadas

## 🔒 Seguridad

### Mensajes de Error en Español
El sistema traduce automáticamente los errores de Firebase:
- `email-already-in-use` → "Este correo ya está registrado"
- `weak-password` → "La contraseña es muy débil"
- `user-not-found` → "Usuario no encontrado"
- `wrong-password` → "Contraseña incorrecta"
- Y más...

## 📱 Próximos Pasos

1. **Configurar reglas de seguridad** en Firebase Console
2. **Activar Authentication** en Firebase Console
3. **Crear base de datos Firestore** en Firebase Console
4. **Implementar navegación condicional** según estado de auth
5. **Agregar recuperación de contraseña** (UI ya preparada)
6. **Configurar Firebase Analytics** (opcional)
7. **Configurar Firebase Crashlytics** (opcional)

## 🐛 Troubleshooting

### Error: "No Firebase App '[DEFAULT]' has been created"
- Verifica que `FirebaseConfig.initialize()` se llame en `main.dart`
- Asegúrate de que `google-services.json` esté en `android/app/`

### Error: "User not found" al iniciar sesión
- Verifica que el usuario esté registrado en Firebase Console
- Revisa que el email sea correcto

### Error: "Permission denied" al escribir en Firestore
- Configura las reglas de seguridad en Firebase Console
- Verifica que el usuario esté autenticado

## 📚 Recursos

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev)
- [Provider Package](https://pub.dev/packages/provider)
