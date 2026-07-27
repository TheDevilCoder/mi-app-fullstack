# TRADES_MASTER.md

# Proyecto Álbum de Figuritas
# Módulo: Intercambios (Trades)

Versión: 1.0

Backend: GoLang
Frontend: Flutter
Arquitectura: Clean Architecture por Feature


==================================================
1. OBJETIVO DEL MÓDULO
==================================================

Descripción general del sistema de intercambio entre usuarios.

Permite:

- Solicitar figuritas a otros usuarios.
- Recibir solicitudes.
- Proponer contraofertas.
- Confirmar intercambios.
- Cancelar solicitudes.
- Mantener historial completo.


==================================================
2. CONCEPTOS DEL NEGOCIO
==================================================

Trade:

Representa una negociación entre dos usuarios.

Participantes:

Usuario A:
- inicia solicitud

Usuario B:
- recibe solicitud


Una operación puede evolucionar:

Solicitud inicial
↓
Respuesta
↓
Contraoferta
↓
Confirmación
↓
Intercambio completado


==================================================
3. FLUJO COMPLETO
==================================================


CASO 1:

Usuario A mira las figuritas de Usuario B.

Selecciona:

Figurita #4


Genera:

Trade Request


Estado:

PENDING_RESPONSE


Usuario B recibe:


"A Juan le interesa tu figurita #4"


Acciones:

- Cancelar
- Elegir figurita


-----------------------------------------------


Usuario B acepta negociar.


Selecciona:

Figurita #10


Ahora:


Juan

[#4]

<---->

[#10]

Pepe


Estado:

PENDING_CONFIRMATION


Ambos deben aceptar.


-----------------------------------------------


Si ambos aceptan:

Estado:

COMPLETED


Se realiza:

- Quitar figurita A
- Quitar figurita B
- Agregar figurita A
- Agregar figurita B

Registrar log.


==================================================
4. ESTADOS DEL TRADE
==================================================


CREATED

Solicitud creada.


PENDING_RESPONSE

Esperando primera respuesta.


COUNTER_OFFER

Existe una propuesta de intercambio.


PENDING_CONFIRMATION

Ambas figuritas definidas.
Falta confirmación.


ACCEPTED

Aceptada.


COMPLETED

Intercambio realizado.


REJECTED

Usuario rechazó.


CANCELLED

Usuario canceló.


==================================================
5. LOG DE EVENTOS
==================================================

Todo cambio debe generar un evento.


Eventos:


TRADE_CREATED

TRADE_VIEWED

TRADE_ACCEPTED

TRADE_REJECTED

TRADE_CANCELLED

COUNTER_OFFER_CREATED

COUNTER_OFFER_ACCEPTED

COUNTER_OFFER_REJECTED

TRADE_COMPLETED


Nunca actualizar logs.
Solo INSERT.


==================================================
6. MODELO DE DATOS
==================================================


trade_requests


id

tenant_id

from_user_id

to_user_id

requested_figurita_id

offered_figurita_id

status

created_at

updated_at

completed_at



trade_logs


id

trade_id

event

performed_by_user_id

metadata

created_at


==================================================
7. REGLAS DE NEGOCIO
==================================================


- Un usuario no puede intercambiar consigo mismo.

- Solo se pueden ofrecer figuritas propias.

- No se puede completar un intercambio si falta confirmación.

- Una figurita intercambiada debe existir en inventario.

- La operación debe ser transaccional.


==================================================
8. BACKEND
==================================================


internal/trades/


handler/

usecase/

repository/

dto/

model/



Flujo:

Handler

↓

Usecase

↓

Repository



==================================================
9. ENDPOINTS
==================================================


POST /trades

Crear solicitud


GET /trades/sent

Solicitudes enviadas


GET /trades/received

Solicitudes recibidas


GET /trades/pending

Pendientes de confirmación


POST /trades/{id}/counter


POST /trades/{id}/accept


POST /trades/{id}/reject


GET /trades/{id}/history



==================================================
10. FRONTEND
==================================================


TradesScreen


Tabs:


1) Enviadas

2) Recibidas

3) Confirmar



==================================================
11. AUDITORIA
==================================================


El sistema debe permitir reconstruir:

- Cómo consiguió una figurita un usuario.
- Qué intercambios realizó.
- Qué solicitudes rechazó.
- Qué usuarios participaron.


==================================================
12. FUTURO
==================================================


Posibles extensiones:

- Intercambio múltiple.
- Monedas.
- Packs.
- Mercado.
- Ranking de traders.
