# Módulo de Autenticación

## Responsabilidades

- Registro de usuarios (técnicos y clientes)
- Inicio de sesión con email/password
- Selección de rol (técnico/cliente)
- Recuperación de contraseña
- Gestión de sesión con Firebase Auth

## Archivos

- `presentation/` - Vistas (login, register, role_selection)
- `data/` - Modelos y repositorios de usuario

## Flujo

1. Usuario ingresa email/password
2. Firebase Auth valida credenciales
3. Se verifica el rol en Firestore (`users` collection)
4. Redirige a home según rol:
   - `tecnico` → `/tecnico/home`
   - `cliente` → `/cliente/home`
