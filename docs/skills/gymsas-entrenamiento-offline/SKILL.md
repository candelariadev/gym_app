---
name: gymsas-entrenamiento-offline
description: Implementa o revisa rutinas, registro de sesiones, sincronización sin conexión y progreso en GymSAS Flutter.
---

Lee [Entrenamiento y uso sin conexión](../../spec/training-and-sync.md). Para persistencia, colas o cachés, abre el [contexto offline detallado](../../spec/offline-first.md).

- Ubica el dato en rutina planificada, sesión ejecutada o ventana de progreso. Conserva IDs, fecha de ejecución y alcance de la cuenta desde el guardado local hasta el ACK.
- Guarda primero en el almacenamiento protegido y verifica reinicio, replay e idempotencia cuando afectes la escritura. Usa los datos registrados para métricas de ejecución.
- Verifica reconexión y sesión vencida. Reporta si validaste disco real, dispositivo o solo pruebas simuladas.
