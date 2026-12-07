# Contexto de GymSAS móvil

GymSAS Flutter atiende a clientes y entrenadores de gimnasio, además de cuentas personales con Google en Android y correo verificado en iOS. El panel Angular es una aplicación separada para administración y staff. Flutter consume GraphQL en `gymsas-core-java`; el core gobierna identidad GymSAS, usuarios, clientes, suscripciones y entrenamiento. `gymsas-platform-go` integra catálogo comercial, Mercado Pago, verificación Firebase y notificaciones durables. El backend obtiene el alcance del JWT y revalida las operaciones autorizadas.

## Cómo usar este contexto

1. Usa [Dominio](domain/README.md) para identificar el dato y el módulo responsable.
2. Lee la [especificación](spec/README.md) del flujo y las [reglas](rules/README.md) que le afectan.
3. Si vas a implementar o revisar código, abre la [skill](skills/README.md) correspondiente. Para configuración y diagnóstico, usa el [índice de guías](README.md#guías-técnicas).

## Tras un cambio

Actualiza la especificación si cambió el comportamiento observable, las reglas si cambió una invariante y la guía técnica si cambió el modo de configurar o probar. Conserva una sola fuente para cada decisión. Contrasta el código, los contratos y las pruebas de la versión que estás documentando antes de resolver contradicciones.

El código versionado describe el comportamiento implementado. MongoDB y la configuración del ambiente determinan planes asignados, precios y capacidades efectivos. Reporta por separado lo implementado, lo validado localmente y lo observado tras un despliegue. Los [cupos personales en código](spec/access-and-plans.md#planes-personales) requieren catálogo actualizado y runtime compatible para aplicarse en un entorno existente.

Evidencia de arquitectura: [composición Flutter](../lib/app/app_dependencies.dart), [decisión del Core Java](../../microservicios/gymsas-core-java/docs/architecture-decision.md) y [módulos de Platform Go](../../microservicios/gymsas-platform-go/README.md).
