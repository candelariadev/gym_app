# Pruebas y verificación de GymSAS móvil

Consulta los [criterios de aceptación por flujo](../spec/README.md) para
seleccionar las comprobaciones de esta tarea.

## Validación antes del commit

El hook en `.githooks/pre-commit` ejecuta el escaneo de secretos y
`python3 scripts/check_docs_rules.py`. Las comprobaciones leen el índice de Git,
incluidos archivos añadidos parcialmente. Puedes ejecutar el validador antes
del commit para ver los mismos diagnósticos.

| Regla | Bloquea cuando |
| --- | --- |
| `ARQ-01` | Dominio, aplicación, presentación o sistema de diseño importan directamente SDK de proveedor, almacenamiento o transporte cubiertos por la regla. |
| `L10N-01` | Presentación o el sistema de diseño añaden cadenas literales visibles en `Text`, `SelectableText` u opciones de texto habituales sin localizarlas. |
| `L10N-02` | Faltan claves o placeholders de la plantilla española, o se declaran tipos incompatibles. Los cambios de localización requieren Flutter local. |
| `L10N-03` | Las clases de localización preparadas no coinciden con la regeneración del índice en un directorio temporal. |
| `DOC-01` | Se añaden archivos a carpetas de `docs` fuera de `domain`, `rules`, `skills` y `spec`. |
| `DOC-02` | Se rompen enlaces Markdown dentro del repositorio, incluidos encabezados. |

El validador muestra qué especificación revisar para cambios de autenticación,
entrenamiento, pagos y notificaciones. Esa revisión sigue siendo manual, junto
con permisos, idempotencia, comportamiento offline y criterios de aceptación.

## Validación base

Ejecuta desde la raíz:

```bash
fvm flutter analyze
fvm flutter test
fvm flutter build apk --debug --dart-define-from-file=lib/.env
```

En macOS también puedes validar el simulador iOS:

```bash
fvm flutter build ios --simulator --no-codesign \
  --dart-define-from-file=lib/.env
```

## Paquetes

```bash
cd packages/gymsas_auth
fvm flutter test

cd ../gymsas_firebase_auth
fvm flutter analyze

cd ../gymsas_payments
fvm flutter test
```

Agrega pruebas al módulo que posee la responsabilidad:

- dominio: reglas y value objects;
- aplicación: casos de uso con puertos falsos;
- infraestructura: mapeo, errores y contratos;
- presentación: estados, navegación y widgets;
- integración: GraphQL y platform channels críticos.

## Diagnóstico frecuente

- Android no alcanza el BFF: usa `10.0.2.2`, no `localhost`.
- Dispositivo físico no alcanza el BFF: usa la IP LAN y revisa el firewall.
- Platform Go rechaza el token Firebase: app y backend deben usar `gymza-f1837`.
- Google Android devuelve error 10: revisa package name y SHA-1/SHA-256.
- Google iOS no vuelve a la app: revisa bundle ID y `REVERSED_CLIENT_ID`.
- Un build Gradle falla con un JDK muy nuevo: utiliza el JDK compatible que
  reporta `fvm flutter doctor -v`, preferentemente Java 21 para este proyecto.

No sustituyas tests con una compilación exitosa: el build valida ensamblado,
mientras que los tests validan comportamiento.
