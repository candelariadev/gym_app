---
name: gymsas-flutter
description: Implementa o revisa cambios de UI, navegación, composición, paquetes y localización del cliente Flutter de GymSAS.
---

Lee la [arquitectura Flutter](../../rules/architecture.md) y las [reglas](../../rules/README.md). Localiza el feature, el paquete que expone el caso de uso y la composición en `lib/app`.

- Reutiliza el sistema de diseño y los estados existentes. Mantén adaptadores y configuración en el composition root o en el paquete que ya los posee.
- Conserva el alcance de sesión en navegación y al resolver respuestas asíncronas. Mapea errores técnicos a estados comprensibles en presentación.
- Actualiza ambos ARB, regenera localizaciones y verifica el flujo de widgets afectado. Consulta [Pruebas](../../rules/testing.md) para los comandos.
