# 🔧 Troubleshooting: Error al Cargar Solicitudes desde Firebase

## Problema Identificado

**Error:** "Error al cargar solicitudes" en ClientRequestsView y TechnicianAlertsView

**Causa raíz:** Las reglas de seguridad de Firestore no tenían configurada la colección `service_requests`.

## ✅ Solución Aplicada

### 1. **Reglas de Firestore Actualizadas** ⭐ CRÍTICO

Se agregaron reglas de seguridad para `service_requests/` en [firestore.rules](firestore.rules):

```javascript
// ========== Service Requests Collection ==========
match /service_requests/{requestId} {
  // Cliente y técnico pueden leer sus solicitudes
  allow read: if isAuthenticated() && 
                 (request.auth.uid == resource.data.clientId ||
                  request.auth.uid == resource.data.technicianId);
  
  // Solo clientes pueden crear solicitudes
  allow create: if isClient();
  
  // Cliente y técnico pueden actualizar
  allow update: if isAuthenticated() && 
                   (request.auth.uid == resource.data.clientId ||
                    request.auth.uid == resource.data.technicianId);
  
  // Solo el cliente puede eliminar su solicitud
  allow delete: if isAuthenticated() && 
                   request.auth.uid == resource.data.clientId;
}
```

### 2. **Logging Mejorado para Debug**

Se agregaron logs detallados en:

- **ServiceRequestService:**
  - `getClientRequests()`: Logs de userId, cantidad de documentos, errores de parseo
  - `getTechnicianRequests()`: Logs de techId, filtros, errores de stream
  
- **ClientRequestsView:**
  - Muestra el error completo cuando `snapshot.hasError`
  - Print en consola para debug
  
- **TechnicianAlertsView:**
  - Muestra el error completo cuando `snapshot.hasError`
  - Print en consola para debug

## 📋 Pasos para Aplicar la Solución

### Paso 1: Desplegar Reglas de Firestore

```powershell
# Navegar al directorio del proyecto
cd d:\Proyectos\TEKU\teku

# Desplegar reglas actualizadas a Firebase
firebase deploy --only firestore:rules
```

**Importante:** Sin este paso, las solicitudes seguirán fallando con error de permisos.

### Paso 2: Verificar Despliegue

1. Abre Firebase Console: https://console.firebase.google.com
2. Selecciona tu proyecto TEKU
3. Ve a **Firestore Database → Rules**
4. Verifica que aparezca la sección `service_requests`

### Paso 3: Probar la Aplicación

1. Reinicia la app (hot restart completo)
2. Navega a "Mis Pedidos" (cliente) o "Avisos" (técnico)
3. Verifica los logs en la consola:

```
🔍 [ServiceRequestService] Obteniendo solicitudes para cliente: abc123
📦 [ServiceRequestService] Documentos recibidos: 3
✅ [ServiceRequestService] Documento parseado: doc1
✅ [ServiceRequestService] Documento parseado: doc2
✅ [ServiceRequestService] Documento parseado: doc3
```

### Paso 4: Si Aún Hay Errores

Revisa los logs detallados en la consola para identificar el problema específico:

**Error de permisos:**
```
❌ [ServiceRequestService] Error en stream: [cloud_firestore/permission-denied]
```
→ Las reglas no se desplegaron correctamente

**Error de parseo:**
```
❌ [ServiceRequestService] Error parseando doc abc123: type 'Null' is not a subtype...
Data: {clientId: "123", ...}
```
→ Datos en formato incorrecto en Firestore

**Error de índice:**
```
❌ [ServiceRequestService] Error en stream: [cloud_firestore/failed-precondition] 
The query requires an index...
```
→ Crear índice compuesto (ver sección siguiente)

## 🔍 Verificación de Datos en Firestore

Asegúrate que los documentos en `service_requests/` tengan esta estructura mínima:

```json
{
  "clientId": "string",
  "technicianId": "string",
  "subject": "string",
  "status": "request_sent",
  "serviceType": "emergency",
  "problemDescription": "string",
  "photos": [],
  "addressSnapshot": {
    "alias": "Casa",
    "street": "Av. Principal 123",
    "district": "San Isidro",
    "coordinates": {
      "latitude": -12.1234,
      "longitude": -77.5678
    }
  },
  "pricing": {
    "baseReference": 50.0,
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
  "createdAt": Timestamp,
  "updatedAt": Timestamp
}
```

## 🔥 Comandos Útiles de Firebase CLI

```powershell
# Ver reglas actuales
firebase firestore:rules list

# Validar reglas sin desplegar
firebase deploy --only firestore:rules --dry-run

# Ver logs de Firestore en tiempo real
firebase firestore:logs

# Resetear emuladores de Firestore (para pruebas locales)
firebase emulators:start --only firestore
```

## 📊 Índices Compuestos (Si es Necesario)

Si recibes error de índice faltante, Firebase te dará un link directo para crearlo. También puedes crear índices manualmente:

### Para Cliente (clientId + createdAt):
```
Collection: service_requests
Fields indexed:
  - clientId (Ascending)
  - createdAt (Descending)
Query scope: Collection
```

### Para Técnico (technicianId + createdAt):
```
Collection: service_requests
Fields indexed:
  - technicianId (Ascending)
  - createdAt (Descending)
Query scope: Collection
```

**Crear índices:**
1. Firebase Console → Firestore Database → Indexes
2. Click "Create Index"
3. Configurar campos según arriba
4. Esperar a que el índice se construya (puede tomar minutos)

## 🎯 Checklist de Verificación

- [ ] Reglas de Firestore desplegadas con `firebase deploy --only firestore:rules`
- [ ] Reglas incluyen sección `service_requests`
- [ ] App reiniciada completamente (hot restart, no hot reload)
- [ ] Usuario autenticado correctamente
- [ ] Documentos en Firestore tienen `clientId` y `technicianId` correctos
- [ ] Logs muestran "Obteniendo solicitudes para cliente: [userId]"
- [ ] Si hay error de índice, índice creado en Firebase Console
- [ ] Datos tienen estructura correcta según FIRESTORE_SERVICE_REQUEST_MAPPING.md

## 📝 Logs Típicos Exitosos

**Cliente cargando solicitudes:**
```
🔍 [ServiceRequestService] Obteniendo solicitudes para cliente: abc123
📦 [ServiceRequestService] Documentos recibidos: 2
✅ [ServiceRequestService] Documento parseado: req_001
✅ [ServiceRequestService] Documento parseado: req_002
```

**Técnico cargando solicitudes:**
```
🔍 [ServiceRequestService] Obteniendo solicitudes para técnico: tech456
📦 [ServiceRequestService] Documentos recibidos: 5
✅ [ServiceRequestService] Documento parseado: req_003
✅ [ServiceRequestService] Documento parseado: req_004
...
```

**Sin solicitudes (comportamiento normal):**
```
🔍 [ServiceRequestService] Obteniendo solicitudes para cliente: abc123
📦 [ServiceRequestService] Documentos recibidos: 0
```

## 🚨 Errores Comunes y Soluciones

### Error: Permission Denied
**Causa:** Reglas no desplegadas o incorrectas
**Solución:** `firebase deploy --only firestore:rules`

### Error: Index Required
**Causa:** Query necesita índice compuesto
**Solución:** Crear índice en Firebase Console (Firebase te dará el link)

### Error: Null is not a subtype of String
**Causa:** Datos en formato incorrecto
**Solución:** Verificar estructura de datos en Firestore

### Error: User not authenticated
**Causa:** Usuario no logueado o token expirado
**Solución:** Hacer logout/login nuevamente

### No muestra solicitudes pero no hay error
**Causa:** Filtros incorrectos o solicitudes en estado diferente
**Solución:** Verificar estados con `isActive`, `isFinished`

---

**Última actualización:** 17 de febrero de 2026
