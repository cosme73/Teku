# 🔐 Crear Usuario Administrador en Firebase

## Método 1: Firebase Console (Recomendado)

### Paso 1: Crear usuario en Authentication

1. Ve a **Firebase Console** → Tu proyecto TEKU
2. Click en **Authentication** → **Users**
3. Click en **Add user**
4. Completa:
   - **Email:** `admin@teku.com` (o el que prefieras)
   - **Password:** `Admin123456` (cámbiala luego por seguridad)
5. Click **Add user**
6. **COPIA EL UID** que se generó (ejemplo: `abc123xyz...`)

### Paso 2: Crear documento en Firestore

1. Ve a **Firestore Database** → **Data**
2. Click en la colección **`users`** (créala si no existe)
3. Click **Add document**
4. Configura:
   - **Document ID:** Pega el **UID** del paso anterior
   - **Fields:** Agrega estos campos:

```
uid: abc123xyz... (el mismo UID)
email: admin@teku.com
fullName: Administrador TEKU
phone: +51999999999
role: admin
photoURL: https://i.pravatar.cc/150?img=68
status: active
trustScore: 1.0
createdAt: [Click "Add field" → Type: timestamp → Generate server timestamp]
updatedAt: [Click "Add field" → Type: timestamp → Generate server timestamp]
```

### Estructura del documento:

| Campo | Tipo | Valor |
|-------|------|-------|
| `uid` | string | (El UID copiado) |
| `email` | string | admin@teku.com |
| `fullName` | string | Administrador TEKU |
| `phone` | string | +51999999999 |
| `role` | string | **admin** |
| `photoURL` | string | https://i.pravatar.cc/150?img=68 |
| `status` | string | active |
| `trustScore` | number | 1.0 |
| `createdAt` | timestamp | (servidor) |
| `updatedAt` | timestamp | (servidor) |

5. Click **Save**

---

## Método 2: JSON Directo (Copiar/Pegar)

Si prefieres usar el modo JSON:

1. En Firestore, click en **`users`** → **Add document**
2. En "Document ID" pega el UID del usuario
3. Click en **{ } Start in JSON mode**
4. Pega esto (reemplaza `TU_UID_AQUI` con el UID real):

```json
{
  "uid": "TU_UID_AQUI",
  "email": "admin@teku.com",
  "fullName": "Administrador TEKU",
  "phone": "+51999999999",
  "role": "admin",
  "photoURL": "https://i.pravatar.cc/150?img=68",
  "status": "active",
  "trustScore": 1.0,
  "createdAt": {
    "__datatype__": "timestamp",
    "value": {
      "seconds": 1738022400,
      "nanoseconds": 0
    }
  },
  "updatedAt": {
    "__datatype__": "timestamp",
    "value": {
      "seconds": 1738022400,
      "nanoseconds": 0
    }
  }
}
```

---

## Probar el Acceso

1. **Ejecuta la app:** `flutter run -d windows`
2. **Inicia sesión** con:
   - Email: `admin@teku.com`
   - Password: `Admin123456`
3. Deberías ser redirigido automáticamente al **Panel de Administración**
4. Ahí podrás usar el seeder para poblar la BD

---

## 🛡️ Reglas de Seguridad Firestore

Para proteger que solo admins puedan crear técnicos, actualiza tus reglas:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Funciones auxiliares
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isAdmin() {
      return isAuthenticated() && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    function isTechnician() {
      return isAuthenticated() && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'technician';
    }
    
    function isClient() {
      return isAuthenticated() && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'client';
    }
    
    // Colección de usuarios
    match /users/{userId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated() && request.auth.uid == userId;
      allow update: if isAuthenticated() && (request.auth.uid == userId || isAdmin());
      allow delete: if isAdmin();
    }
    
    // Colección de técnicos
    match /technicians/{technicianId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated() && (request.auth.uid == technicianId || isAdmin());
      allow update: if isAuthenticated() && (request.auth.uid == technicianId || isAdmin());
      allow delete: if isAdmin();
    }
    
    // Colección de clientes
    match /clients/{clientId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated() && (request.auth.uid == clientId || isAdmin());
      allow update: if isAuthenticated() && (request.auth.uid == clientId || isAdmin());
      allow delete: if isAdmin();
    }
    
    // Servicios (solo admin puede crear/modificar)
    match /services/{serviceId} {
      allow read: if true; // Público
      allow write: if isAdmin();
    }
    
    // Ads (solo admin)
    match /ads/{adId} {
      allow read: if true; // Público
      allow write: if isAdmin();
    }
    
    // Resto de colecciones (requests, reviews, etc)
    match /requests/{requestId} {
      allow read: if isAuthenticated();
      allow create: if isClient();
      allow update: if isAuthenticated();
    }
    
    match /reviews/{reviewId} {
      allow read: if isAuthenticated();
      allow create: if isClient();
      allow update: if request.auth.uid == resource.data.clientId;
    }
  }
}
```

### Copiar reglas a Firebase:

1. Ve a **Firestore Database** → **Rules**
2. Pega las reglas de arriba
3. Click **Publish**

---

## ✅ Verificación

Después de crear el admin:

- ✅ Usuario existe en Authentication
- ✅ Documento existe en `users` collection
- ✅ Campo `role` = `"admin"`
- ✅ Login redirige al Panel de Administración
- ✅ Seeder funciona sin errores de permisos

---

## 🔒 Seguridad Adicional

### Cambiar contraseña del admin:

1. Ve a **Authentication** → **Users**
2. Click en el usuario admin
3. Click **⋮** → **Reset password**
4. Usa una contraseña segura

### Limitar acceso por IP (opcional):

En **Firebase Console** → **App Check** puedes configurar restricciones adicionales.

---

## ❓ Troubleshooting

### "Permission denied" al poblar

- Verifica que el usuario tenga `role: "admin"` en Firestore
- Verifica que las reglas de seguridad permitan admin
- Cierra sesión y vuelve a iniciar

### No redirige al panel de admin

- Verifica que `AuthWrapper` incluye el caso `'admin'`
- Cierra la app y vuelve a abrirla
- Revisa la consola para ver errores

---

¡Listo! Ahora tienes un sistema completo de administración protegido 🔐
