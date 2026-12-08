# Entrenamiento y uso sin conexión

## Rutinas y sesiones

- Una rutina reúne los días de entrenamiento de una semana y se repite durante su periodo programado. Cada día conserva su propia lista de ejercicios y prescripción. El editor compone una rutina; el servidor resuelve autoría, acceso y cupos.
- En el catálogo y la sesión, Gymzas usa el video de YouTube del ejercicio cuando está disponible. La alternativa es un carrusel con sus fotos del catálogo. Las imágenes se descargan al mostrarlas y se pueden reutilizar desde la caché del dispositivo.
- La app permite consultar rutinas descargadas, iniciar y retomar sesiones, registrar series y marcar ejercicios completados sin red. El avance local se conserva al cerrar y reabrir la app. La asignación de rutinas y las comprobaciones de permisos o cuotas del servidor requieren red.
- Al pausar o finalizar, `syncWorkoutCheckpoint` sincroniza estado y series con la identidad de la operación y la hora original. Si falta el ID remoto, el checkpoint incluye la información de inicio local. El ACK vincula IDs y confirma la operación concreta.

## Progreso

El progreso se calcula a partir de series registradas en sesiones, con métricas como frecuencia, repeticiones y volumen. Los valores planificados se usan como prescripción. El historial consultable depende del plan; las ventanas ya descargadas pueden mostrarse offline y se revalidan después de sincronizar una finalización. Consulta el [contrato técnico de persistencia](offline-first.md).

## Validación funcional

- Con una rutina descargada, corta la red, inicia una sesión, registra series, cierra la app y verifica el mismo avance al reabrir.
- Pausa o finaliza con red intermitente. Simula respuesta perdida y comprueba un solo checkpoint lógico, con fecha original y sin duplicados.
- Cambia de cuenta o backend con pendientes. Solo la identidad original puede reconciliarlos. Un rechazo debe conservar el avance local y mostrar qué necesita revisión o nueva autenticación.
- Tras confirmar una sesión, verifica que se actualice la ventana de progreso y que la copia disponible siga visible durante la desconexión.
