# Entrenamiento y uso sin conexión

## Rutinas y sesiones

- Una rutina reúne los días de entrenamiento de una semana y se repite durante su periodo programado. Cada día conserva su propia lista de ejercicios y prescripción. El editor compone una rutina; el servidor resuelve autoría, acceso y cupos.
- En el catálogo y la sesión, Gymzas usa el video de YouTube del ejercicio cuando está disponible. La alternativa es un carrusel con sus fotos del catálogo. Las imágenes se descargan al mostrarlas y se pueden reutilizar desde la caché del dispositivo.
- La app permite consultar rutinas descargadas, iniciar y retomar sesiones, registrar series y marcar ejercicios completados sin red. El avance local se conserva al cerrar y reabrir la app. La asignación de rutinas y las comprobaciones de permisos o cuotas del servidor requieren red.
- Al pausar o finalizar, `syncWorkoutCheckpoint` sincroniza estado y series con la identidad de la operación y la hora original. Si falta el ID remoto, el checkpoint incluye la información de inicio local. El ACK vincula IDs y confirma la operación concreta.
- Al terminar una sesión, el resumen y su imagen para descargar o compartir muestran el logo del gimnasio (`tenantBranding.assets.logoUrl`) junto a la firma de Gymzas. Se admiten URL HTTPS y rutas `/assets/` publicadas en gymzas.com, en formato PNG, JPEG o WebP; un SVG no se muestra en la app. Si no hay logo o no se puede descargar, el resumen conserva el nombre del gimnasio y la siguiente exportación vuelve a intentarlo. Lo comprueba `workout_wallpaper_logo_test.dart`.
- El resumen ofrece dos imágenes: **Completa** (1080 × 1920) y **Sin ejercicios** (1080 × 1080), con los mismos datos salvo la lista de ejercicios. Descargar y Compartir usan la versión elegida. Ambas pertenecen a la misma sesión y consumen una sola generación de la cuota mensual.

## Cálculos al crear una rutina

En cada ejercicio, **Configurar series → Calcular cargas** permite indicar una referencia de 1RM, un porcentaje inicial y, si corresponde, una variación en puntos porcentuales entre series. El backend devuelve los kg de cada serie. El usuario puede ajustar el resultado antes de aplicar las series y guardar la rutina. Los ejercicios, días y repeticiones se eligen en el editor. Las rutinas y métodos ya guardados conservan su prescripción.

**Volumen semanal** pondera por músculo las series de los días del borrador y muestra por separado las series sin coeficiente conocido. Ambos cálculos consultan el backend al solicitarlos. No se crea ni distribuye un catálogo de rutinas prediseñadas.

[Pantallas de cálculo de cargas y volumen semanal](media/calculos-rutina/recorrido.png).

Al tocar **Iniciar entrenamiento**, la app muestra los días de la rutina que tienen ejercicios. La elección es explícita incluso cuando hay un solo día. Cerrar el selector cancela el inicio. **Continuar** abre la sesión en curso con el día que ya se eligió.

## Sesión en curso y descanso

La sesión muestra un ejercicio a la vez. **Después** y **Terminados** listan el resto y permiten abrirlos. Cada serie ocupa una fila con carga, repeticiones y su marca. Los valores atenuados son una propuesta: el objetivo prescrito, en su defecto lo registrado la vez anterior y, si no hay ninguno, la serie previa de la sesión. Confirmar la serie registra los valores propuestos que no se hayan cambiado. Sin repeticiones propuestas ni escritas, la app las pide y no registra la serie.

La barra inferior permanece visible y tiene tres estados: serie en curso, descanso y descanso terminado. Al confirmar una serie empieza el descanso de `plannedRestSeconds` (60 s si falta y ninguno si es 0). También separa un ejercicio del siguiente. Tras la última serie de la sesión no hay descanso. Se puede quitar o añadir 15 s y saltarlo. Al llegar a cero la barra cambia de color y espera a **Empezar serie**. El tiempo se calcula contra la hora de fin, por lo que sigue siendo correcto después de suspender la app.

El aviso usa el canal nativo `gymsas/rest_alert`:

- Con la app a la vista suenan los tres últimos segundos y el final, con vibración. En iOS el audio usa `.playback`, que suena con el teléfono en silencio, y baja la música mientras dura. En Android usa el volumen multimedia.
- Al salir de la app o bloquear el teléfono se programa una notificación local, que se retira al volver. En iOS el modo Silencio y los modos de concentración pueden dejarla sin sonido. En Android usa el volumen de alarma.
- Android 14 y posteriores no conceden `SCHEDULE_EXACT_ALARM` al instalar. Sin ese permiso el sistema puede retrasar el aviso. La app lo indica una vez por sesión abierta y enlaza al ajuste. Hace lo mismo si las notificaciones están desactivadas.
- El altavoz de la barra silencia sonido, vibración y notificación. La elección se guarda en el dispositivo.

Lo comprueban `rest_timer_test.dart` y `workout_session_page_test.dart`. El sonido y la entrega con el teléfono bloqueado requieren un dispositivo físico.

## Músculos de la rutina

El detalle de la rutina del cliente (**Ver detalle** y la rutina abierta desde una notificación) muestra un cuerpo de frente y de espalda con las series semanales de cada músculo principal. Tocar un músculo lista sus ejercicios. Es un conteo simple de series prescritas: no pondera los músculos secundarios como **Volumen semanal**. Los músculos proceden de `primaryMuscles` del catálogo; dorsales, espalda media y zona lumbar se agrupan como Espalda. Si falta el músculo de algún ejercicio se indica cuántos quedan fuera, y si el catálogo no responde se puede reintentar. La lista de ejercicios por día permanece debajo en todos los casos. Lo comprueba `routine_muscle_preview_test.dart`.

## Guía interactiva de la rutina

**Guía de la rutina** abre un recorrido opcional desde el editor o desde el detalle de una rutina en la lista del cliente. El recorrido muestra la pauta del primer ejercicio del día seleccionado en el editor, o del día de hoy (primer día disponible en su defecto) en el detalle. Las notas y el descanso proceden de ese ejercicio. Cerrar o terminar vuelve al mismo borrador o detalle.

La consulta móvil autenticada `trainingTour(screen, language)` obtiene los pasos de `training_tours`. La migración `10_training_tours.js` inicializa los cuatro documentos editoriales globales para EDITOR y ROUTINE en español e inglés. Para cambiar las explicaciones o el orden, edita el arreglo `steps` del documento correspondiente, por ejemplo `global:EDITOR:es`. Cada paso tiene `title`, `body` y `anchor`. Los anclajes `plan`, `exercise`, `rest` y `notes` pueden mostrar información local del borrador o la rutina. Otros anclajes muestran solo el texto editorial. Para retirar un recorrido usa `active: false`. El inicializador conserva los documentos existentes.

La app solicita el contenido al abrir el tour y conserva esa respuesta al pasar de paso. Una reapertura recoge la edición vigente. Ante un fallo de red se puede reintentar o cerrar. Las consultas del tour no incluyen identificadores de usuario ni datos de la rutina en sus variables, y la colección global no almacena información de clientes.

## Calendario de mediciones corporales

Calendario → Mediciones corporales abre **Resumen** con los registros del mes ordenados del más reciente al más antiguo. El cambio del mes compara la primera y la última medición de ese mes: peso en kg, pliegues comunes en mm y grasa en puntos porcentuales si ambas estimaciones usan el mismo protocolo. Tocar una fila abre su fecha en **Métricas**. Esta pestaña permite elegir un día y registrar o editar sus medidas. Al guardar se vuelve a Resumen con el mes actualizado. Las dos pestañas comparten la consulta mensual. También está disponible en el inicio del entrenador individual. Se guarda una medición por cuenta y fecha civil en `body_measurements`, con peso en kg y pliegues en mm. El modo «Solo registro» permite guardar peso o añadir pliegues opcionales. El porcentaje es una estimación del backend. Con Jackson–Pollock se usan pectoral, abdomen y muslo en hombres o tríceps, suprailíaco y muslo en mujeres. La edad corresponde al día registrado. Otros sitios se conservan para seguimiento y no se suman. Se convierte la densidad con Siri (495/densidad − 450), se redondea una vez a un decimal y se omite el porcentaje si queda fuera del dominio admitido. Para evitar extrapolación se limita la suma de los tres sitios a 120 mm y la edad a 18–61 o 18–55 años, respectivamente.

La app consulta `myBodyMeasurementAccess` para mostrar el acceso. Las cuentas individuales con correo tienen acceso por defecto. En gimnasios se habilita con `tenant_capabilities.body_measurements`. El backend comparte `body_measurements_monthly_limit` entre los clientes de un tenant para cada mes de medición (31 por defecto). Una nueva combinación de usuario y fecha consume un registro. Las correcciones y los reintentos conservan el cupo. La migración `12_body_measurement_quota.js` crea el índice único para las altas simultáneas.

Las lecturas y modificaciones usan la identidad móvil autenticada y la ventana de historial vigente del plan. La migración `11_body_measurements.js` crea el índice de calendario. Las actualizaciones usan versión para detectar escrituras concurrentes y el proceso de baja elimina los registros de esa cuenta. Este apartado requiere conexión para consultar o guardar.

Referencias: [ecuaciones y sitios anatómicos](https://www.unm.edu/~lkravitz/Article%20folder/bodycomp.html) y [límites de extrapolación](https://pmc.ncbi.nlm.nih.gov/articles/PMC2891061/).

## Progreso

El progreso se calcula a partir de series registradas en sesiones, con métricas como frecuencia, repeticiones y volumen. Los valores planificados se usan como prescripción. El historial consultable depende del plan; las ventanas ya descargadas pueden mostrarse offline y se revalidan después de sincronizar una finalización. Consulta el [contrato técnico de persistencia](offline-first.md).

## Validación funcional

- Con una rutina descargada, corta la red, inicia una sesión, registra series, cierra la app y verifica el mismo avance al reabrir.
- Pausa o finaliza con red intermitente. Simula respuesta perdida y comprueba un solo checkpoint lógico, con fecha original y sin duplicados.
- Cambia de cuenta o backend con pendientes. Solo la identidad original puede reconciliarlos. Un rechazo debe conservar el avance local y mostrar qué necesita revisión o nueva autenticación.
- Tras confirmar una sesión, verifica que se actualice la ventana de progreso y que la copia disponible siga visible durante la desconexión.
