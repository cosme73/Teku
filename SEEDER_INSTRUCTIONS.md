# 🌱 Cómo Poblar la Base de Datos de TEKU

## Método Rápido (Recomendado)

### Paso 1: Ejecutar la App

```bash
flutter run -d windows
# o
flutter run -d chrome
```

### Paso 2: Acceder al Seeder

1. En la pantalla de selección de rol, verás un botón gris abajo: **"Poblar DB (Dev)"**
2. Haz clic en ese botón
3. Te llevará a la pantalla de administración

### Paso 3: Poblar Datos

1. Haz clic en el botón azul: **"Poblar Base de Datos"**
2. Espera 10-20 segundos (verás un indicador de carga)
3. Verás un mensaje de éxito con:
   - ✅ 3 técnicos creados
   - ✅ 6 categorías de servicios
   - ✅ 3 banners promocionales

### Paso 4: Probar

Regresa a la pantalla de inicio y prueba iniciar sesión con:

**Técnicos de prueba:**
- `carlos.mendoza@test.com` / `Test123456`
- `ana.lopez@test.com` / `Test123456`
- `roberto.silva@test.com` / `Test123456`

O registra tu propia cuenta de cliente.

---

## ✅ Qué Datos Se Crean

### 👥 Usuarios (users)
- 3 técnicos con perfiles completos
- Fotos de perfil automáticas
- Trust scores de 0.90-0.96

### 🛠️ Técnicos (technicians)
- **Carlos Mendoza** - Electricista (4.9★, 127 reseñas)
- **Ana López** - Plomería (4.8★, 98 reseñas)
- **Roberto Silva** - Carpintería (4.7★, 156 reseñas)

Con:
- Verificación de DNI ✓
- Portfolios
- Horarios
- Tarifas
- Ganancias

### 📦 Categorías (services)
1. Luz (Electricidad) - 🔌
2. Plomería - 💧
3. Madera (Carpintería) - 🪚
4. Pintura - 🎨
5. Limpieza - 🧹
6. Clima (A/C) - ❄️

### 🎯 Banners (ads)
1. "25% OFF primer servicio" (azul)
2. "Nuevas medidas de seguridad" (naranja)
3. "Especial de Verano" (morado)

---

## 🔄 Limpiar Datos

Si quieres volver a empezar:

1. Ve a la pantalla de administración (botón "Poblar DB")
2. Haz clic en **"Limpiar Datos de Prueba"** (botón rojo)
3. Confirma la acción
4. Vuelve a poblar si lo necesitas

**⚠️ IMPORTANTE:** Esto solo elimina datos de prueba (servicios, ads, técnicos). NO elimina tus usuarios reales registrados desde la app.

---

## 🏠 Ver el Home Dinámico

Una vez poblado:

1. **Registra una cuenta de cliente** (o usa una existente)
2. Inicia sesión
3. Verás en el home:
   - ✓ Grid de 6 categorías (datos de Firestore)
   - ✓ Carrusel de 3 técnicos (datos de Firestore)
   - ✓ 3 banners promocionales rotando (datos de Firestore)

Todo dinámico, nada hardcodeado! 🎉

---

## 🚨 Troubleshooting

### "Error: email-already-in-use"
Los técnicos ya existen. Simplemente usa las credenciales de prueba o limpia y vuelve a poblar.

### "No veo categorías/técnicos"
1. Verifica que se haya poblado exitosamente
2. Revisa la consola de Firebase → Firestore Database
3. Asegúrate de tener conexión a internet
4. Cierra la app y vuelve a abrirla

### "Permission denied"
Asegúrate de haber copiado las reglas de Firestore del archivo `firestore.rules` a Firebase Console.

---

## 📝 Próximos Pasos

Después de poblar:

1. ✅ Probar login/registro
2. ✅ Ver home dinámico
3. ✅ Navegar por categorías
4. ✅ Ver perfiles de técnicos
5. 🔜 Conectar búsqueda
6. 🔜 Implementar solicitudes
7. 🔜 Sistema de chat

---

## ⚠️ ANTES DE PRODUCCIÓN

**Elimina estos archivos:**
- `lib/features/auth/data/firestore_seeder.dart`
- `lib/features/admin/presentation/admin_seed_view.dart`

**Quita la ruta del router:**
```dart
// En app_router.dart, eliminar:
static const String adminSeed = '/admin/seed';
adminSeed: (context) => const AdminSeedView(),
```

**Quita el botón del RoleSelectionView:**
```dart
// Eliminar el TextButton "Poblar DB (Dev)"
```

---

¿Listo? Ejecuta `flutter run` y dale clic a **"Poblar DB (Dev)"** 🚀
