# Guía de Colecciones Firestore - TEKU

Esta guía te indica qué colecciones crear en Firestore y ejemplos de documentos para poblarlas manualmente.

## 📁 Estructura de Colecciones

```
firestore
├── users/              (Datos básicos de todos los usuarios)
├── clients/            (Perfil extendido de clientes)
├── technicians/        (Perfil extendido de técnicos)
├── services/           (Catálogo de servicios/categorías)
├── requests/           (Solicitudes de servicio)
├── escrow_payments/    (Pagos en custodia)
├── reviews/            (Reseñas y calificaciones)
├── notifications/      (Notificaciones de usuarios)
├── chats/              (Conversaciones)
└── ads/                (Banners promocionales)
```

---

## 1. 👤 Colección: `users`

**Propósito:** Datos básicos compartidos por todos los usuarios.

### Documento de ejemplo (ID: usar UID de Firebase Auth)

```json
{
  "uid": "ABC123XYZ",
  "email": "juan.perez@gmail.com",
  "fullName": "Juan Pérez",
  "phone": "+51987654321",
  "role": "client",
  "photoURL": "https://i.pravatar.cc/150?img=12",
  "status": "active",
  "trustScore": 0.95,
  "createdAt": "2026-01-28T10:00:00.000Z",
  "updatedAt": "2026-01-28T10:00:00.000Z"
}
```

### Roles posibles:
- `"client"` - Solo cliente
- `"technician"` - Solo técnico  
- `"both"` - Cliente y técnico

### Crear usuarios de ejemplo:

**Cliente:**
```json
{
  "uid": "client_001",
  "email": "maria.garcia@gmail.com",
  "fullName": "María García",
  "phone": "+51998877665",
  "role": "client",
  "photoURL": "https://i.pravatar.cc/150?img=45",
  "status": "active",
  "trustScore": 0.92,
  "createdAt": "2026-01-20T08:30:00.000Z",
  "updatedAt": "2026-01-28T09:15:00.000Z"
}
```

**Técnico:**
```json
{
  "uid": "tech_001",
  "email": "carlos.mendoza@gmail.com",
  "fullName": "Carlos Mendoza",
  "phone": "+51987123456",
  "role": "technician",
  "photoURL": "https://i.pravatar.cc/150?img=33",
  "status": "active",
  "trustScore": 0.98,
  "createdAt": "2026-01-15T14:20:00.000Z",
  "updatedAt": "2026-01-28T11:00:00.000Z"
}
```

---

## 2. 🛠️ Colección: `technicians`

**Propósito:** Perfil extendido de técnicos (uno por técnico).

### ID del documento: Mismo UID del usuario

```json
{
  "uid": "tech_001",
  "specialty": "Electricista",
  "experienceYears": 8,
  "serviceArea": {
    "district": "Lima Centro",
    "province": "Lima",
    "department": "Lima",
    "maxRadius": 15
  },
  "verification": {
    "isVerified": true,
    "dni": "12345678",
    "dniVerifiedAt": "2026-01-16T10:00:00.000Z",
    "badges": ["dni_verified", "phone_verified"]
  },
  "portfolio": [
    {
      "imageUrl": "https://picsum.photos/400/300?random=1",
      "description": "Instalación eléctrica residencial",
      "date": "2026-01-10T00:00:00.000Z"
    },
    {
      "imageUrl": "https://picsum.photos/400/300?random=2",
      "description": "Reparación de tablero eléctrico",
      "date": "2026-01-05T00:00:00.000Z"
    }
  ],
  "ratings": {
    "average": 4.9,
    "count": 127,
    "breakdown": {
      "5": 110,
      "4": 15,
      "3": 2,
      "2": 0,
      "1": 0
    }
  },
  "pricing": {
    "hourlyRate": 50.0,
    "emergencyMultiplier": 1.5,
    "minimumCharge": 80.0
  },
  "availability": {
    "isAvailable": true,
    "schedule": {
      "monday": {"start": "08:00", "end": "18:00"},
      "tuesday": {"start": "08:00", "end": "18:00"},
      "wednesday": {"start": "08:00", "end": "18:00"},
      "thursday": {"start": "08:00", "end": "18:00"},
      "friday": {"start": "08:00", "end": "18:00"},
      "saturday": {"start": "09:00", "end": "14:00"},
      "sunday": null
    }
  },
  "earnings": {
    "total": 12450.50,
    "thisMonth": 2350.00,
    "pending": 450.00
  },
  "completedJobs": 127,
  "createdAt": "2026-01-15T14:20:00.000Z",
  "updatedAt": "2026-01-28T11:00:00.000Z"
}
```

### Más técnicos de ejemplo:

**Plomera:**
```json
{
  "uid": "tech_002",
  "specialty": "Plomería",
  "experienceYears": 5,
  "serviceArea": {
    "district": "San Isidro",
    "province": "Lima",
    "department": "Lima",
    "maxRadius": 10
  },
  "verification": {
    "isVerified": true,
    "dni": "87654321",
    "dniVerifiedAt": "2026-01-18T12:00:00.000Z",
    "badges": ["dni_verified", "phone_verified"]
  },
  "portfolio": [],
  "ratings": {
    "average": 4.8,
    "count": 98,
    "breakdown": {
      "5": 85,
      "4": 10,
      "3": 3,
      "2": 0,
      "1": 0
    }
  },
  "pricing": {
    "hourlyRate": 45.0,
    "emergencyMultiplier": 1.5,
    "minimumCharge": 70.0
  },
  "availability": {
    "isAvailable": true,
    "schedule": {
      "monday": {"start": "07:00", "end": "19:00"},
      "tuesday": {"start": "07:00", "end": "19:00"},
      "wednesday": {"start": "07:00", "end": "19:00"},
      "thursday": {"start": "07:00", "end": "19:00"},
      "friday": {"start": "07:00", "end": "19:00"},
      "saturday": {"start": "08:00", "end": "13:00"},
      "sunday": null
    }
  },
  "earnings": {
    "total": 8920.00,
    "thisMonth": 1780.00,
    "pending": 320.00
  },
  "completedJobs": 98,
  "createdAt": "2026-01-18T09:30:00.000Z",
  "updatedAt": "2026-01-28T10:45:00.000Z"
}
```

**Carpintero:**
```json
{
  "uid": "tech_003",
  "specialty": "Carpintería",
  "experienceYears": 12,
  "serviceArea": {
    "district": "Miraflores",
    "province": "Lima",
    "department": "Lima",
    "maxRadius": 20
  },
  "verification": {
    "isVerified": true,
    "dni": "45678912",
    "dniVerifiedAt": "2026-01-12T15:00:00.000Z",
    "badges": ["dni_verified", "phone_verified", "top_rated"]
  },
  "portfolio": [
    {
      "imageUrl": "https://picsum.photos/400/300?random=3",
      "description": "Mueble a medida para sala",
      "date": "2026-01-22T00:00:00.000Z"
    }
  ],
  "ratings": {
    "average": 4.7,
    "count": 156,
    "breakdown": {
      "5": 120,
      "4": 30,
      "3": 5,
      "2": 1,
      "1": 0
    }
  },
  "pricing": {
    "hourlyRate": 60.0,
    "emergencyMultiplier": 2.0,
    "minimumCharge": 100.0
  },
  "availability": {
    "isAvailable": false,
    "schedule": {
      "monday": {"start": "09:00", "end": "17:00"},
      "tuesday": {"start": "09:00", "end": "17:00"},
      "wednesday": {"start": "09:00", "end": "17:00"},
      "thursday": {"start": "09:00", "end": "17:00"},
      "friday": {"start": "09:00", "end": "17:00"},
      "saturday": null,
      "sunday": null
    }
  },
  "earnings": {
    "total": 18750.00,
    "thisMonth": 3200.00,
    "pending": 650.00
  },
  "completedJobs": 156,
  "createdAt": "2026-01-12T11:00:00.000Z",
  "updatedAt": "2026-01-28T16:30:00.000Z"
}
```

---

## 3. 🏠 Colección: `clients`

**Propósito:** Perfil extendido de clientes.

### ID del documento: Mismo UID del usuario

```json
{
  "uid": "client_001",
  "addresses": [
    {
      "id": "addr_001",
      "alias": "Casa",
      "street": "Av. Javier Prado 1234",
      "district": "San Isidro",
      "province": "Lima",
      "department": "Lima",
      "reference": "Frente al parque",
      "coordinates": {
        "latitude": -12.0969,
        "longitude": -77.0352
      },
      "isDefault": true
    }
  ],
  "favoritesTechnicians": ["tech_001", "tech_002"],
  "completedRequests": 12,
  "createdAt": "2026-01-20T08:30:00.000Z",
  "updatedAt": "2026-01-28T09:15:00.000Z"
}
```

---

## 4. 📦 Colección: `services`

**Propósito:** Catálogo de categorías de servicios (para el grid de categorías).

### Documentos de ejemplo:

**Electricidad:**
```json
{
  "id": "electricidad",
  "name": "Luz",
  "description": "Servicios de electricidad",
  "icon": "bolt",
  "color": "#FFA000",
  "isActive": true,
  "order": 1
}
```

**Plomería:**
```json
{
  "id": "plomeria",
  "name": "Plomería",
  "description": "Servicios de plomería y gasfitería",
  "icon": "water_drop",
  "color": "#0288D1",
  "isActive": true,
  "order": 2
}
```

**Carpintería:**
```json
{
  "id": "carpinteria",
  "name": "Madera",
  "description": "Carpintería y trabajos en madera",
  "icon": "carpenter",
  "color": "#795548",
  "isActive": true,
  "order": 3
}
```

**Pintura:**
```json
{
  "id": "pintura",
  "name": "Pintura",
  "description": "Pintado de interiores y exteriores",
  "icon": "format_paint",
  "color": "#E91E63",
  "isActive": true,
  "order": 4
}
```

**Limpieza:**
```json
{
  "id": "limpieza",
  "name": "Limpieza",
  "description": "Servicios de limpieza profunda",
  "icon": "cleaning_services",
  "color": "#00BCD4",
  "isActive": true,
  "order": 5
}
```

**Clima:**
```json
{
  "id": "clima",
  "name": "Clima",
  "description": "Aire acondicionado y refrigeración",
  "icon": "ac_unit",
  "color": "#2196F3",
  "isActive": true,
  "order": 6
}
```

---

## 5. 🎯 Colección: `ads`

**Propósito:** Banners promocionales dinámicos para el home.

### Documentos de ejemplo:

**Descuento primer servicio:**
```json
{
  "id": "promo_first_service",
  "type": "firstService",
  "title": "¡25% OFF en tu primer servicio!",
  "subtitle": "Usa el código TEKU25",
  "ctaText": "Aprovechar ahora",
  "targetUrl": "/servicios?promo=TEKU25",
  "isActive": true,
  "priority": 1,
  "startDate": "2026-01-01T00:00:00.000Z",
  "endDate": "2026-12-31T23:59:59.000Z"
}
```

**Alerta de seguridad:**
```json
{
  "id": "alert_verification",
  "type": "alert",
  "title": "Nuevas medidas de seguridad",
  "subtitle": "Todos los técnicos verificados con DNI",
  "ctaText": "Más información",
  "targetUrl": "/seguridad",
  "isActive": true,
  "priority": 2,
  "startDate": "2026-01-15T00:00:00.000Z",
  "endDate": "2026-02-28T23:59:59.000Z"
}
```

**Promoción de temporada:**
```json
{
  "id": "seasonal_summer",
  "type": "seasonal",
  "title": "Especial de Verano",
  "subtitle": "Mantenimiento de A/C con 20% OFF",
  "ctaText": "Ver oferta",
  "targetUrl": "/categoria/clima",
  "isActive": true,
  "priority": 3,
  "startDate": "2026-01-01T00:00:00.000Z",
  "endDate": "2026-03-31T23:59:59.000Z"
}
```

---

## 📊 Resumen de Datos Mínimos para Probar

### Para que el Home Cliente funcione dinámicamente necesitas:

1. ✅ **1 usuario cliente** en `users` (tu cuenta registrada)
2. ✅ **3 técnicos** en `users` + `technicians`
3. ✅ **6 categorías** en `services`
4. ✅ **2-3 banners** en `ads`

---

## 🚀 Cómo Crear los Datos

### Opción 1: Consola de Firebase (Manual)

1. Ve a Firebase Console → Firestore Database
2. Click en "Iniciar colección"
3. Nombre: `services`
4. Agrega cada documento copiando el JSON de arriba

### Opción 2: Script de inicialización (Próximo)

Te puedo crear un script Dart que pobla automáticamente todas estas colecciones con datos de ejemplo. ¿Quieres que lo haga?

---

## ⚠️ IMPORTANTE

- Los UIDs de `users` deben coincidir con Firebase Auth
- Los UIDs de `technicians` y `clients` deben coincidir con `users`
- Usa tus propios UIDs cuando te registres en la app

**¿Quieres que cree un script para poblar automáticamente estas colecciones?**
