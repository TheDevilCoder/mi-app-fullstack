ROADMAP GENERAL DEL PROYECTO
Estado actual
Backend

Implementado:

Login
Refresh Token
Registro de usuarios
Recupero de contraseña
Bootstrap
Me
Profile
Multi Tenant
Switch Tenant
Store
Compra de Packs
Apertura de Packs
Inventario de Packs
Álbum
Cola Redis
Jobs de apertura
Base de datos

Implementado:

users
tenants
user_tenants
figuritas
albums
packs
pack_drops
user_album_items
user_inventory_items
user_packs
store_pack_options
login_history
pack_open_history
pack_open_rewards
FASE 1
Saneamiento técnico

Objetivo:

Eliminar deuda técnica antes de seguir agregando funcionalidades.

1.1 Documentación API

Crear:

docs/API_MASTER.md

Documentar:

endpoint
request
response
auth requerida
observaciones

Estado:

En progreso.

1.2 Documentación deuda técnica

Crear:

docs/TECH_DEBT.md

Documentar:

handlers MVP
user_id hardcodeado
tenant_id hardcodeado
endpoints viejos
cosas pendientes de refactor

Estado:

Pendiente.

1.3 Migración completa a JWT

Corregir:

Album

Actualmente:

GET /album?user_id=14&tenant_id=1

Debe usar:

JWT
Store

Actualmente:

tenantID := 1

Debe salir del JWT.

Open Pack

Actualmente:

user_id
tenant_id

vienen por body.

Deben salir del JWT.

My Packs

Actualmente:

userID := 14
tenantID := 1

Debe salir del JWT.

Compra Store

Actualmente:

user_id
tenant_id

por body.

Debe salir del JWT.

FASE 2
Home principal

Objetivo:

Construir la pantalla principal definitiva.

Header

Mostrar:

Avatar

Nickname

Estado

Ranking

Monedas

Cantidad de packs

Cantidad pegadas

Notificaciones

Configuración

Logout

Carrusel central

Pantallas:

Mis Figus
Álbum
Tienda
Solicitudes
Comunidad
Footer sincronizado

Iconos:

🃏 Mis Figus

📖 Álbum

🛒 Tienda

🔔 Solicitudes

👥 Comunidad

FASE 3
Bootstrap real

Objetivo:

Que Home cargue una sola vez.

Endpoint:

GET /bootstrap

Debe devolver:

Usuario

Tenant

Configuración

Packs

Monedas

Progreso álbum

Notificaciones

Ranking

Todo en una sola llamada.

FASE 4
Mis Figus

Objetivo:

Inventario real.

Secciones:

Pegadas

Figuritas ya pegadas.

Disponibles

Figuritas NO pegadas.

Estas son las que pueden intercambiarse.

Importante:

NO existen "repetidas".

Concepto correcto:

Una figurita:

puede estar pegada
puede estar disponible

Si vuelve a salir en otro pack:

entonces aparece una segunda copia disponible.

FASE 5
Álbum

Objetivo:

Álbum visual.

Mostrar:

Colecciones

Páginas

Categorías

Progreso

Rarezas

Filtros

FASE 6
Tienda

Objetivo:

Tienda visual.

Mostrar:

Packs disponibles

Promociones

Ofertas

Monedas

Compra real

FASE 7
Sistema de intercambio

Objetivo:

Core del juego.

Publicar intercambio

Ofrezco:

figurita X

Busco:

figurita Y
Solicitudes

Enviar solicitud

Aceptar

Rechazar

Cancelar

Auto cancelación

Configuración usuario:

✓ cancelar solicitudes automáticamente

FASE 8
Comunidad

Objetivo:

Encontrar usuarios.

Mostrar:

Usuarios conectados

Ranking

Última actividad

Colecciones completas

FASE 9
Ranking

Objetivo:

Gamificación.

Ranking global

Ranking por tenant

Ranking semanal

Ranking mensual

FASE 10
Notificaciones

Objetivo:

Actividad en tiempo real.

Nuevos packs

Intercambios

Solicitudes

Logros

Eventos

FASE 11
Configuración usuario

Objetivo:

Pantalla completa de preferencias.

Datos personales

Idioma

Avatar

Foto

Configuraciones

✓ auto pegar álbum

✓ cancelar solicitudes repetidas

✓ animaciones

✓ sonidos

✓ efectos

Mis tenants

Cambio tenant

Logout

FASE 12
Administración

Objetivo:

Herramientas para operadores.

Gestión tenants

Gestión packs

Gestión figuritas

Gestión drops

Gestión promociones

Moderación

PRIORIDAD INMEDIATA
Ahora
API_MASTER.md
TECH_DEBT.md
Migración JWT completa
Después
Bootstrap enriquecido
Home definitiva
Mis Figus
Álbum