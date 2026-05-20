# Guía de Uso de Modelos en TEKU

## 🎯 ¿Por qué usar Modelos?

Los modelos transforman datos dinámicos de Firestore en **objetos tipados y seguros**.

### ❌ SIN Modelos (Código Frágil)
```dart
// Propenso a errores
final data = await authService.getUserData(uid);
String name = data?['fullName']; // ¿Y si no existe?
int score = data?['trustScore']; // ¿Y si es double?

// Error de runtime si el campo no existe
if (data?['role'] == 'tecnician') { // Typo no detectado!
  // ...
}
```

### ✅ CON Modelos (Código Robusto)
```dart
// Type-safe y seguro
final UserModel? user = await authService.getUserModel(uid);
if (user != null) {
  String name = user.fullName; // Garantizado
  int score = user.trustScore; // Tipo correcto
  
  // Auto-completado del IDE
  if (user.isTechnician) {
    // El IDE sugiere: isClient, isActive, etc.
  }
}
```

## 📦 Modelos Disponibles

### 1. UserModel (users/)
Datos base de todos los usuarios:
```dart
final user = await authService.getUserModel(uid);
print(user.fullName);
print(user.email);
print(user.trustScore);
print(user.isActive);
print(user.isTechnician);
```

### 2. TechnicianModel (technicians/)
Perfil profesional de técnicos:
```dart
final technician = await authService.getTechnicianModel(uid);
print(technician.specialty);
print(technician.isVerified);
print(technician.ratingAverage);
print(technician.totalReviews);
print(technician.earnings.today);
```

### 3. ClientModel (clients/)
Perfil de clientes:
```dart
final client = await authService.getClientModel(uid);
print(client.hasAddresses);
print(client.totalRequests);
print(client.favoritesTechnicians);
```

## 🔧 Ejemplos de Uso

### Ejemplo 1: Mostrar perfil de usuario
```dart
class ProfileScreen extends StatelessWidget {
  final String userId;

  Future<Widget> _buildProfile() async {
    final user = await authService.getUserModel(userId);
    if (user == null) return Text('Usuario no encontrado');

    return Column(
      children: [
        Text(user.fullName),
        Text(user.email),
        Text('Trust Score: ${user.trustScore}'),
        if (user.isTechnician) TechnicianBadge(),
      ],
    );
  }
}
```

### Ejemplo 2: Actualizar datos del técnico
```dart
Future<void> updateAvailability(String uid, bool available) async {
  // Obtener modelo actual
  final technician = await authService.getTechnicianModel(uid);
  if (technician == null) return;

  // Usar copyWith para actualizar (inmutable)
  final updated = technician.copyWith(
    availabilityStatus: available ? 'available' : 'offline',
  );

  // Guardar cambios
  await authService.updateTechnicianModel(updated);
}
```

### Ejemplo 3: Verificar técnico
```dart
Future<void> showTechnicianCard(String uid) async {
  final user = await authService.getUserModel(uid);
  final technician = await authService.getTechnicianModel(uid);

  if (user == null || technician == null) return;

  return Card(
    child: Column(
      children: [
        Text(user.fullName),
        Text(technician.specialty),
        
        // Badges
        if (technician.isVerified)
          Icon(Icons.verified, color: Colors.blue),
        
        // Rating
        Row([
          Icon(Icons.star, color: Colors.amber),
          Text('${technician.ratingAverage} (${technician.totalReviews})'),
        ]),
        
        // Status
        if (technician.isAvailable)
          Chip(label: Text('Disponible')),
      ],
    ),
  );
}
```

### Ejemplo 4: Provider con modelos
```dart
class ProfileProvider extends ChangeNotifier {
  UserModel? _user;
  TechnicianModel? _technician;

  UserModel? get user => _user;
  TechnicianModel? get technician => _technician;

  Future<void> loadProfile(String uid) async {
    _user = await authService.getUserModel(uid);
    
    if (_user?.isTechnician ?? false) {
      _technician = await authService.getTechnicianModel(uid);
    }
    
    notifyListeners();
  }

  Future<void> updateName(String newName) async {
    if (_user == null) return;

    final updated = _user!.copyWith(fullName: newName);
    await authService.updateUserModel(updated);
    
    _user = updated;
    notifyListeners();
  }
}
```

### Ejemplo 5: Listado de técnicos
```dart
Future<List<TechnicianModel>> searchTechnicians(String specialty) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('technicians')
      .where('specialty', isEqualTo: specialty)
      .where('availabilityStatus', isEqualTo: 'available')
      .get();

  // Convertir documentos a modelos
  return snapshot.docs
      .map((doc) => TechnicianModel.fromFirestore(doc))
      .toList();
}
```

## 🎨 Ventajas de los Modelos

### 1. Type Safety
```dart
// ✅ El compilador detecta el error
user.fullNme; // Error: no existe fullNme
user.fullName; // Correcto
```

### 2. Auto-completado
```dart
technician. // El IDE muestra todas las propiedades
```

### 3. Helpers incorporados
```dart
if (user.isActive) { ... }
if (user.isTechnician) { ... }
if (technician.isVerified) { ... }
if (technician.isAvailable) { ... }
```

### 4. Inmutabilidad con copyWith
```dart
// Crear nueva instancia con cambios
final updated = user.copyWith(
  fullName: 'Nuevo Nombre',
  trustScore: 95,
);
// user original sin cambios
```

### 5. Serialización automática
```dart
// Firestore → Modelo
final user = UserModel.fromFirestore(doc);

// Modelo → Map para Firestore
await firestore.collection('users').doc(uid).set(user.toMap());
```

## 🚀 Mejores Prácticas

### 1. Siempre validar null
```dart
final user = await authService.getUserModel(uid);
if (user != null) {
  // Usar user de forma segura
}
```

### 2. Usar copyWith para updates
```dart
// ❌ NO hacer esto
user.fullName = 'Nuevo'; // Error: es final

// ✅ Hacer esto
final updated = user.copyWith(fullName: 'Nuevo');
```

### 3. Cachear modelos en Providers
```dart
class UserProvider extends ChangeNotifier {
  UserModel? _cachedUser;
  
  Future<UserModel?> getUser(String uid) async {
    if (_cachedUser?.uid == uid) {
      return _cachedUser; // Usar cache
    }
    
    _cachedUser = await authService.getUserModel(uid);
    return _cachedUser;
  }
}
```

### 4. Usar modelos en widgets
```dart
class UserCard extends StatelessWidget {
  final UserModel user; // Recibir modelo, no Map

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Text(user.fullName), // Acceso directo
    );
  }
}
```

## 📚 Resumen

| Aspecto | Sin Modelos | Con Modelos |
|---------|------------|-------------|
| Type Safety | ❌ Runtime errors | ✅ Compile-time checks |
| Auto-completado | ❌ No disponible | ✅ IDE ayuda |
| Mantenimiento | ❌ Difícil | ✅ Fácil |
| Refactoring | ❌ Propenso a errores | ✅ Seguro |
| Testing | ❌ Complejo | ✅ Simple |
| Performance | ⚠️ Similar | ✅ Similar + cache |

**Conclusión:** Los modelos son ESENCIALES para código profesional y escalable.
