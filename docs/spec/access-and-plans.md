# Acceso y planes

## Inicio de sesión

- El login con contraseña resuelve el gimnasio a partir de la identidad persistida. Si la contraseña es temporal, devuelve un desafío de cambio, sin refresh token. `completeRequiredPasswordChange` guarda la nueva contraseña y la persona vuelve a iniciar sesión.
- `changeMyPassword` actúa sobre la identidad autenticada y exige la contraseña actual. Flutter lo ofrece desde Ajustes para clientes de gimnasio con credencial local; el panel ofrece el cambio propio de sus cuentas administrativas. El cambio invalida las sesiones anteriores mediante la revisión de credenciales.
- El directorio web permite crear un acceso con contraseña temporal. Se retiró la acción de restablecer de las filas. La mutación heredada de la API sigue disponible para administradores sobre los perfiles que el servidor permite y rechaza el restablecimiento de clientes del gimnasio.
- Google en Android y correo verificado en iOS usan un ID token de Firebase. Una identidad nueva completa perfil y rol, y recibe una suscripción `free` al terminar el alta. Las cuentas personales pueden crear rutinas propias para su usuario autenticado. En gimnasios, el entrenador asigna a sus clientes según las relaciones autorizadas.

## Mi gimnasio y perfil del entrenador

En Ajustes, las cuentas vinculadas a un gimnasio pueden consultar su nombre y logo. El cliente también ve su propia mensualidad; el entrenador ve la identidad del gimnasio. Las cuentas individuales de correo o Google conservan sus ajustes personales. El perfil del entrenador asignado muestra su información profesional y omite su plan y estado de cuenta.

## Productos del gimnasio

Los clientes de un gimnasio pueden consultar en la app los productos que el gimnasio cargó en el panel. Es un catálogo de consulta: la compra se hace en la recepción y la app no muestra existencias.

- Inicio agrega el acceso **Productos** después de Mi entrenador cuando el gimnasio tiene la capacidad `products` y al menos un producto. Sin esa confirmación, Inicio conserva su contenido. Las cuentas individuales y los entrenadores no tienen este acceso.
- El catálogo se busca por nombre, categoría o tipo, sin distinguir acentos ni mayúsculas; todas las palabras deben coincidir. Se filtra por categoría, tipo y precio máximo, y se ordena por recientes, menor o mayor precio.
- La hoja de filtros aplica los cambios al confirmarla y anticipa cuántos productos se verán.
- Categoría y tipo son opcionales en el panel. Un producto sin categoría aparece en Todo.
- El Core obtiene el gimnasio del token en `myGymProductCatalog` y `myGymProducts`, y devuelve páginas de 12 productos. [Contrato de productos](../../../microservicios/gymsas-core-java/README.md#productos-del-gimnasio), [prueba del Core](../../../microservicios/gymsas-core-java/app/src/test/java/com/gymsas/core/TenantProductsGraphQlTest.java) y [prueba de la app](../../test/features/products/products_page_test.dart).

## Vencimiento del contrato de gimnasio

Operaciones registra una fecha de fin para cada contrato nuevo o renovado de
gimnasio. A partir de ese instante, el Core rechaza el login, la renovación de
tokens y las solicitudes autenticadas de sus clientes, entrenadores,
administradores y personal del panel. La app y el panel cierran la sesión local
al alcanzar el plazo recibido en el token, incluso si pierden la conexión. Los
usuarios, las rutinas y el historial se conservan para cuando se renueve el
contrato. Las cuentas personales mantienen su propio acceso.

El plazo se registra mediante la operación interna de asignación del
[contrato de gimnasio](../../../microservicios/gymsas-core-java/README.md#planes-de-gimnasios).
Los contratos anteriores sin fecha requieren que Operaciones configure su plazo.

## Planes personales

| Plan | Rutinas por cuenta | Máximo de días por semana en cada rutina |
| --- | ---: | ---: |
| Gratis (`free`) | 1 | 3 |
| Individual (`individual`) | 5 | 6 |
| Premium (`premium`) | 30 | 7 |

Una rutina de varios días consume un cupo al crearse. Editar esa rutina conserva su cupo. El servidor valida el máximo semanal al crear o ampliar una rutina personal y permite conservar o reducir los días de una rutina existente. Crear otra rutina exige un cupo disponible.

El Core consulta el plan asignado para autorizar el guardado. La app presenta el catálogo recibido por GraphQL, incluido `limits.maxDaysPerWorkout` cuando está configurado. Los precios se consultan por país, moneda y vigencia. Para activar los valores de la tabla en una base existente se necesita un backend compatible y la [migración del catálogo](../../../microservicios/gymsas-core-java/scripts/update-personal-workout-limits.mongosh.js). Los contratos privados de gimnasios tienen sus propios valores.

## Validación funcional

- Completar el primer cambio con el desafío y autenticar con la nueva contraseña. Verificar que el desafío y la contraseña anterior queden invalidados.
- Verificar que el panel no ofrezca un cambio por fila y que la API rechace restablecer la contraseña de un cliente de gimnasio.
- Probar en Gratis una rutina de tres días, el rechazo del cuarto día tanto al crear como al editar y el rechazo de una segunda rutina. Validar los límites de Individual y Premium con el catálogo activo.

- Verificar que un gimnasio con fecha vencida rechace login, refresh y acceso con una sesión anterior. Con un token que incluya el plazo, confirmar que la sesión desaparece al vencer aunque la app esté sin conexión.
