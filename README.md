# GymSAS Flutter App

Aplicación móvil de GymSAS. Todo acceso al backend pasa por `gymsas-bff`
mediante GraphQL; la app no consume directamente los microservicios internos.

```text
Flutter -> gymsas-bff -> firebase-ms -> gymsas-user / tenant-ms
                      -> plans-ms / payment-ms
```

## Inicio rápido

```bash
fvm install stable
fvm use stable
fvm flutter pub get
fvm flutter run --dart-define-from-file=lib/.env
```

Antes de ejecutar la app, crea `lib/.env` siguiendo la guía de desarrollo y
configura Firebase si utilizarás el inicio de sesión con Google.

## Documentación por función

| Función | Documento | Contenido |
| --- | --- | --- |
| Desarrollo local | [docs/rules/development.md](docs/rules/development.md) | Requisitos, variables, instalación y ejecución |
| Firebase | [docs/rules/firebase.md](docs/rules/firebase.md) | Proyecto, FlutterFire, Android, iOS y Firebase Admin |
| Autenticación y onboarding | [docs/spec/authentication.md](docs/spec/authentication.md) | Google Sign-In, roles, sesión y alta individual |
| Checkout | [docs/spec/checkout.md](docs/spec/checkout.md) | Mercado Pago, responsabilidades y cambio de proveedor |
| Arquitectura | [docs/rules/architecture.md](docs/rules/architecture.md) | Capas, módulos, puertos y reglas de dependencia |
| Integración backend | [docs/rules/backend.md](docs/rules/backend.md) | Core Java, Platform Go, Docker y contratos internos |
| Seguridad y configuración | [docs/rules/security.md](docs/rules/security.md) | Secretos, archivos públicos, `.gitignore` y producción |
| Pruebas | [docs/rules/testing.md](docs/rules/testing.md) | Análisis, tests, builds y diagnóstico |
| Localización | [docs/rules/localization.md](docs/rules/localization.md) | ARB, generación y reglas de traducción |

## Identificadores de la aplicación

```text
Firebase project:       gymza-f1837
Android applicationId:  com.gymsas.app
iOS Release/Profile:    com.gymzas.app
iOS Debug:              com.gymzas.app.debug
```

Estos valores deben coincidir con los registros Android e iOS de Firebase.
