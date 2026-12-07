# Integración con el backend

Flutter consume GraphQL en `gymsas-core-java`. El core integra los módulos de
identidad GymSAS, clientes, ejercicios, suscripción y entrenamiento. Platform Go
encapsula el catálogo, pagos, la verificación Firebase y las notificaciones.

```text
gym_app -> gymsas-core-java:8080/graphql -> gymsas-platform-go:8091
```

Consulta la [decisión de arquitectura](../../../microservicios/gymsas-core-java/docs/architecture-decision.md)
y el [README de Platform Go](../../../microservicios/gymsas-platform-go/README.md).

## Configuración local

Prepara `microservicios/.env` siguiendo [`.env.example`](../../../microservicios/.env.example).
El Compose modular monta el archivo indicado por `FIREBASE_CREDENTIALS_FILE`
como solo lectura. Las claves internas, el secreto JWT, las credenciales
privadas de pagos y la clave de cifrado de notificaciones pertenecen al
backend. `gym_app/lib/.env` usa la URL pública de GraphQL y, para checkout,
la clave pública de Mercado Pago. Consulta [Seguridad](security.md).

## Levantar servicios

```bash
cd ../microservicios
docker compose -f docker-compose.modular.yml config --quiet
docker compose -f docker-compose.modular.yml up -d --build
docker compose -f docker-compose.modular.yml ps
docker compose -f docker-compose.modular.yml logs -f gymsas-core-java gymsas-platform-go
```

El stack incluye MongoDB, Redis y un proceso de inicialización del catálogo.
Con los puertos predeterminados, verifica Core Java en
`http://localhost:8080/actuator/health` y Platform Go en
`http://localhost:8091/health/ready`. Si cambias `CORE_HOST_PORT`, actualiza
también `BFF_GRAPHQL_URL` en Flutter.

## Evolución del contrato

Expón la capacidad en el esquema y resolución GraphQL del Core. Consume el
contrato desde `gymsas_api_client` y el adaptador del paquete dueño del flujo.
Los contratos internos se coordinan entre Core y Platform Go.
