# Dominio

| Concepto | Significado | Responsable |
| --- | --- | --- |
| Gimnasio (tenant) | Organización que reúne clientes y entrenadores, con marca, contrato y permisos propios | Core Java, módulo de tenancy |
| Cuenta personal | Identidad individual con `accountId` para suscripción y cuotas propias | Core Java verifica permisos y suscripción; Platform Go verifica Firebase |
| `ADVISED` y `TRAINER` | Roles móviles de cliente y entrenador | Core Java valida la identidad, el rol y la relación con el cliente |
| `PANEL_ADMIN` y `PANEL_STAFF` | Autoridades web de una sesión `ADMIN_WEB` | Core Java y panel Angular |
| Plan | Definición comercial con precio, límites y capacidades, de alcance personal, específico de un gimnasio o heredado | Platform Go, módulo de planes |
| Suscripción | Asignación del plan a una cuenta o gimnasio, con vigencia y posible descuento | Core Java, módulo de tenancy |
| Mensualidad | Importe y vencimiento de un cliente de gimnasio, separado del contrato del gimnasio con GymSAS | Core Java; Flutter consume mediante `gymsas_membership` |
| Producto | Artículo que un gimnasio publica con nombre, precio en MXN, fotografía y, de forma opcional, categoría y tipo | Core Java, módulo de tenancy; Flutter consulta mediante `gymsas_products` |
| Rutina | Programa con fecha de inicio, duración, días de la semana y prescripción de ejercicios | Core Java valida y persiste; `gymsas_workouts` la modela en la app |
| Sesión de entrenamiento | Ejecución de un día de una rutina, con series, carga, repeticiones y estado | `gymsas_workouts` guarda el avance offline; Core Java confirma |
| Progreso | Historial y métricas de ejecución, sujetos a la ventana habilitada por el plan | Core Java consulta sesiones; `gymsas_workouts` conserva copias locales |
| Checkout | Solicitud de pago de un plan personal elegible y su resolución mediante el proveedor | Platform Go, módulo de pagos; `gymsas_payments` inicia y consulta |
| Notificación | Intención de envío y estado de procesamiento, o mensaje recibido en la bandeja móvil | Platform Go para despacho y cuota; `gymsas_notifications` para intención/bandeja en Flutter |

## Identificadores y alcance

- `sub` identifica al gimnasio o la cuenta personal. `user` identifica al usuario autenticado y `source` distingue app móvil y panel. El UID de Firebase identifica al proveedor externo.
- `routineId` identifica la rutina. Una sesión de entrenamiento tiene su propia identidad local y, al sincronizarse, una referencia remota. Un checkpoint tiene un `operationId` estable para reintentos.
- El cupo de rutinas cuenta programas por cuenta o gimnasio. El máximo de días semanales describe la estructura de un programa; las sesiones registran ejecuciones concretas.

Consulta los [flujos y criterios de aceptación](../spec/README.md).
