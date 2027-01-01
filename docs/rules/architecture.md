# Arquitectura

La aplicación combina módulos por feature con paquetes reutilizables. Sigue
dependencias hacia adentro: presentación conoce casos de uso; los casos de uso
conocen puertos y dominio; Firebase, GraphQL y Mercado Pago son adaptadores.

## Flujo de dependencias

```text
features/presentation
        |
        v
application/use cases -> domain + ports
        ^
        |
infrastructure/adapters -> GraphQL, Firebase, SDK nativo
```

`lib/app` es el composition root: construye implementaciones y las entrega a
los módulos. No debe trasladarse esa construcción a widgets o entidades.

## Estructura

```text
lib/
├── app/                  # Composition root y navegación protegida
├── core/                 # Configuración transversal
├── features/             # Presentación y orquestación por feature
└── l10n/                 # Recursos de localización

packages/
├── gymsas_api_client/    # Transporte GraphQL, timeouts y errores
├── gymsas_auth/          # Dominio, puertos y casos de uso de autenticación
├── gymsas_firebase_auth/ # Adaptador Firebase/Google
├── gymsas_clients/
├── gymsas_dashboard/
├── gymsas_design_system/
├── gymsas_exercises/
├── gymsas_membership/     # Consulta de la mensualidad del cliente
├── gymsas_payments/      # Dominio de pago, puertos y adaptadores nativos
├── gymsas_products/       # Catálogo de productos del gimnasio, solo consulta
├── gymsas_offline/       # Persistencia cifrada y consultas locales opt-in
├── gymsas_workouts/      # Rutinas, sesiones y outbox offline
├── gymsas_notifications/ # Decisiones durables, cuota y seguimiento vía BFF
└── gymsas_firebase_messaging/ # Adaptador PushDevice Android/iOS
```

## Contratos y dependencias

El punto de entrada de negocio es GraphQL en Core Java. La navegación depende
de la sesión GymSAS. Cada paquete delimita el dominio que posee y el adaptador
traduce el contrato externo. Consulta [las reglas comunes](README.md)
y la [guía de integración backend](backend.md).

## Límites importantes

`gymsas_auth` define `ExternalIdentityProvider`; `gymsas_firebase_auth` lo
implementa. `gymsas_payments` define `PaymentGateway`; Mercado Pago lo
implementa. Estas fronteras permiten sustituir proveedores sin reescribir el
flujo de negocio.

`gymsas_notifications` define `PushDevice`; `gymsas_firebase_messaging` lo
implementa. La asignación confirmada no implica consentimiento de notificación.
El historial y las decisiones consentidas son locales primero; permisos, cuotas
y apertura desde una referencia push se revalidan en servidor. Ver
[notificaciones](../spec/notifications.md) y
[reglas offline first](../spec/offline-first.md).

