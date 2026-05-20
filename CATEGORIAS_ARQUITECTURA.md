# 🏗️ Arquitectura de Categorías y Especialidades

## 📋 Problema Resuelto

### ❌ Problema Anterior
- **Categorías hardcoded** en código (no se pueden agregar sin recompilar)
- **Una sola especialidad por técnico** (`specialty: String`)
- **No hay relación** entre categorías de servicio y especialidades de técnicos
- **Búsqueda limitada** (solo por especialidad exacta)

### ✅ Solución Implementada
- **Categorías dinámicas** en Firestore (se pueden agregar desde admin panel)
- **Múltiples especialidades por técnico** (`specialties: List<String>`)
- **Mapeo categoría → especialidades** (una categoría puede incluir varias especialidades)
- **Búsqueda inteligente** (busca por todas las especialidades relacionadas)

---

## 🗂️ Estructura de Datos

### 1. Colección `categories` (Firestore)

```javascript
categories/{categoryId}
{
  "name": "Luz y Electricidad",
  "description": "Instalaciones eléctricas, reparaciones y mantenimiento",
  "iconName": "electrical_services", // Material icon
  "relatedSpecialties": [
    "Electricista",
    "Técnico Eléctrico"
  ],
  "isActive": true,
  "order": 1,
  "imageUrl": null, // Opcional
  "createdAt": Timestamp,
  "updatedAt": Timestamp
}
```

### 2. Colección `technicians` (Actualizada)

```javascript
technicians/{technicianId}
{
  "uid": "abc123",
  "specialties": [  // ⭐ CAMBIO: De String a Array
    "Electricista",
    "Plomero"
  ],
  "profileCompleted": true,
  "availabilityStatus": "available",
  "serviceArea": {
    "districts": ["San Isidro", "Miraflores"]
  },
  "rating": {
    "average": 4.8,
    "count": 25
  }
  // ... otros campos
}
```

---

## 🔍 Flujo de Búsqueda

### Escenario: Usuario selecciona "Luz y Electricidad"

```
1. Usuario toca categoría "Luz y Electricidad"
   ↓
2. Sistema obtiene categoría de Firestore:
   {
     "name": "Luz y Electricidad",
     "relatedSpecialties": ["Electricista", "Técnico Eléctrico"]
   }
   ↓
3. Sistema busca técnicos que tengan AL MENOS UNA de estas especialidades:
   - WHERE specialties ARRAY_CONTAINS "Electricista" OR
   - WHERE specialties ARRAY_CONTAINS "Técnico Eléctrico"
   ↓
4. Filtra por:
   - profileCompleted = true
   - availabilityStatus = "available"
   - serviceArea.districts ARRAY_CONTAINS {distrito_usuario} (opcional)
   ↓
5. Ordena por rating.average DESC
   ↓
6. Muestra resultados al usuario
```

---

## 💻 Código de Implementación

### A. Modelo de Categoría

**Archivo:** `lib/features/cliente/data/category_model.dart`

```dart
class ServiceCategory {
  final String id;
  final String name;
  final List<String> relatedSpecialties; // ⭐ Clave
  final bool isActive;
  final int order;
  // ...
}
```

### B. Servicio de Categorías

**Archivo:** `lib/features/cliente/data/category_service.dart`

```dart
class CategoryService extends BaseFirestoreService<ServiceCategory> {
  /// Obtener categorías activas
  Future<List<ServiceCategory>> getActiveCategories() async {
    // Retorna categorías ordenadas por 'order'
  }

  /// Buscar técnicos por categoría
  Future<List<Map<String, dynamic>>> searchTechniciansByCategory(
    String categoryId, {
    String? district,
    int limit = 20,
  }) async {
    // 1. Obtener categoría
    final category = await getById(categoryId);
    
    // 2. Buscar técnicos con specialties relacionadas
    // 3. Filtrar por distrito (opcional)
    // 4. Ordenar por rating
  }
}
```

### C. Uso en Cliente Home

```dart
import 'package:teku/features/cliente/data/category_service.dart';

class ClienteHomeView extends StatefulWidget {
  @override
  State<ClienteHomeView> createState() => _ClienteHomeViewState();
}

class _ClienteHomeViewState extends State<ClienteHomeView> {
  final _categoryService = CategoryService();
  List<ServiceCategory> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final categories = await _categoryService.getActiveCategories();
    setState(() => _categories = categories);
  }

  void _onCategoryTap(ServiceCategory category) async {
    // Buscar técnicos por esta categoría
    final technicians = await _categoryService.searchTechniciansByCategory(
      category.id,
      district: userDistrict, // Distrito del usuario
    );
    
    // Navegar a lista de resultados
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => TechniciansListView(
        title: category.name,
        technicians: technicians,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final category = _categories[index];
        return CategoryCard(
          category: category,
          onTap: () => _onCategoryTap(category),
        );
      },
    );
  }
}
```

---

## 🎯 Categorías por Defecto

Incluidas en `DefaultCategories.categories`:

1. **Luz y Electricidad**
   - Especialidades: Electricista, Técnico Eléctrico
   - Icon: `electrical_services`

2. **Plomería y Gasfitería**
   - Especialidades: Plomero, Gasfitero
   - Icon: `plumbing`

3. **Pintura y Acabados**
   - Especialidades: Pintor, Pintor de Interiores
   - Icon: `format_paint`

4. **Carpintería**
   - Especialidades: Carpintero, Ebanista
   - Icon: `carpenter`

5. **Aire Acondicionado**
   - Especialidades: Técnico de Refrigeración, Técnico HVAC
   - Icon: `ac_unit`

6. **Cerrajería**
   - Especialidades: Cerrajero
   - Icon: `key`

7. **Vidriería**
   - Especialidades: Vidriero
   - Icon: `window`

8. **Albañilería**
   - Especialidades: Albañil, Maestro de Obra
   - Icon: `construction`

---

## 🚀 Inicializar Categorías (Seeder)

### Opción 1: Desde Admin Panel (futuro)
Interfaz web para crear/editar categorías dinámicamente.

### Opción 2: Script de inicialización

```dart
import 'package:teku/features/cliente/data/category_service.dart';

Future<void> initializeCategories() async {
  final categoryService = CategoryService();
  await categoryService.initializeDefaultCategories();
  print('✅ Categorías inicializadas');
}

// Ejecutar una vez al configurar Firestore
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // ⚠️ Solo ejecutar una vez
  await initializeCategories();
  
  runApp(MyApp());
}
```

---

## 📊 Ventajas del Sistema

### ✅ **Flexibilidad**
- Agregar nuevas categorías sin modificar código
- Un técnico puede tener múltiples especialidades
- Fácil expandir servicios

### ✅ **Búsqueda Inteligente**
```
Usuario busca: "Luz"
↓
Sistema encuentra: Electricistas + Técnicos Eléctricos
↓
Resultado: Todos los técnicos con al menos una especialidad relacionada
```

### ✅ **Escalabilidad**
- Categorías se pueden reordenar (campo `order`)
- Categorías se pueden activar/desactivar (campo `isActive`)
- Íconos personalizables por categoría

### ✅ **Multi-especialidad**
```
Técnico Juan:
- specialties: ["Electricista", "Plomero"]

Aparecerá en:
- Categoría "Luz y Electricidad" ✅
- Categoría "Plomería y Gasfitería" ✅
```

---

## 🔄 Migración de Datos Existentes

Si ya tienes técnicos con `specialty: String`, necesitas migrar a `specialties: Array`:

```javascript
// Script de migración (Firebase Console o Cloud Functions)
db.collection('technicians').get().then(snapshot => {
  const batch = db.batch();
  
  snapshot.docs.forEach(doc => {
    const oldSpecialty = doc.data().specialty;
    
    // Convertir String a Array
    batch.update(doc.ref, {
      specialties: [oldSpecialty], // Ahora es array
      specialty: firebase.firestore.FieldValue.delete() // Eliminar campo viejo
    });
  });
  
  return batch.commit();
}).then(() => {
  console.log('✅ Migración completada');
});
```

---

## 🎨 Ejemplo de UI

### Grid de Categorías
```dart
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    crossAxisSpacing: 16,
    mainAxisSpacing: 16,
  ),
  itemCount: _categories.length,
  itemBuilder: (context, index) {
    final category = _categories[index];
    return GestureDetector(
      onTap: () => _searchByCategory(category),
      child: Card(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getIconData(category.iconName),
              size: 48,
              color: Theme.of(context).primaryColor,
            ),
            SizedBox(height: 8),
            Text(
              category.name,
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  },
)
```

---

## 📝 Checklist de Implementación

### Backend (Firestore)
- [x] Crear colección `categories`
- [x] Modelo `ServiceCategory`
- [x] Servicio `CategoryService`
- [x] Método `initializeDefaultCategories()`
- [ ] Ejecutar seeder (una vez)
- [ ] Migrar técnicos: `specialty` → `specialties`

### Frontend
- [x] Actualizar `ClientHomeService`
- [x] Método `getTechniciansByCategory()`
- [ ] Actualizar UI de categorías (grid/list)
- [ ] Pantalla de resultados de búsqueda por categoría
- [ ] Actualizar onboarding técnico (seleccionar múltiples especialidades)

### Testing
- [ ] Verificar búsqueda por categoría
- [ ] Técnico con múltiples especialidades aparece en ambas categorías
- [ ] Agregar nueva categoría desde Firebase Console
- [ ] Reordenar categorías funciona

---

## 🔗 Archivos Relacionados

- `lib/features/cliente/data/category_model.dart` - Modelo de categorías
- `lib/features/cliente/data/category_service.dart` - Servicio de categorías
- `lib/features/cliente/data/client_home_service.dart` - Búsqueda actualizada
- `lib/core/services/base_firestore_service.dart` - Servicio base

---

**✅ Sistema listo para soportar categorías dinámicas y técnicos multi-especialidad**
