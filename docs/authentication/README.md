# Autenticación y onboarding

GymSAS admite dos entradas: login tradicional para cuentas multi-tenant y
Google Sign-In para cuentas individuales. El login tradicional solicita solo
usuario y contraseña; el backend resuelve el tenant desde la cuenta global y lo
incluye en el claim `sub` del JWT. Firebase demuestra la identidad en el flujo
federado; el BFF y los servicios internos resuelven autorización y sesión.

## Flujo con Google

```text
Flutter
  -> Firebase Google Sign-In
  -> Firebase ID token
  -> gymsas-bff (GraphQL)
  -> firebase-ms valida token y vincula identidad
  -> sesión existente o ONBOARDING_REQUIRED
```

La app depende del puerto `ExternalIdentityProvider`. La implementación actual
vive en `gymsas_firebase_auth`, de modo que Firebase no invade presentación ni
casos de uso.

## Onboarding individual

Una identidad nueva completa:

- rol `TRAINER` o `ADVISED`;
- nickname visible;
- contraseña requerida;
- datos de perfil específicos del rol.

El alta crea un usuario con plan `INDIVIDUAL`. Es una cuenta individual: utiliza
un `accountId` estable para suscripción y límites, pero no se asocia a un tenant
cliente. El nickname se muestra en la UI; `user` permanece como identificador
técnico.

Responsabilidades de almacenamiento:

| Datos | Servicio/colección |
| --- | --- |
| Proveedores, UID, autorización y actividad | `firebase-ms` / `firebase_identities` |
| Perfil, nickname y hash bcrypt | `gymsas-user` / `users` |
| Plan individual, suscripción y límites | `tenant-ms` / `subscriptions` |

La contraseña nunca se almacena en `firebase_identities` y nunca se conserva
en texto plano.

## Validación manual

1. Pulsa **Continuar con Google** y selecciona un correo verificado.
2. Para una identidad nueva, confirma que aparece el onboarding.
3. Selecciona `TRAINER` o `ADVISED` y completa el perfil.
4. Confirma la entrada al dashboard correspondiente y el nickname mostrado.
5. Cierra sesión y comprueba que se cierran la sesión GymSAS y Firebase.
6. Vuelve a iniciar sesión y verifica que ya no se solicita onboarding.

El login tradicional no requiere configuración de tenant: el backend lo obtiene
de la cuenta autenticada y la app lo recupera desde el JWT.

## Rutinas de cuentas individuales

Una sesión Google con `accountType=INDIVIDUAL` puede guardar una rutina propia
desde el editor, tanto con rol `ADVISED` como `TRAINER`. La app envía como
destinatario el `user` del JWT y el
backend vuelve a comprobar que el solicitante y el destinatario sean el mismo
usuario antes de guardar. La rutina se aísla mediante el `accountId` del claim
`sub` y consume la cuota del plan individual; no se crea ni se simula un tenant.

Las sesiones de gimnasio sin `accountType=INDIVIDUAL` no reciben la ruta de
autocreación. Sus entrenadores conservan el flujo separado de asignación a
clientes.

## Renovación de sesión

El access token dura una hora y el refresh token dura 24 horas por defecto. La
app intenta renovar 30 segundos antes del vencimiento y vuelve a intentarlo una
sola vez cuando una operación autenticada recibe `401`. Las solicitudes
concurrentes comparten el mismo refresh; nunca se registran los tokens ni se
reintenta indefinidamente.

Si la llamada de refresh falla por red, timeout o indisponibilidad `5xx`, se
reintenta con backoff exponencial acotado de 200 ms, 400 ms y 800 ms. Un
`401/403` del refresh es definitivo y no se reintenta. La petición de negocio
original solo se repite una vez después de obtener un access token nuevo, para
no duplicar mutaciones sin garantías de idempotencia.

La mutación pública `refreshSession` recibe únicamente el refresh token. El
backend valida firma, expiración y `tokenType=REFRESH_TOKEN`, vuelve a consultar
al usuario por `ownerId` y `user`, comprueba que continúe activo y emite un par
nuevo con los claims actuales de tenant, rol, plan, source y cuenta individual.

Los refresh tokens emitidos antes de que incluyeran `user` y `source` no se
pueden migrar de forma segura para tenants con varios usuarios. Después de
desplegar esta versión se requiere iniciar sesión una vez; las sesiones nuevas
se renovarán automáticamente.

