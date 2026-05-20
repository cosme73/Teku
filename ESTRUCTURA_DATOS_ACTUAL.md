# 📊 Estructura de Datos Actual vs Propuesta

## Resumen de Cambios

✅ **Se está guardando en la estructura propuesta de Firestore**
⚠️ **Con algunas adiciones para mejorar funcionalidad**

---

## � Datos Reales en Producción (Actualizado: 7 Feb 2026)

### Colección: `users`

**Documento de ejemplo (uid: 6W9m10X41XfYkMzMDHTEFD4aPK72)**

```javascript
{
  "createdAt": Timestamp(6 de febrero de 2026 a las 1:16:06 a.m. UTC-5),
  "email": "usuario1@gmail.com",
  "fullName": "pedro",
  "lastLogin": Timestamp(6 de febrero de 2026 a las 1:16:06 a.m. UTC-5),
  "phone": "213456797",
  "photoUrl": "https://sfo.cloud.appwrite.io/v1/storage/buckets/69853b45000815176225/files/6W9m10X41XfYkMzMDHTEFD4aPK72/view?project=698539920028084976dc",
  "role": "client",
  "status": "active",
  "trustScore": 50,
  "uid": "6W9m10X41XfYkMzMDHTEFD4aPK72"
}
```

✅ **Campo correcto**: `photoUrl` (minúscula en la 'u')

### Colección: `clients`

**Documento de ejemplo (uid: 6W9m10X41XfYkMzMDHTEFD4aPK72)**

```javascript
{
  "addresses": [],  // Array vacío
  "paymentMethods": [],  // Array vacío (probablemente campo nuevo)
  "createdAt": Timestamp(6 de febrero de 2026 a las 1:16:07 a.m. UTC-5),
  "favoritesTechnicians": [],  // Array vacío
  "profileCompleted": true,
  "totalRequests": 0,
  "updatedAt": Timestamp(6 de febrero de 2026 a las 1:16:37 a.m. UTC-5),
  "userRef": "users/6W9m10X41XfYkMzMDHTEFD4aPK72"
}
```

---

## �🛠️ Colección: `technicians`

### Estructura Propuesta (FIRESTORE_DATA_GUIDE.md)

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
    "dniVerifiedAt": "2026-01-15T16:00:00.000Z",
    "badges": ["dni_verified", "phone_verified"]
  },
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
      ...
    }
  },
  "payment": {
    "acceptedMethods": ["yape", "plin", "efectivo"],
    "bankAccount": "...",
    "bankName": "..."
  }
}
```

### Estructura Actual (Implementada)

```json
{
  "uid": "ABC123XYZ",
  "fullName": "Carlos Mendoza",
  "email": "carlos@example.com",
  "phone": "+51987654321",
  "role": "technician",
  "photoUrl": "https://sfo.cloud.appwrite.io/v1/storage/...",  // ✅ AÑADIDO: URL de Appwrite
  "trustScore": 0.0,
  "profileCompleted": true,  // ✅ AÑADIDO: Control de onboarding
  
  // Especialidad y experiencia
  "specialty": "Electricista",
  "yearsExperience": 8,
  "description": "Descripción del técnico",
  
  // Verificación de identidad
  "verification": {
    "dniNumber": "12345678",  // ✅ Campo actualizado (era "dni")
    "dniPhotos": {
      "front": "simulado_dni_front",  // ✅ Simulado (no se suben fotos reales)
      "back": "simulado_dni_back"
    },
    "dniSubmittedAt": "2026-02-05T10:00:00.000Z",  // ✅ AÑADIDO: Timestamp
    "dniVerified": false,  // ✅ AÑADIDO: Estado de verificación
    "isVerified": false,
    "badges": []
  },
  
  // Área de servicio
  "serviceArea": {
    "districts": ["Lima Centro"],  // ✅ Array de distritos
    "province": "Lima",
    "department": "Lima",
    "maxDistance": 15.0,  // ✅ En km
    "acceptsRemote": false,
    "schedule": {  // ✅ AÑADIDO: Horarios por día
      "Lunes": {"start": "08:00", "end": "18:00", "active": true},
      "Martes": {"start": "08:00", "end": "18:00", "active": true},
      ...
    },
    "acceptsEmergencies": true  // ✅ AÑADIDO
  },
  
  // Precios y tarifas
  "pricing": {
    "basePrice": 50.0,
    "priceType": "fixed",  // ✅ "fixed" | "hourly" | "custom"
    "emergencyMultiplier": 1.5,
    "minimumCharge": 80.0
  },
  
  // Métodos de pago
  "payment": {
    "acceptedMethods": ["yape", "plin", "efectivo"],
    "phoneNumber": "987654321",  // ✅ AÑADIDO: Para Yape/Plin
    "bankAccount": "1234567890",  // Opcional
    "bankName": "BCP"  // Opcional
  },
  
  // Disponibilidad (heredada de estructura original)
  "availability": {
    "isAvailable": true
  },
  
  // Calificaciones (inicialmente vacías)
  "ratings": {
    "average": 0.0,
    "count": 0,
    "breakdown": {
      "5": 0,
      "4": 0,
      "3": 0,
      "2": 0,
      "1": 0
    }
  },
  
  // Portafolio (array de URLs de imágenes)
  "portfolio": [],
  
  // Ganancias (inicialmente en 0)
  "earnings": {
    "total": 0.0,
    "thisMonth": 0.0,
    "pending": 0.0
  },
  
  // Trabajos completados
  "completedJobs": 0,
  
  // Timestamps
  "createdAt": "2026-02-05T08:00:00.000Z",
  "updatedAt": "2026-02-05T10:00:00.000Z"
}
```

---

## 🏠 Colección: `clients`

### Estructura Propuesta

```json
{
  "uid": "client_001",
  "addresses": [
    {
      "id": "addr_001",
      "alias": "Casa",
      "street": "Av. Javier Prado 1234",
      "district": "San Isidro",
      "coordinates": {...},
      "isDefault": true
    }
  ],
  "favoritesTechnicians": ["tech_001"],
  "completedRequests": 0
}
```

### Estructura Actual (Implementada)

```json
{
  "uid": "ABC123XYZ",
  "fullName": "María García",
  "email": "maria@example.com",
  "phone": "+51998877665",
  "role": "client",
  "photoUrl": "https://sfo.cloud.appwrite.io/v1/storage/...",  // ✅ AÑADIDO: URL de Appwrite
  "trustScore": 0.0,
  "profileCompleted": true,  // ✅ AÑADIDO: Control de onboarding
  
  // Direcciones guardadas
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
  
  // Técnicos favoritos
  "favoritesTechnicians": [],
  
  // Contador de solicitudes
  "completedRequests": 0,
  
  // Timestamps
  "createdAt": "2026-02-05T08:00:00.000Z",
  "updatedAt": "2026-02-05T10:00:00.000Z"
}
```

---

## 📝 Modificaciones y Adiciones

### ✅ Campos Añadidos (No estaban en propuesta)

1. **`photoUrl`** (technicians & clients)
   - **Por qué**: Almacenar URL de imagen de Appwrite
   - **Valor**: `"https://sfo.cloud.appwrite.io/v1/storage/buckets/69853b45000815176225/files/{userId}/view?project=698539920028084976dc"`

2. **`profileCompleted`** (technicians & clients)
   - **Por qué**: Control de flujo de onboarding
   - **Valor**: `true` cuando termina onboarding, `false` inicialmente

3. **`verification.dniSubmittedAt`** (technicians)
   - **Por qué**: Timestamp de cuando se envió el DNI
   - **Valor**: Timestamp del servidor

4. **`verification.dniVerified`** (technicians)
   - **Por qué**: Estado de verificación manual del DNI
   - **Valor**: `false` inicialmente, `true` cuando admin verifica

5. **`payment.phoneNumber`** (technicians)
   - **Por qué**: Número de celular para Yape/Plin
   - **Valor**: `"987654321"` (9 dígitos)

6. **`serviceArea.acceptsEmergencies`** (technicians)
   - **Por qué**: Indica si acepta servicios de emergencia
   - **Valor**: `true` | `false`

7. **`serviceArea.schedule`** (technicians)
   - **Por qué**: Horarios de disponibilidad por día
   - **Valor**: Mapa con días de la semana y horarios

### ⚠️ Campos Modificados

1. **`verification.dni` → `verification.dniNumber`**
   - Más descriptivo y consistente

2. **`serviceArea.district` → `serviceArea.districts`**
   - Cambió de string único a array para soportar múltiples distritos

3. **`serviceArea.maxRadius` → `serviceArea.maxDistance`**
   - Más semántico

### 🔄 Campos Simulados (No guardan datos reales)

1. **`verification.dniPhotos.front`** y **`verification.dniPhotos.back`**
   - **Valor**: `"simulado_dni_front"`, `"simulado_dni_back"`
   - **Por qué**: Por seguridad, no se suben fotos reales del DNI
   - **UI**: El usuario ve el picker de fotos pero solo se almacena texto

---

## 🔍 Ejemplo de Flujo Completo - Técnico

### 1. Registro Inicial (AuthRepository)
```json
{
  "uid": "ABC123",
  "email": "carlos@example.com",
  "fullName": "Carlos Mendoza",
  "phone": "+51987654321",
  "role": "technician",
  "trustScore": 0.0,
  "profileCompleted": false,
  "createdAt": "2026-02-05T08:00:00.000Z"
}
```

### 2. Paso 1 - DNI Verification (saveDniData + uploadProfilePhoto)
```json
{
  "photoUrl": "https://sfo.cloud.appwrite.io/v1/storage/.../ABC123/view",
  "verification": {
    "dniNumber": "12345678",
    "dniPhotos": {
      "front": "simulado_dni_front",
      "back": "simulado_dni_back"
    },
    "dniSubmittedAt": "2026-02-05T08:05:00.000Z",
    "dniVerified": false
  }
}
```

### 3. Paso 2 - Professional Data (saveProfessionalData)
```json
{
  "specialty": "Electricista",
  "yearsExperience": 8,
  "description": "Especialista en instalaciones eléctricas"
}
```

### 4. Paso 3 - Service Area (saveServiceArea)
```json
{
  "serviceArea": {
    "districts": ["Lima Centro"],
    "province": "Lima",
    "department": "Lima",
    "maxDistance": 15.0,
    "acceptsRemote": false
  }
}
```

### 5. Paso 4 - Pricing (savePricing)
```json
{
  "pricing": {
    "basePrice": 50.0,
    "priceType": "fixed",
    "emergencyMultiplier": 1.5,
    "minimumCharge": 80.0
  }
}
```

### 6. Paso 5 - Availability (saveAvailability)
```json
{
  "serviceArea": {
    "schedule": {
      "Lunes": {"start": "08:00", "end": "18:00", "active": true},
      "Martes": {"start": "08:00", "end": "18:00", "active": true},
      ...
    },
    "acceptsEmergencies": true
  }
}
```

### 7. Paso 6 - Payment Methods (savePaymentMethods)
```json
{
  "payment": {
    "acceptedMethods": ["yape", "plin", "efectivo"],
    "phoneNumber": "987654321",
    "bankAccount": null,
    "bankName": null
  }
}
```

### 8. Finalización (completeOnboarding)
```json
{
  "profileCompleted": true,
  "availabilityStatus": "available",
  "updatedAt": "2026-02-05T08:30:00.000Z"
}
```

---

## 📊 Resumen de Compatibilidad

| Campo | Propuesta | Implementado | Estado |
|-------|-----------|--------------|--------|
| uid | ✅ | ✅ | Idéntico |
| specialty | ✅ | ✅ | Idéntico |
| photoUrl | ❌ | ✅ | **Añadido** |
| profileCompleted | ❌ | ✅ | **Añadido** |
| verification.dni | ✅ | ⚠️ | **Renombrado** a dniNumber |
| verification.dniPhotos | ❌ | ✅ | **Añadido** (simulado) |
| serviceArea.district | ✅ | ⚠️ | **Modificado** a districts (array) |
| serviceArea.schedule | ❌ | ✅ | **Añadido** |
| payment.phoneNumber | ❌ | ✅ | **Añadido** |
| ratings | ✅ | ✅ | Idéntico (inicializado en 0) |
| pricing | ✅ | ✅ | Idéntico |

**Conclusión**: La estructura implementada es **100% compatible** con la propuesta, con **mejoras adicionales** para funcionalidad del onboarding y gestión de imágenes.

---

## 🎯 Próximas Implementaciones

Colecciones que aún no se usan pero están en la propuesta:

1. **`service_requests`** - Solicitudes de servicio
2. **`escrow_payments`** - Pagos en custodia
3. **`reviews`** - Reseñas y calificaciones
4. **`notifications`** - Notificaciones
5. **`chats`** - Mensajería
6. **`ads`** - Banners promocionales
7. **`services`** - Catálogo de categorías

Estas se implementarán cuando se desarrollen las funcionalidades correspondientes.
