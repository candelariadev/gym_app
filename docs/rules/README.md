# Reglas de implementación y revisión

## Dependencias y contratos

- `lib/app` compone módulos y navegación. La presentación depende de casos de uso; los adaptadores traducen GraphQL, Firebase y Mercado Pago a modelos propios.
- Mantén el cliente móvil en GraphQL. Añade capacidades al contrato del Core y mapéalas en el paquete dueño del flujo. Respeta a los consumidores existentes al evolucionar contratos.
- Los permisos, límites, precios y estados de pago se resuelven en el servidor. El cliente usa sus copias como información y anticipa errores sin sustituir la validación del servidor.
- Usa los componentes de `gymsas_design_system`, el tema del gimnasio y los ARB es/en. Los textos nuevos se localizan y los estados de carga, error y reintento se pueden distinguir.

## Identidad y persistencia

- Aísla las claves, cachés y operaciones por URL de backend, `ownerId` y usuario. Revalida el contexto después de operaciones asíncronas antes de guardar o mostrar un resultado.
- Persiste el estado offline y la operación pendiente de forma conjunta antes de informar guardado. Reconcilia por identidad estable e idempotencia; conserva los pendientes ante 401, conflictos o fallos de almacenamiento.
- Distingue guardado local, confirmación del servidor y aceptación externa. Logout limpia la sesión y la UI, y conserva las operaciones protegidas que pertenecen a la cuenta.
- Mantén credenciales internas y claves privadas fuera de Flutter. Evita incluir tokens, contraseñas, datos de tarjeta o cuerpos con información personal en logs y fixtures. Usa [Seguridad](security.md) para configuración por ambiente.

## Verificación y documentación

- Elige pruebas según la frontera afectada. Para integraciones, verifica contratos y estados de fallo. Para persistencia, incluye reapertura real; para Firebase o pagos, distingue pruebas simuladas de ejecución en dispositivo o sandbox del proveedor.
- Regenera las clases de localización al cambiar ARB y valida con las [pruebas apropiadas](testing.md).
- Actualiza primero el documento dueño del cambio y apunta a él desde índices y guías. Anota si algo requiere migración, configuración del entorno o verificación operativa.
