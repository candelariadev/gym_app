---
name: gymsas-acceso-planes
description: Implementa o revisa login, cambios de contraseña, planes, cupos o checkout personal de GymSAS desde el cliente Flutter y su contrato GraphQL.
---

Lee [Acceso y planes](../../spec/access-and-plans.md). Para pagos, abre [Notificaciones y checkout](../../spec/notifications-and-checkout.md#checkout).

- Identifica si la cuenta es personal, pertenece a un gimnasio o usa el panel. Comprueba rol, proveedor y alcance en las rutas y en el servidor.
- Usa la suscripción vigente como fuente de permisos y el catálogo como fuente de límites/precio. Mantén las diferencias entre credencial temporal, sesión y contraseña propia.
- Si cambian cupos o capacidades, verifica catálogo, aplicación del límite al guardar, presentación y migración. Usa fixtures para pruebas y reporta por separado el estado del entorno.
