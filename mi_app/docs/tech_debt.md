# TECH DEBT

## DEUDA TÉCNICA ACTUAL

### AUTH

* TokenStorage.getAccessTokenSyncSafe() devuelve null.
* GoRouter no puede saber correctamente si el usuario está logueado.
* Revisar persistencia de sesión en Flutter Web.

---

### ALBUM

Endpoint:

GET /album

Problema:

Actualmente recibe:

* user_id
* tenant_id

por querystring.

Debe obtenerlos desde JWT.

Estado:
PENDIENTE

---

### STORE

Endpoint:

GET /store

Problema:

Actualmente:

tenantID := 1

hardcodeado.

Debe salir del JWT.

Estado:
PENDIENTE

---

### STORE BUY

Endpoint:

POST /store/buy

Problema:

Actualmente recibe:

* user_id
* tenant_id

por body.

Debe salir del JWT.

Estado:
PENDIENTE

---

### OPEN PACK

Endpoint:

POST /open-pack

Problema:

Actualmente recibe:

* user_id
* tenant_id

por body.

Debe salir del JWT.

Estado:
PENDIENTE

---

### MY PACKS

Endpoint:

GET /my-packs

Problema:

Actualmente:

userID := 14
tenantID := 1

hardcodeados.

Debe salir del JWT.

Estado:
PENDIENTE

---

### HOME

No existe endpoint agregado para Home.

Actualmente la información está dispersa entre:

* /bootstrap
* /my-packs
* /album
* futuras notificaciones

Se recomienda crear:

GET /home-dashboard

o ampliar:

GET /bootstrap

Estado:
PENDIENTE

---

### INVENTARIO

Revisar modelo conceptual.

Actualmente se habla de:

* pasted
* owned
* duplicate

Definición funcional acordada:

Una figurita puede:

* estar pegada
* estar disponible para intercambio

Las disponibles son las NO pegadas.

Estado:
PENDIENTE REFACTOR FUNCIONAL

---

### OPEN PACK

Actualmente usa:

OPEN_PACK_TEST

y endpoints de prueba.

Revisar cuando se implemente apertura definitiva.

Estado:
PENDIENTE

---

### DOCUMENTACION

Falta Swagger/OpenAPI.

Actualmente existe:

API_MASTER.md

Estado:
PENDIENTE
