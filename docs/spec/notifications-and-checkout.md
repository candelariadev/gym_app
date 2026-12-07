# Notificaciones y checkout

## Notificaciones

1. Una asignación confirmada habilita la opción de notificar. La app solicita confirmación explícita y persiste la intención antes de enviarla.
2. La intención queda pendiente si falla la red. El servidor vuelve a comprobar destinatario, relación, permisos y cuota con la sesión vigente. Una aceptación del proveedor indica aceptación para despacho.
3. La app consulta la bandeja con `myNotifications`. Puede mostrar la copia descargada. Abrir una rutina desde un aviso requiere comprobación remota fresca del acceso.

La [guía técnica de notificaciones](notifications.md) detalla token, estados, retención local y reintentos. Los cupos se obtienen del plan del entorno.

## Checkout

- La compra desde la app corresponde a planes personales elegibles. La app consulta precio y plan vigente mediante GraphQL; Platform Go usa el catálogo para crear el checkout. El SDK nativo tokeniza el pago.
- Un resultado del SDK puede dejar el proceso pendiente. La confirmación del proveedor y el backend determinan la activación. La app vuelve a consultar el estado y el plan vigente.
- Los contratos de gimnasio se asignan internamente. La mensualidad de un cliente del gimnasio es un registro independiente de la compra de un plan GymSAS.

## Validación funcional

- Simular confirmación de envío, respuesta perdida y reingreso. Debe quedar una intención lógica y distinguirse el estado local, el ACK del servidor y la aceptación del proveedor.
- Verificar que un aviso no abra una rutina cuando falte permiso vigente o conexión. En dispositivo, validar la entrega real por separado del flujo simulado.
- Pasar de checkout pendiente a aprobado y comprobar que la app actualiza la oferta vigente. Repetir una confirmación del proveedor y comprobar que la activación sea idempotente.
