# API_MASTER.md

# Proyecto Álbum de Figuritas

Versión: 1.0

Backend: GoLang

Frontend: Flutter

Base de Datos: PostgreSQL

Cache / Queue: Redis

---

# AUTENTICACIÓN

## POST /login

Autenticación de usuario.

### Request

{
  "email": "user@mail.com",
  "password": "123456"
}

### Response

{
  "access_token": "jwt",
  "refresh_token": "jwt"
}

### Errores

INVALID_CREDENTIALS
TENANT_NOT_FOUND

---

## POST /refresh

Genera nuevo access token.

### Request

{
  "refresh_token": "jwt"
}

### Response

{
  "access_token": "jwt"
}

---

# BOOTSTRAP

## GET /bootstrap

Obtiene información básica para inicializar la aplicación.

### Requiere JWT

### Response

{
  "user": {},
  "current_tenant": {},
  "server_time": "2026-06-03T12:00:00Z"
}

---

# ME

## GET /me

Obtiene información completa del usuario autenticado.

### Requiere JWT

### Response

{
  "user": {},
  "current_tenant_id": 1,
  "role": "admin",
  "tenants": []
}

---

# PROFILE

## GET /profile

Obtiene perfil del usuario.

### Requiere JWT

### Response

{
  "id": 14,
  "name": "Juan",
  "email": "juan@mail.com",
  "username": "JuanCruz",
  "photo_url": "",
  "avatar_url": "",
  "language_code": "es",
  "coins": 1200
}

---

## PUT /profile

Actualiza perfil.

### Requiere JWT

### Request

{
  "username": "JuanCruz",
  "photo_url": "",
  "avatar_url": "",
  "language_code": "es"
}

### Response

{
  "message": "profile updated"
}

---

# ÁLBUM

## GET /album

Obtiene estado del álbum.

### Requiere JWT

### Datos obtenidos desde JWT

user_id
tenant_id

### Response

{
  "owned": [],
  "duplicates": [],
  "pasted": [],
  "progress": 43
}

---

# TIENDA

## GET /store

Obtiene packs disponibles para compra.

### Requiere JWT

### Datos obtenidos desde JWT

tenant_id

### Response

[
  {
    "id": 1,
    "title": "Pack Básico",
    "pack_quantity": 1,
    "price_usd": 0.99
  }
]


---

## POST /store/buy

Compra paquetes.

### Requiere JWT

### Datos obtenidos desde JWT

user_id
tenant_id


### Request

{
  "pack_quantity": 5
}


### Response

{
  "success": true,
  "message": "Compraste 5 packs"
}


---

# PACKS

## GET /my-packs

Obtiene cantidad de packs sin abrir.

### Requiere JWT

### Datos obtenidos desde JWT

user_id
tenant_id


### Response

{
  "count": 8
}


---

## POST /open-pack

Abre un pack.

### Requiere JWT

### Datos obtenidos desde JWT

user_id
tenant_id


### Request

{}


### Response

{
  "success": true,
  "message": "pack enviado a apertura"
}


### Funcionamiento

1. Descuenta pack.
2. Genera Job Redis.
3. Worker procesa apertura.

### Cola

game_queue


### Job

OPEN_PACK


---

# TENANTS

## GET /my-tenants

Obtiene tenants del usuario.

### Requiere JWT

### Response

[
  {
    "tenant_id": 1,
    "name": "Test Tenant",
    "role": "admin",
    "is_default": true
  }
]


---

## POST /switch-tenant

Cambia tenant activo.

### Requiere JWT

### Request

{
  "tenant_id": 3
}


### Response

{
  "access_token": "jwt",
  "refresh_token": "jwt"
}


### Flujo

1. Cambia tenant en Redis.
2. Genera nuevos tokens.
3. Frontend ejecuta bootstrap nuevamente.

---

# ENDPOINTS TÉCNICOS

## GET /test-pack

Uso interno de desarrollo.

### Acción

Genera Job:

OPEN_PACK_TEST

---

## GET /test-pack-batch

Uso interno de desarrollo.

### Parámetro

count

Ejemplo:

GET /test-pack-batch?count=50


### Acción

Genera múltiples jobs:

OPEN_PACK_TEST

---

# DEUDA TÉCNICA ACTUAL

## Prioridad Alta

### Home Dashboard

Crear endpoint agregador:

GET /home-dashboard


Objetivo:

Reducir requests desde Flutter.

### Respuesta propuesta


{
  "user": {},
  "tenant": {},
  "packs": 8,
  "album": {
    "pasted": 432,
    "total": 600
  },
  "notifications": 3
}


---

## Prioridad Media

### Store Buy

Mover lógica de compra a UseCase.

Actualmente parte de la lógica está en Handler.

---

### Open Pack

Mover lógica de apertura a UseCase.

Actualmente parte de la lógica está en Handler.

---

### Documentación

Completar DTOs reales de:


BootstrapResponse
BootstrapTenant
MeUser
TenantBootstrap
ProfileResponse

