---
name: gymsas-notificaciones
description: Implementa o revisa envío consentido, bandeja, permisos push, reintentos o apertura de rutinas desde notificaciones de GymSAS Flutter.
---

Lee la [especificación de notificaciones](../../spec/notifications-and-checkout.md#notificaciones) y la [guía técnica](../../spec/notifications.md).

- Separa confirmación de asignación, intención consentida, solicitud al backend y estado del proveedor. Reutiliza la clave de idempotencia e identifica el alcance del usuario.
- Usa `gymsas_notifications` para decisiones y acceso GraphQL, y el adaptador Firebase para dispositivo y token. Al abrir una rutina desde aviso, solicita acceso remoto fresco.
- Prueba opt-in, reconexión y cambios de identidad según el alcance del cambio. Reporta la prueba de dispositivo por separado de los mocks.
