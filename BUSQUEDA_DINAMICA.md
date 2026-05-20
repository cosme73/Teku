# 🔍 Sistema de Búsqueda Dinámica de Técnicos

## Arquitectura

### 1. **ClientSearchService** (`client_search_service.dart`)
Servicio de búsqueda de técnicos con filtros dinámicos.

**Métodos principales:**
```dart
// Búsqueda de técnicos por query de texto
Future<List<Map<String, dynamic>>> searchTechnicians({
  required String query,
  String? sortBy,        // 'distance', 'rating', 'price'
  bool? availableOnly,
  int limit = 50,
})

// Obtener sugerencias de especialidades
Future<List<String>> getSuggestions(String query)
```

**Cómo funciona la búsqueda:**
1. Obtiene TODOS los técnicos con `profileCompleted = true`
2. Combina datos de `technicians/{uid}` + `users/{uid}` (JOIN)
3. Filtra en memoria por coincidencias en:
   - `specialty` (String)
   - `specialties` (Array)
   - `description` (String)
   - `fullName` (String)
4. Aplica filtros adicionales (disponibilidad)
5. Ordena según criterio seleccionado
6. Retorna máximo `limit` resultados

**Ordenamiento:**
- `rating`: Por calificación (descendente)
- `price`: Por precio base (ascendente - más baratos primero)
- `distance`: Por distancia (TODO - requiere ubicación del usuario)
- Por defecto: Por rating

---

### 2. **ClientSearchView** (`client_search_view.dart`)
Pantalla de búsqueda con diseño basado en el HTML proporcionado.

**Características:**
- ✅ Búsqueda en tiempo real con **debounce de 500ms**
- ✅ Sugerencias de especialidades (pills autocomplete)
- ✅ 4 filtros: Más cercanos, Mejor calificados, Precio, Disponibles
- ✅ Lista de resultados con cards de técnicos
- ✅ Botón flotante "Ver en mapa" (TODO)
- ✅ Navegación desde SearchBar del home

**Componentes:**

#### Header
- Botón atrás
- Campo de búsqueda con ícono y botón clear
- Auto-focus al abrir

#### Pills de sugerencias
- Muestra hasta 3 especialidades relacionadas
- Click para aplicar sugerencia
- Destacado visual de la activa

#### Filtros
- 4 chips horizontales scrolleables
- Filtro seleccionado destacado en azul
- Re-busca automáticamente al cambiar filtro

#### Resultados
- Cards de técnico con:
  - Foto de perfil (80x80)
  - Nombre completo
  - Especialidad + Rating
  - Estado de disponibilidad (punto verde/gris)
  - Distancia (TODO - por ahora muestra "--")
- Estados:
  - **Vacío inicial**: "Busca técnicos por especialidad"
  - **Sin resultados**: "No se encontraron técnicos"
  - **Cargando**: CircularProgressIndicator
  - **Con resultados**: Lista scrolleable

---

## Flujo de Usuario

```
1. Usuario está en Home
2. Click en SearchBar ("¿Qué servicio necesitas?")
3. Navega a ClientSearchView
   ├─ Auto-focus en campo de búsqueda
   └─ Muestra estado inicial (icono + texto)

4. Usuario escribe "Elec..."
   ├─ Debounce de 500ms
   ├─ Obtiene sugerencias → ["Electricista", "Electricidad"]
   └─ Muestra pills

5. Usuario termina de escribir "Electricista"
   ├─ Ejecuta búsqueda completa
   ├─ Filtra técnicos que coincidan
   ├─ Ordena por "rating" (default)
   └─ Muestra resultados

6. Usuario cambia filtro a "Disponibles"
   ├─ Re-ejecuta búsqueda con availableOnly=true
   └─ Actualiza resultados

7. Usuario click en técnico
   └─ TODO: Navegar a perfil del técnico

8. Usuario click en "Ver en mapa"
   └─ TODO: Navegar a vista de mapa
```

---

## Integración con Home

**Archivo modificado:** `cliente_home_view.dart`

```dart
// SearchBar con navegación
SearchBarWidget(
  hintText: '¿Qué servicio necesitas?',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ClientSearchView(),
      ),
    );
  },
)
```

---

## Campos de Firebase utilizados

### Collection: `technicians/{uid}`
- `profileCompleted` (bool)
- `specialty` (String) - Especialidad principal
- `specialties` (Array<String>) - Múltiples especialidades
- `description` (String)
- `availabilityStatus` (String) - 'available', 'busy', 'offline'
- `rating.average` (double)
- `pricing.basePrice` (double)

### Collection: `users/{uid}`
- `fullName` (String)
- `photoURL` (String)

---

## TODO / Mejoras futuras

### Funcionalidad
- [ ] Implementar cálculo de distancia real con ubicación del usuario
- [ ] Navegación al perfil del técnico al hacer click en card
- [ ] Implementar vista de mapa con marcadores
- [ ] Agregar filtros adicionales (experiencia, precio máximo)
- [ ] Historial de búsquedas recientes
- [ ] Búsqueda por voz

### Performance
- [ ] Caché de resultados de búsqueda
- [ ] Paginación/scroll infinito para >50 resultados
- [ ] Índices de Firestore para búsqueda más rápida
- [ ] Implementar Algolia o ElasticSearch para búsqueda de texto completo

### UX
- [ ] Animaciones de transición entre estados
- [ ] Skeleton loading para resultados
- [ ] Mensaje personalizado cuando no hay técnicos disponibles
- [ ] Botón "Limpiar filtros"
- [ ] Ordenamiento combinado (ej: disponibles + mejor rating)

---

## Problemas conocidos

### 1. Búsqueda en memoria no escala
**Problema:** Se descargan TODOS los técnicos y se filtra en memoria.  
**Impacto:** Lento con >1000 técnicos.  
**Solución:** Implementar Algolia o crear índices personalizados.

### 2. Distancia no calculada
**Problema:** Muestra "-- km" en todas las cards.  
**Impacto:** No se puede ordenar por distancia real.  
**Solución:** Implementar geolocalización y cálculo de distancia con Geoflutterfire.

### 3. Sin paginación
**Problema:** Muestra máximo 50 resultados.  
**Impacto:** Usuario no ve todos los técnicos disponibles.  
**Solución:** Implementar scroll infinito con lazy loading.

---

## Ejemplo de uso

```dart
// Navegar a búsqueda con query inicial
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const ClientSearchView(
      initialQuery: 'Plomero',
    ),
  ),
);

// O sin query inicial (desde home)
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const ClientSearchView(),
  ),
);
```

---

## Testing

### Casos de prueba

1. **Búsqueda vacía**
   - Escribe: ""
   - Esperado: Muestra estado inicial

2. **Búsqueda sin resultados**
   - Escribe: "asdfghjkl"
   - Esperado: Muestra "No se encontraron técnicos"

3. **Búsqueda con resultados**
   - Escribe: "Electricista"
   - Esperado: Muestra lista de electricistas

4. **Sugerencias**
   - Escribe: "Plo"
   - Esperado: Muestra pill "Plomería"

5. **Cambio de filtro**
   - Busca: "Electricista"
   - Click: "Disponibles"
   - Esperado: Solo muestra electricistas disponibles

6. **Clear búsqueda**
   - Escribe: "Electricista"
   - Click: botón X
   - Esperado: Limpia campo y resultados
