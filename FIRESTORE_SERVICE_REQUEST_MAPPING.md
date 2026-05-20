# Mapeo de Datos: ServiceRequest en Firestore

## 📋 Estructura de Datos al Crear una Solicitud

### Colección: `service_requests/`

Cuando se crea una nueva solicitud mediante `ServiceRequestService.createServiceRequest()`, se guarda el siguiente documento en Firestore:

```javascript
{
  // ====== IDENTIFICADORES ======
  "clientId": "string",           // ID del cliente (usuario)
  "technicianId": "string",       // ID del técnico seleccionado
  
  // ====== INFORMACIÓN BÁSICA ======
  "subject": "string",            // Título/asunto del problema (ej: "Fuga de agua en baño")
  "status": "request_sent",       // Estado inicial según modelo TEKU
  "serviceType": "string",        // "emergency" | "scheduled"
  "problemDescription": "string", // Descripción detallada del problema
  
  // ====== EVIDENCIAS ======
  "photos": ["url1", "url2"],     // Array de URLs de fotos (Appwrite Storage)
                                  // Puede estar vacío: []
  
  // ====== UBICACIÓN ======
  "addressSnapshot": {
    "alias": "string",            // "Casa", "Trabajo", "Local comercial"
    "street": "string",           // "Av. Principal 123"
    "district": "string",         // "San Isidro"
    "coordinates": {
      "latitude": 0.0,            // double
      "longitude": 0.0            // double
    }
  },
  
  // ====== PROGRAMACIÓN (solo para serviceType: 'scheduled') ======
  "scheduledDate": "2026-02-10",  // string | null (formato ISO date)
  "scheduledTime": "10:00",       // string | null (formato HH:mm)
  
  // ====== PRECIOS ======
  "pricing": {
    "baseReference": 50.0,        // double - Tarifa base ingresada por cliente
    "initialQuote": null,         // double | null - Primera cotización (técnico)
    "updatedQuote": null,         // double | null - Cotización ajustada
    "finalAmount": null,          // double | null - Monto final cobrado
    "minimumChargeApplied": false // bool - Si se aplicó cargo mínimo
  },
  
  // ====== HISTORIAL DE COTIZACIONES ======
  "quoteHistory": [],             // Array vacío inicialmente
  // Estructura cuando se agregan cotizaciones:
  // [
  //   {
  //     "type": "initial" | "updated" | "final",
  //     "amount": 50.0,
  //     "message": "Descripción de la cotización",
  //     "createdAt": Timestamp
  //   }
  // ]
  
  // ====== TIMESTAMPS DE FASES ======
  "acceptedAt": null,             // Timestamp | null - Cuando cliente acepta
  "startedAt": null,              // Timestamp | null - Cuando técnico llega/inicia
  "completedAt": null,            // Timestamp | null - Cuando se completa
  
  // ====== CANCELACIÓN ======
  "cancellation": null,           // Map | null
  // Estructura si se cancela:
  // {
  //   "cancelledBy": "client" | "technician",
  //   "reason": "string",
  //   "penaltyApplied": false
  // }
  
  // ====== METADATOS ======
  "createdAt": Timestamp,         // Fecha de creación
  "updatedAt": Timestamp          // Última actualización
}
```

## 🔄 Ciclo de Vida de los Datos

### 1️⃣ **Creación Inicial** (status: `request_sent`)
```dart
ServiceRequestService.createServiceRequest(
  clientId: "user123",
  technicianId: "tech456",
  subject: "Fuga de agua",
  problemDescription: "Se está filtrando agua...",
  address: AddressSnapshot(...),
  serviceType: "emergency",
  baseReference: 50.0,
  photoFiles: [file1, file2], // Opcional
);
```

**Resultado en Firestore:**
- ✅ `clientId`, `technicianId`, `subject`, `problemDescription` guardados
- ✅ `status = "request_sent"`
- ✅ `photos = []` o `["url1", "url2"]` si hay fotos
- ✅ `pricing.baseReference = 50.0`
- ✅ `createdAt`, `updatedAt` con fecha actual
- ⚪ `acceptedAt`, `startedAt`, `completedAt` = null
- ⚪ `pricing.initialQuote` = null (hasta que técnico cotice)

### 2️⃣ **Técnico Envía Cotización** (status: `quoted`)
```dart
// Actualización del documento:
{
  "status": "quoted",
  "pricing": {
    "baseReference": 50.0,
    "initialQuote": 80.0,        // ✅ Nuevo
    ...
  },
  "quoteHistory": [
    {
      "type": "initial",
      "amount": 80.0,
      "message": "Requiere cambio de tubería",
      "createdAt": Timestamp
    }
  ],
  "updatedAt": Timestamp
}
```

### 3️⃣ **Cliente Acepta** (status: `accepted`)
```dart
{
  "status": "accepted",
  "acceptedAt": Timestamp,       // ✅ Se registra momento de aceptación
  "updatedAt": Timestamp
}
```

### 4️⃣ **Técnico Llega/Diagnóstico** (status: `diagnosing`)
```dart
{
  "status": "diagnosing",
  "startedAt": Timestamp,        // ✅ Se registra inicio de servicio
  "updatedAt": Timestamp
}
```

### 5️⃣ **Ejecución Confirmada** (status: `execution_confirmed`)
```dart
{
  "status": "execution_confirmed",
  "updatedAt": Timestamp
}
```

### 6️⃣ **Servicio Completado** (status: `completed`)
```dart
{
  "status": "completed",
  "completedAt": Timestamp,      // ✅ Se registra finalización
  "pricing": {
    "baseReference": 50.0,
    "initialQuote": 80.0,
    "updatedQuote": 95.0,        // Si hubo ajuste
    "finalAmount": 95.0,         // ✅ Monto final cobrado
    "minimumChargeApplied": false
  },
  "updatedAt": Timestamp
}
```

## 📊 Tipos de Datos Firestore

| Campo Firebase | Tipo Dart | Tipo Firestore | Nullable |
|----------------|-----------|----------------|----------|
| `clientId` | String | string | No |
| `technicianId` | String | string | No |
| `subject` | String | string | No |
| `status` | String | string | No |
| `serviceType` | String | string | No |
| `problemDescription` | String | string | No |
| `photos` | List<String> | array | No (puede estar vacío) |
| `addressSnapshot` | Map | map | No |
| `scheduledDate` | String? | string | Sí |
| `scheduledTime` | String? | string | Sí |
| `pricing` | Map | map | No |
| `pricing.baseReference` | double | number | No |
| `pricing.initialQuote` | double? | number | Sí |
| `pricing.updatedQuote` | double? | number | Sí |
| `pricing.finalAmount` | double? | number | Sí |
| `pricing.minimumChargeApplied` | bool | boolean | No |
| `quoteHistory` | List<Map> | array | No (puede estar vacío) |
| `acceptedAt` | DateTime? | timestamp | Sí |
| `startedAt` | DateTime? | timestamp | Sí |
| `completedAt` | DateTime? | timestamp | Sí |
| `cancellation` | Map? | map | Sí |
| `createdAt` | DateTime | timestamp | No |
| `updatedAt` | DateTime | timestamp | No |

## 🎯 Estados TEKU y Campos Relacionados

| Estado | Campos que se Actualizan |
|--------|-------------------------|
| `request_sent` | `createdAt`, `updatedAt` (inicial) |
| `quoted` | `pricing.initialQuote`, `quoteHistory`, `updatedAt` |
| `accepted` | `acceptedAt`, `updatedAt` |
| `diagnosing` | `startedAt`, `updatedAt` |
| `price_adjustment_required` | `pricing.updatedQuote`, `quoteHistory`, `updatedAt` |
| `execution_confirmed` | `updatedAt` |
| `completed` | `completedAt`, `pricing.finalAmount`, `updatedAt` |
| `cancelled_*` | `cancellation` (map completo), `updatedAt` |

## ⚠️ Consideraciones Importantes

### 1. **Nullable vs Non-Nullable**
- ✅ **Siempre presentes**: `clientId`, `technicianId`, `subject`, `status`, `serviceType`, `createdAt`, `updatedAt`
- ⚪ **Opcionales desde inicio**: `scheduledDate`, `scheduledTime` (solo para programados)
- ⚪ **Poblados progresivamente**: `acceptedAt`, `startedAt`, `completedAt`, `pricing.initialQuote`

### 2. **Arrays Vacíos vs Null**
- `photos`: Array vacío `[]` si no hay fotos (NUNCA null)
- `quoteHistory`: Array vacío `[]` inicialmente (NUNCA null)

### 3. **Timestamps en Firestore**
```dart
// Al guardar:
'createdAt': Timestamp.fromDate(DateTime.now())

// Al leer:
(data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now()
```

### 4. **Conversión de Números**
```dart
// Firestore puede devolver int o double
baseReference: (data['baseReference'] ?? 0.0).toDouble()
```

### 5. **Fotos en Appwrite**
- Las fotos se suben PRIMERO a Appwrite Storage
- Se obtienen URLs públicas
- URLs se guardan en array `photos` en Firestore
- Appwrite requiere: `requestId` (temporal) y `photoFile` (File)

## 📝 Ejemplo Completo de Creación

### Código:
```dart
final requestId = await ServiceRequestService().createServiceRequest(
  clientId: "abc123",
  technicianId: "tech456",
  subject: "Instalación de lavadora",
  problemDescription: "Requiero instalar lavadora nueva en segundo piso",
  address: AddressSnapshot(
    alias: "Casa",
    street: "Av. Principal 456",
    district: "Miraflores",
    coordinates: CoordinatesData(latitude: -12.1234, longitude: -77.5678),
  ),
  serviceType: "scheduled",
  baseReference: 80.0,
  scheduledDate: "2026-02-20",
  scheduledTime: "15:00",
  photoFiles: [File('path/to/photo.jpg')],
);
```

### Documento en Firestore:
```json
{
  "clientId": "abc123",
  "technicianId": "tech456",
  "subject": "Instalación de lavadora",
  "status": "request_sent",
  "serviceType": "scheduled",
  "problemDescription": "Requiero instalar lavadora nueva en segundo piso",
  "photos": [
    "https://cloud.appwrite.io/v1/storage/buckets/evidence/files/abc123/view"
  ],
  "addressSnapshot": {
    "alias": "Casa",
    "street": "Av. Principal 456",
    "district": "Miraflores",
    "coordinates": {
      "latitude": -12.1234,
      "longitude": -77.5678
    }
  },
  "scheduledDate": "2026-02-20",
  "scheduledTime": "15:00",
  "pricing": {
    "baseReference": 80.0,
    "initialQuote": null,
    "updatedQuote": null,
    "finalAmount": null,
    "minimumChargeApplied": false
  },
  "quoteHistory": [],
  "acceptedAt": null,
  "startedAt": null,
  "completedAt": null,
  "cancellation": null,
  "createdAt": "2026-02-17T10:30:00Z",
  "updatedAt": "2026-02-17T10:30:00Z"
}
```

## 🔍 Consultas Comunes

### Obtener solicitudes activas de un cliente:
```dart
_firestore
  .collection('service_requests')
  .where('clientId', isEqualTo: userId)
  .where('status', whereIn: [
    'request_sent', 'quoted', 'accepted', 
    'diagnosing', 'price_adjustment_required', 'execution_confirmed'
  ])
  .orderBy('createdAt', descending: true)
```

### Obtener solicitudes nuevas de un técnico:
```dart
_firestore
  .collection('service_requests')
  .where('technicianId', isEqualTo: techId)
  .where('status', isEqualTo: 'request_sent')
  .orderBy('createdAt', descending: true)
```

### Obtener historial completado:
```dart
_firestore
  .collection('service_requests')
  .where('clientId', isEqualTo: userId)
  .where('status', whereIn: ['completed', 'cancelled_after_diagnosis'])
  .orderBy('completedAt', descending: true)
```

---

**Última actualización:** 17 de febrero de 2026
