# 📖 Guía: Agregar Categorías y Especialidades Manualmente en Firebase

## 🎯 Objetivo
Permitir agregar nuevas categorías de servicio y especialidades técnicas directamente desde Firebase Console sin necesidad de recompilar la app.

---

## 📋 Parte 1: Agregar Categorías

### 1️⃣ Ir a Firebase Console

1. Abre https://console.firebase.google.com/
2. Selecciona tu proyecto **TEKU**
3. En el menú lateral, clic en **Firestore Database**
4. Verás la lista de colecciones

### 2️⃣ Crear Colección `categories` (si no existe)

1. Clic en **"Iniciar colección"** o **"Start collection"**
2. ID de colección: `categories`
3. Clic en **"Siguiente"**

### 3️⃣ Agregar Nueva Categoría

Ejemplo: Agregar categoría **"Jardinería"**

**ID del documento:** Dejar en **"ID automático"** o usar: `jardineria`

**Campos a agregar:**

| Campo | Tipo | Valor |
|-------|------|-------|
| `name` | string | `Jardinería y Paisajismo` |
| `description` | string | `Mantenimiento de jardines, poda de árboles, diseño de áreas verdes` |
| `iconName` | string | `yard` |
| `relatedSpecialties` | array | `["Jardinero", "Paisajista"]` |
| `isActive` | boolean | `true` |
| `order` | number | `9` |
| `imageUrl` | string | `null` (opcional) |
| `createdAt` | timestamp | Click en "Timestamp" → Ahora |
| `updatedAt` | timestamp | Click en "Timestamp" → Ahora |

**Pasos en Firebase Console:**

```
1. Click "Agregar campo"
2. Nombre del campo: name
3. Tipo: string
4. Valor: Jardinería y Paisajismo
5. Click "+" para agregar otro campo
6. Repetir para cada campo de la tabla
```

**⚠️ Importante para `relatedSpecialties` (array):**
```
1. Tipo: array
2. Click "Agregar elemento"
3. Tipo del elemento: string
4. Valor: Jardinero
5. Click "Agregar elemento" nuevamente
6. Valor: Paisajista
```

### 4️⃣ Guardar

Click en **"Guardar"** o **"Save"**

✅ La categoría aparecerá **inmediatamente** en la app sin recompilar!

---

## 🔧 Parte 2: Agregar Especialidades a un Técnico

### Opción A: Técnico Nuevo (durante onboarding)

Durante el onboarding, el técnico podrá seleccionar múltiples especialidades de una lista.

### Opción B: Técnico Existente (manualmente en Firebase)

#### 1️⃣ Ir a la colección `technicians`

1. Firebase Console → Firestore Database
2. Click en colección `technicians`
3. Busca el técnico (por uid o nombre)
4. Click en el documento del técnico

#### 2️⃣ Agregar campo `specialties` (si no existe)

Si el técnico tiene el campo viejo `specialty` (singular):

**Pasos:**
```
1. Click "Agregar campo"
2. Nombre: specialties
3. Tipo: array
4. Agregar elementos:
   - Elemento 1: "Electricista"
   - Elemento 2: "Plomero"
5. Click "Actualizar"
```

**Opcional:** Eliminar el campo viejo `specialty` (singular)
```
1. Hover sobre campo "specialty"
2. Click en ícono de eliminar (🗑️)
3. Confirmar
```

#### 3️⃣ Ejemplo Completo

**Técnico Juan que es Electricista Y Plomero:**

```javascript
technicians/juan_uid_123
{
  "uid": "juan_uid_123",
  "specialties": ["Electricista", "Plomero"], // ⭐ Array con múltiples
  "profileCompleted": true,
  "availabilityStatus": "available",
  "serviceArea": {
    "districts": ["San Isidro", "Miraflores"],
    "radius": 10
  },
  "rating": {
    "average": 4.5,
    "count": 10
  }
  // ... otros campos
}
```

---

## 🗂️ Parte 3: Nombres de Íconos Disponibles

Para el campo `iconName` en categorías, usa nombres de Material Icons:

### Íconos Comunes:

| Categoría | iconName |
|-----------|----------|
| Electricidad | `electrical_services` |
| Plomería | `plumbing` |
| Pintura | `format_paint` |
| Carpintería | `carpenter` |
| Aire Acondicionado | `ac_unit` |
| Cerrajería | `key` |
| Vidriería | `window` |
| Albañilería | `construction` |
| Jardinería | `yard` |
| Limpieza | `cleaning_services` |
| Mudanzas | `local_shipping` |
| Electrodomésticos | `home_repair_service` |
| Techos | `roofing` |
| Piscinas | `pool` |
| Seguridad | `security` |

**Ver todos los íconos disponibles:**
https://fonts.google.com/icons?selected=Material+Icons

---

## 📊 Parte 4: Estructura de Datos Completa

### Colección `categories`

```javascript
categories/{categoryId}
{
  "name": "Nombre de la Categoría",
  "description": "Descripción detallada del servicio",
  "iconName": "nombre_del_icono_material",
  "relatedSpecialties": [
    "Especialidad 1",
    "Especialidad 2"
  ],
  "isActive": true,
  "order": 1, // Para ordenar en UI (menor = primero)
  "imageUrl": null, // Opcional: URL de imagen personalizada
  "createdAt": Timestamp,
  "updatedAt": Timestamp
}
```

### Colección `technicians`

```javascript
technicians/{technicianId}
{
  "uid": "user_id",
  "specialties": [  // ⭐ ARRAY (múltiples especialidades)
    "Electricista",
    "Plomero"
  ],
  "profileCompleted": true,
  "availabilityStatus": "available", // available, busy, offline
  "serviceArea": {
    "districts": ["San Isidro", "Miraflores"],
    "radius": 10,
    "latitude": -12.0464,
    "longitude": -77.0428
  },
  "rating": {
    "average": 4.5,
    "count": 10
  }
  // ... otros campos
}
```

---

## 🚀 Parte 5: Ejemplos de Categorías Completas

### 1. Jardinería

```json
{
  "name": "Jardinería y Paisajismo",
  "description": "Mantenimiento de jardines, poda de árboles, diseño de áreas verdes",
  "iconName": "yard",
  "relatedSpecialties": ["Jardinero", "Paisajista"],
  "isActive": true,
  "order": 9
}
```

### 2. Limpieza

```json
{
  "name": "Limpieza del Hogar",
  "description": "Limpieza profunda, mantenimiento regular, desinfección",
  "iconName": "cleaning_services",
  "relatedSpecialties": ["Personal de Limpieza", "Limpieza Profesional"],
  "isActive": true,
  "order": 10
}
```

### 3. Mudanzas

```json
{
  "name": "Mudanzas y Transporte",
  "description": "Servicio de mudanzas locales e interprovinciales",
  "iconName": "local_shipping",
  "relatedSpecialties": ["Mudancero", "Transportista"],
  "isActive": true,
  "order": 11
}
```

### 4. Electrodomésticos

```json
{
  "name": "Reparación de Electrodomésticos",
  "description": "Reparación de refrigeradoras, lavadoras, cocinas, hornos",
  "iconName": "home_repair_service",
  "relatedSpecialties": ["Técnico de Electrodomésticos", "Técnico de Línea Blanca"],
  "isActive": true,
  "order": 12
}
```

---

## ✅ Checklist de Verificación

Después de agregar una categoría, verifica:

- [ ] Campo `name` tiene texto descriptivo
- [ ] Campo `description` explica el servicio
- [ ] Campo `iconName` usa nombre válido de Material Icon
- [ ] Campo `relatedSpecialties` es **array** con al menos 1 especialidad
- [ ] Campo `isActive` es **true**
- [ ] Campo `order` es número único (no duplicado)
- [ ] Campos `createdAt` y `updatedAt` son **timestamp**
- [ ] La categoría aparece en la app inmediatamente (refresh)

---

## 🔄 Actualizar Especialidades de Técnico Existente

### Script SQL-like (para múltiples técnicos)

Si necesitas actualizar muchos técnicos, puedes usar **Firebase Console → Query**:

**Ejemplo: Convertir `specialty` a `specialties` para todos los técnicos**

```javascript
// Firestore no soporta SQL, pero puedes hacerlo con Cloud Functions
// o manualmente uno por uno en la consola
```

**Método Manual Rápido:**
1. Exporta la colección technicians
2. Modifica el JSON
3. Importa de nuevo

O usa este script en **Cloud Functions**:

```javascript
const admin = require('firebase-admin');
admin.initializeApp();
const db = admin.firestore();

async function migrateSpecialties() {
  const snapshot = await db.collection('technicians').get();
  
  const batch = db.batch();
  
  snapshot.docs.forEach(doc => {
    const data = doc.data();
    
    if (data.specialty && !data.specialties) {
      // Convertir specialty (string) a specialties (array)
      batch.update(doc.ref, {
        specialties: [data.specialty],
        specialty: admin.firestore.FieldValue.delete()
      });
    }
  });
  
  await batch.commit();
  console.log('✅ Migración completada');
}

migrateSpecialties();
```

---

## 📱 Cómo se ve en la App

### Antes (sin categorías):
```
❌ Categorías hardcoded en código
❌ No se pueden agregar sin recompilar
❌ Técnico solo una especialidad
```

### Después (con este sistema):
```
✅ Categorías dinámicas desde Firebase
✅ Se agregan/editan sin recompilar
✅ Técnico puede tener múltiples especialidades
✅ Búsqueda inteligente por categorías
```

---

## 🎓 Ejemplo de Flujo Completo

### Usuario busca técnico de "Jardinería"

1. **Usuario abre app** → Ve grid de categorías
2. **Categorías cargadas desde Firebase** → Collection `categories`
3. **Usuario toca "Jardinería y Paisajismo"**
4. **App busca técnicos** con:
   ```
   WHERE specialties ARRAY_CONTAINS "Jardinero" OR
   WHERE specialties ARRAY_CONTAINS "Paisajista"
   ```
5. **App encuentra**:
   - Técnico María (specialties: ["Jardinero"])
   - Técnico Carlos (specialties: ["Jardinero", "Paisajista"])
   - Técnico Ana (specialties: ["Paisajista"])
6. **App ordena por rating** y muestra resultados
7. **Usuario ve lista de técnicos disponibles**

---

## 🛠️ Troubleshooting

### ❌ La categoría no aparece en la app

**Solución:**
- Verifica que `isActive` sea `true`
- Verifica que tenga campo `order` (número)
- Cierra y abre la app (pull to refresh)
- Revisa logs en LoggingService

### ❌ Técnico no aparece en búsqueda por categoría

**Solución:**
- Verifica que técnico tenga campo `specialties` (array)
- Verifica que la especialidad coincida exactamente con `relatedSpecialties` de la categoría
- Verifica que técnico tenga `profileCompleted: true`
- Verifica que técnico tenga `availabilityStatus: "available"`

### ❌ Ícono no se muestra

**Solución:**
- Usa nombre válido de Material Icons
- Revisa lista de íconos en: https://fonts.google.com/icons
- Asegúrate de escribir exactamente como aparece (ej: `electrical_services`)

---

## 📞 Resumen Rápido

**Para agregar categoría:**
```
Firebase Console → Firestore → categories → Agregar documento
```

**Para agregar especialidad a técnico:**
```
Firebase Console → Firestore → technicians → [técnico] → specialties (array)
```

**Campos mínimos de categoría:**
- name (string)
- relatedSpecialties (array)
- isActive (boolean)
- order (number)

**✅ Los cambios son instantáneos, no requieren recompilar la app!**
