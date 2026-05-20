# 📚 Guía de Buenas Prácticas Implementadas

## 🎯 Resumen de Mejoras para Producción

Este documento detalla todas las mejoras aplicadas al proyecto TEKU para asegurar código de producción con buenas prácticas y reutilización.

---

## 📁 Estructura de Archivos Creados

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart          ✅ Constantes centralizadas
│   ├── services/
│   │   ├── base_firestore_service.dart ✅ Servicio base reutilizable
│   │   └── logging_service.dart        ✅ Sistema de logs
│   ├── utils/
│   │   ├── error_handler.dart          ✅ Manejo de errores
│   │   └── validation_utils.dart       ✅ Validaciones reutilizables
│   └── widgets/
│       └── common_widgets.dart         ✅ Widgets reutilizables
└── features/
    └── tecnico/
        └── data/
            └── technician_firestore_service.dart ✅ Ejemplo de servicio
```

---

## 🔧 1. BaseFirestoreService (Patrón Repository)

### **¿Qué es?**
Servicio genérico base para operaciones CRUD en Firestore.

### **Beneficios:**
- ✅ Elimina código duplicado
- ✅ Manejo de errores consistente
- ✅ Fácil de extender para nuevas colecciones
- ✅ Soporte para streams, batch updates y transacciones

### **Cómo usarlo:**

```dart
// 1. Crear servicio específico extendiendo la clase base
class TechnicianFirestoreService extends BaseFirestoreService<TechnicianModel> {
  @override
  String get collectionName => 'technicians';

  @override
  TechnicianModel fromMap(Map<String, dynamic> map, String id) {
    return TechnicianModel.fromFirestore(map, id);
  }

  @override
  Map<String, dynamic> toMap(TechnicianModel model) {
    return model.toMap();
  }

  // Métodos específicos del dominio
  Future<List<TechnicianModel>> getBySpecialty(String specialty) {
    return getWhere(field: 'specialty', isEqualTo: specialty);
  }
}

// 2. Usar en tu código
final techService = TechnicianFirestoreService();

// Operaciones básicas (heredadas)
final tech = await techService.getById('tech123');
await techService.update('tech123', {'availabilityStatus': 'available'});
await techService.delete('tech123');

// Operaciones específicas
final plomeros = await techService.getBySpecialty('Plomería');
```

### **Métodos disponibles:**
- `getById(id)` - Obtener por ID
- `getAll()` - Obtener todos
- `getWhere()` - Filtrar por campo
- `create()` - Crear documento
- `update()` - Actualizar completo
- `updateFields()` - Actualizar parcial
- `delete()` - Eliminar
- `exists()` - Verificar existencia
- `watchById()` - Stream de un documento
- `watchAll()` - Stream de colección
- `batchUpdate()` - Actualización en lote
- `runTransaction()` - Transacciones

---

## 🛡️ 2. ErrorHandler (Manejo Centralizado de Errores)

### **¿Qué es?**
Utilidad para convertir excepciones técnicas en mensajes legibles.

### **Beneficios:**
- ✅ Mensajes consistentes en toda la app
- ✅ Soporte para Firebase Auth, Firestore y Appwrite
- ✅ SnackBars y diálogos predefinidos
- ✅ Logging automático

### **Cómo usarlo:**

```dart
// En cualquier try-catch
try {
  await authService.login(email, password);
} catch (e) {
  ErrorHandler.showErrorSnackBar(context, e);
  // O mensaje personalizado:
  ErrorHandler.showErrorSnackBar(
    context, 
    e, 
    customMessage: 'No se pudo iniciar sesión',
  );
}

// Mostrar éxito
ErrorHandler.showSuccessSnackBar(context, '¡Perfil actualizado!');

// Mostrar información
ErrorHandler.showInfoSnackBar(context, 'Recuerda completar tu perfil');

// Diálogo de error
ErrorHandler.showErrorDialog(
  context,
  error,
  title: 'Error de conexión',
);

// Solo obtener mensaje
final message = ErrorHandler.handleError(error);
```

### **Errores soportados:**
- Firebase Auth (email-already-in-use, wrong-password, etc.)
- Firestore (permission-denied, not-found, etc.)
- Appwrite (network, unauthorized, file-too-large, etc.)
- Genéricos con contexto

---

## ✅ 3. ValidationUtils (Validaciones Reutilizables)

### **¿Qué es?**
Conjunto de validadores para formularios.

### **Beneficios:**
- ✅ Elimina código duplicado en forms
- ✅ Validaciones consistentes
- ✅ Mensajes de error desde constantes
- ✅ Regex patterns predefinidos

### **Cómo usarlo:**

```dart
// En TextFormField
TextFormField(
  validator: ValidationUtils.validateEmail,
  // O con parámetros:
  validator: (value) => ValidationUtils.validatePassword(
    value,
    minLength: 8,
  ),
)

// Validadores disponibles:
- validateEmail(value)
- validatePhone(value)
- validateDni(value)
- validatePassword(value, {minLength})
- validateFullName(value)
- validateRequired(value, {fieldName})
- validatePrice(value, {min, max})
- validateInteger(value, {fieldName})
- validateDescription(value, {minLength, maxLength})

// Helpers booleanos:
if (ValidationUtils.isValidEmail(email)) {
  // proceder
}

bool isValid = ValidationUtils.isValidPhone(phone);
```

---

## 📊 4. LoggingService (Sistema de Logs)

### **¿Qué es?**
Sistema de logging con niveles y categorías.

### **Beneficios:**
- ✅ Debugging estructurado
- ✅ Solo activo en modo debug
- ✅ Logs por categoría (Auth, Firestore, Navigation, etc.)
- ✅ Medición de tiempos de ejecución

### **Cómo usarlo:**

```dart
// Logs básicos
LoggingService.debug('Iniciando proceso');
LoggingService.info('Usuario autenticado');
LoggingService.warning('Token próximo a expirar');
LoggingService.error('Error al guardar', error: e, stackTrace: st);

// Logs categorizados
LoggingService.logAuth('Login exitoso', userId: user.uid);
LoggingService.logFirestore('CREATE', 'technicians', docId: techId);
LoggingService.logNavigation('/home', arguments: {'userId': '123'});
LoggingService.logUserEvent('profile_completed');
LoggingService.logOnboarding('step_3_completed', userType: 'tecnico');

// Medir tiempo de operación
final result = await LoggingService.measureTime(
  'Cargar técnicos',
  () => techService.getAll(),
);

// Desde cualquier clase con extension
class MyWidget extends StatelessWidget {
  void doSomething() {
    logDebug('Acción ejecutada'); // Automáticamente usa nombre de clase
    logError('Falló', error: e);
  }
}

// Configuración
LoggingService.instance.enable();
LoggingService.instance.setMinLevel(LogLevel.warning);
```

### **Niveles de log:**
- 🐛 DEBUG - Información de desarrollo
- ℹ️ INFO - Eventos generales
- ⚠️ WARNING - Advertencias
- ❌ ERROR - Errores recuperables
- 🔥 CRITICAL - Errores críticos

---

## 🎨 5. CommonWidgets (Widgets Reutilizables)

### **¿Qué son?**
Componentes UI predefinidos con estilo consistente.

### **Beneficios:**
- ✅ UI consistente en toda la app
- ✅ Reduce código repetitivo
- ✅ Fácil de mantener y actualizar

### **Widgets disponibles:**

#### **PrimaryButton**
```dart
PrimaryButton(
  text: 'Guardar',
  onPressed: () => save(),
  isLoading: _isLoading,
  icon: Icons.save,
)
```

#### **SecondaryButton**
```dart
SecondaryButton(
  text: 'Cancelar',
  onPressed: () => Navigator.pop(context),
  icon: Icons.close,
)
```

#### **CustomTextField**
```dart
CustomTextField(
  label: 'Correo electrónico',
  hint: 'ejemplo@correo.com',
  controller: _emailController,
  validator: ValidationUtils.validateEmail,
  prefixIcon: Icons.email,
  keyboardType: TextInputType.emailAddress,
)
```

#### **CustomCard**
```dart
CustomCard(
  onTap: () => viewDetails(),
  child: Text('Contenido'),
)
```

#### **LoadingIndicator**
```dart
LoadingIndicator(message: 'Cargando técnicos...')
```

#### **EmptyState**
```dart
EmptyState(
  icon: Icons.person_off,
  title: 'No hay técnicos disponibles',
  subtitle: 'Intenta buscar en otro distrito',
  action: PrimaryButton(
    text: 'Buscar nuevamente',
    onPressed: () => search(),
  ),
)
```

#### **TextDivider**
```dart
TextDivider(text: 'O continúa con')
```

---

## 📦 6. AppConstants (Constantes Centralizadas)

### **¿Qué es?**
Clase con todas las constantes de la app.

### **Beneficios:**
- ✅ Single source of truth
- ✅ Fácil de actualizar valores
- ✅ Evita magic strings/numbers
- ✅ Constructor privado (no instanciable)

### **Constantes disponibles:**

```dart
// Roles
AppConstants.roleCliente
AppConstants.roleTecnico

// Estados
AppConstants.estadoPendiente
AppConstants.estadoActivo

// Validación
AppConstants.dniLength              // 8
AppConstants.phoneLength            // 9
AppConstants.minPasswordLength      // 6
AppConstants.maxServiceRadius       // 20

// Regex
AppConstants.emailPattern
AppConstants.phonePattern
AppConstants.dniPattern
AppConstants.pricePattern

// Mensajes
AppConstants.errFieldRequired
AppConstants.errInvalidEmail
AppConstants.errInvalidPhone
AppConstants.successProfileUpdated
AppConstants.successLocationSaved

// Métodos de pago
AppConstants.paymentMethods
AppConstants.paymentMethodNames

// Especialidades
AppConstants.specialties
```

---

## 🚀 Ejemplo de Implementación Completa

```dart
import 'package:teku/core/services/logging_service.dart';
import 'package:teku/core/utils/error_handler.dart';
import 'package:teku/core/utils/validation_utils.dart';
import 'package:teku/core/widgets/common_widgets.dart';
import 'package:teku/features/tecnico/data/technician_firestore_service.dart';

class UpdateProfileView extends StatefulWidget {
  @override
  State<UpdateProfileView> createState() => _UpdateProfileViewState();
}

class _UpdateProfileViewState extends State<UpdateProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _techService = TechnicianFirestoreService();
  bool _isLoading = false;

  Future<void> _updateProfile() async {
    // 1. Validar form usando ValidationUtils
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 2. Logging del evento
      LoggingService.logUserEvent('profile_update_started');

      // 3. Actualizar usando BaseFirestoreService
      await _techService.updateFields(
        'tech123',
        {
          'fullName': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
        },
      );

      // 4. Success feedback con ErrorHandler
      ErrorHandler.showSuccessSnackBar(
        context,
        AppConstants.successProfileUpdated,
      );

      // 5. Log de éxito
      LoggingService.logUserEvent('profile_updated');

      Navigator.pop(context);
    } catch (e, stackTrace) {
      // 6. Manejo de error centralizado
      LoggingService.error(
        'Error actualizando perfil',
        error: e,
        stackTrace: stackTrace,
      );
      ErrorHandler.showErrorSnackBar(context, e);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Actualizar Perfil')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 7. Widgets reutilizables
              CustomTextField(
                label: 'Nombre completo',
                controller: _nameController,
                validator: ValidationUtils.validateFullName,
                prefixIcon: Icons.person,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Teléfono',
                controller: _phoneController,
                validator: ValidationUtils.validatePhone,
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              const Spacer(),
              PrimaryButton(
                text: 'Guardar Cambios',
                onPressed: _updateProfile,
                isLoading: _isLoading,
                icon: Icons.save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
```

---

## ✨ Beneficios Globales

### **Mantenibilidad:**
- Código organizado y estructurado
- Fácil de entender para nuevos desarrolladores
- Cambios centralizados (ej: cambiar un mensaje de error)

### **Reutilización:**
- No repetir código (DRY principle)
- Componentes testables independientemente
- Fácil de escalar

### **Producción:**
- Manejo de errores robusto
- Logging para debugging
- Validaciones consistentes
- UI uniforme

### **Testing:**
- Servicios separados (fácil de mockear)
- Lógica aislada en utils
- Widgets independientes

---

## 📝 Próximos Pasos Recomendados

1. **Migrar servicios existentes** a BaseFirestoreService
2. **Reemplazar validadores** en forms con ValidationUtils
3. **Usar ErrorHandler** en todos los try-catch
4. **Reemplazar widgets** repetitivos con CommonWidgets
5. **Agregar logging** en operaciones críticas
6. **Extraer constantes** restantes a AppConstants

---

## 🔗 Referencias

- `lib/core/services/base_firestore_service.dart`
- `lib/core/utils/error_handler.dart`
- `lib/core/utils/validation_utils.dart`
- `lib/core/services/logging_service.dart`
- `lib/core/widgets/common_widgets.dart`
- `lib/core/constants/app_constants.dart`
- `lib/features/tecnico/data/technician_firestore_service.dart` (ejemplo)

---

**¡Todas estas mejoras hacen que el código sea más mantenible, reutilizable y listo para producción! 🚀**
