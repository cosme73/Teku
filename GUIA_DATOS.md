# 📚 Guía de Recuperación y Escritura de Datos

## 🏗️ Arquitectura de Datos en TEKU

```
┌─────────────────┐
│   PRESENTACIÓN  │  (Views + ViewModels)
│   (UI Layer)    │
└────────┬────────┘
         │
         ↓
┌─────────────────┐
│   REPOSITORIO   │  ← AQUÍ van lectura/escritura
│   (Data Layer)  │
└────────┬────────┘
         │
         ↓
┌─────────────────┐
│    FIREBASE     │
│ (Firestore/Auth)│
└─────────────────┘
```

---

## 📂 Dónde va cada cosa

### 1. **Repositorios** → `features/[modulo]/data/`

Ejemplos creados:
- ✅ `auth/data/auth_repository.dart` - Login, registro, usuario
- ✅ `tecnico/data/tecnico_repository.dart` - Perfiles de técnicos
- ✅ `servicios/data/servicio_repository.dart` - Solicitudes
- ✅ `core/firebase/storage_repository.dart` - Archivos multimedia

### 2. **ViewModels/Notifiers** → `features/[modulo]/presentation/`

Usan los repositorios y manejan el estado de la UI.

---

## 🔥 Cómo Usar los Repositorios

### Ejemplo 1: Login (Lectura + Escritura)

```dart
// En tu LoginView
class LoginView extends StatelessWidget {
  final authRepo = AuthRepository();

  void _login() async {
    try {
      // ESCRITURA + LECTURA
      final user = await authRepo.login(
        email: emailController.text,
        password: passwordController.text,
      );
      
      // Navegar según el rol
      if (user.rol == 'tecnico') {
        Navigator.pushNamed(context, '/tecnico/home');
      } else {
        Navigator.pushNamed(context, '/cliente/home');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
}
```

### Ejemplo 2: Buscar Técnicos (Lectura)

```dart
// En BuscadorView
class BuscadorView extends StatelessWidget {
  final tecnicoRepo = TecnicoRepository();

  void _buscarElectricistas() async {
    // LECTURA de Firestore
    final tecnicos = await tecnicoRepo.getTecnicosByEspecialidad(
      'Electricista',
    );
    
    // Mostrar en lista
    setState(() {
      _tecnicosEncontrados = tecnicos;
    });
  }
}
```

### Ejemplo 3: Crear Servicio (Escritura)

```dart
// En SolicitudView
class SolicitudView extends StatelessWidget {
  final servicioRepo = ServicioRepository();

  void _crearSolicitud() async {
    final servicio = ServicioModel(
      id: '',  // Firestore lo genera
      clienteId: currentUser.uid,
      titulo: 'Reparación de tomacorriente',
      descripcion: descripcionController.text,
      evidenciasFotos: _fotosSubidas,
      estado: 'pendiente',
      fechaSolicitud: DateTime.now(),
      ubicacion: GeoPoint(lat, lng),
      direccion: direccionController.text,
    );

    // ESCRITURA a Firestore
    final servicioId = await servicioRepo.createServicio(servicio);
    
    print('Servicio creado: $servicioId');
    Navigator.pop(context);
  }
}
```

### Ejemplo 4: Escuchar cambios en Tiempo Real (Stream)

```dart
// En TecnicoHomeView
class TecnicoHomeView extends StatelessWidget {
  final servicioRepo = ServicioRepository();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ServicioModel>>(
      // LECTURA en tiempo real
      stream: servicioRepo.getServiciosTecnico(currentUser.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CircularProgressIndicator();
        }
        
        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }
        
        final servicios = snapshot.data ?? [];
        
        return ListView.builder(
          itemCount: servicios.length,
          itemBuilder: (context, index) {
            final servicio = servicios[index];
            return ListTile(
              title: Text(servicio.titulo),
              subtitle: Text(servicio.estado),
            );
          },
        );
      },
    );
  }
}
```

### Ejemplo 5: Subir Imágenes (Storage)

```dart
// En PerfilView
class PerfilView extends StatelessWidget {
  final storageRepo = StorageRepository();
  final authRepo = AuthRepository();

  void _subirFotoPerfil() async {
    // 1. Seleccionar imagen
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image == null) return;
    
    try {
      // 2. SUBIR a Firebase Storage
      final fotoUrl = await storageRepo.uploadFotoPerfil(
        userId: currentUser.uid,
        file: File(image.path),
      );
      
      // 3. ACTUALIZAR Firestore
      await authRepo.updateUserProfile(
        userId: currentUser.uid,
        fotoPerfil: fotoUrl,
      );
      
      print('Foto actualizada!');
    } catch (e) {
      print('Error: $e');
    }
  }
}
```

---

## 🎯 Patrón Recomendado con Riverpod

### 1. Definir provider del repositorio

```dart
// lib/features/auth/data/auth_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  final uid = authRepo.currentUser?.uid;
  
  if (uid == null) return Stream.value(null);
  
  return authRepo.getUserDataStream(uid);
});
```

### 2. Usar en la UI

```dart
class PerfilView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userData = ref.watch(currentUserProvider);
    
    return userData.when(
      data: (user) {
        if (user == null) return Text('No autenticado');
        return Text('Hola, ${user.nombre}');
      },
      loading: () => CircularProgressIndicator(),
      error: (err, stack) => Text('Error: $err'),
    );
  }
}
```

---

## 📋 Resumen de Operaciones

### LECTURA (Consultas)

| Operación | Método | Ejemplo |
|-----------|--------|---------|
| Obtener 1 documento | `get()` | `getTecnicoById()` |
| Obtener lista | `where().get()` | `getTecnicosByEspecialidad()` |
| Stream tiempo real | `snapshots()` | `getServiciosTecnico()` |
| Ordenar | `orderBy()` | `.orderBy('calificacion')` |
| Limitar | `limit(10)` | `.limit(10)` |

### ESCRITURA (Modificaciones)

| Operación | Método | Ejemplo |
|-----------|--------|---------|
| Crear | `add()` o `set()` | `createServicio()` |
| Actualizar | `update()` | `updateTecnico()` |
| Eliminar | `delete()` | `deleteFileByUrl()` |
| Array add | `arrayUnion()` | `addFotoPortafolio()` |
| Array remove | `arrayRemove()` | `removeFotoPortafolio()` |

---

## ✅ Ventajas de este Patrón

1. **Separación de responsabilidades**: UI no conoce Firebase
2. **Reusabilidad**: Un repositorio sirve para múltiples vistas
3. **Testeable**: Fácil hacer mocks de repositorios
4. **Mantenible**: Cambios en Firebase solo afectan repositorios
5. **Type-safe**: Los modelos aseguran tipos correctos

---

**Archivos creados:**
- [auth_repository.dart](lib/features/auth/data/auth_repository.dart)
- [tecnico_repository.dart](lib/features/tecnico/data/tecnico_repository.dart)
- [servicio_repository.dart](lib/features/servicios/data/servicio_repository.dart)
- [storage_repository.dart](lib/core/firebase/storage_repository.dart)

¡Ahora tienes TODO el sistema de datos listo! 🚀
