// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get bodySummaryWeight => 'Peso corporal';

  @override
  String get bodySummaryTab => 'Resumen';

  @override
  String get bodyMetricsTab => 'Métricas';

  @override
  String get bodyMonthChange => 'Cambio del mes';

  @override
  String get bodyFirstRecord =>
      'Primera medición del mes. Con otra podrás comparar el cambio.';

  @override
  String get bodyFatShort => 'Grasa estimada';

  @override
  String bodyPoints(String value) {
    return '$value p. p.';
  }

  @override
  String get bodyRecords => 'Registros del mes';

  @override
  String get bodyOpenMetrics => 'Ir a Métricas';

  @override
  String bodyComparisonDates(String start, String end) {
    return 'Del $start al $end';
  }

  @override
  String get bodyRecorded => 'Medición registrada';

  @override
  String get bodyTitle => 'Mediciones corporales';

  @override
  String get bodyDescription => 'Peso, pliegues y evolución por fecha';

  @override
  String get bodyLoadError =>
      'No se pudo consultar el calendario de tu cuenta.';

  @override
  String get bodyEmptyDay => 'Aún no hay una medición para este día.';

  @override
  String get bodyEmptyMonth => 'Aún no hay mediciones este mes.';

  @override
  String get bodyNoEstimate => 'Sin estimación de grasa';

  @override
  String get bodyOutside =>
      'Medidas guardadas. Fuera del rango de estimación del método.';

  @override
  String bodyEstimated(String value) {
    return 'Grasa corporal estimada · $value %';
  }

  @override
  String get bodyMethodNote =>
      'Jackson–Pollock de tres pliegues y conversión de Siri. Estimación para hombres de 18–61 años o mujeres de 18–55, con suma de hasta 120 mm.';

  @override
  String bodySite(String site) {
    String _temp0 = intl.Intl.selectLogic(site, {
      'CHEST': 'Pectoral',
      'ABDOMEN': 'Abdominal',
      'THIGH': 'Muslo anterior',
      'TRICEPS': 'Tríceps',
      'SUPRAILIAC': 'Suprailíaco',
      'GLUTEAL': 'Glúteo',
      'FLANK': 'Flanco',
      'ADDUCTOR': 'Aductor',
      'other': 'Pliegue',
    });
    return '$_temp0';
  }

  @override
  String get bodyAdd => 'Registrar medición';

  @override
  String get bodyEdit => 'Editar medición';

  @override
  String get bodySave => 'Guardar medición';

  @override
  String get bodyWeight => 'Peso (kg)';

  @override
  String get bodyAge => 'Edad el día de la medición (años)';

  @override
  String get bodyProtocol => 'Método de registro';

  @override
  String bodyProtocolName(String protocol) {
    String _temp0 = intl.Intl.selectLogic(protocol, {
      'JP3_MEN': 'Tres pliegues · hombres',
      'JP3_WOMEN': 'Tres pliegues · mujeres',
      'other': 'Solo registro',
    });
    return '$_temp0';
  }

  @override
  String get bodyOptional => 'Otros pliegues (opcional)';

  @override
  String bodyInvalid(int max) {
    return 'Introduce un valor mayor que cero y hasta $max.';
  }

  @override
  String get bodyConflict =>
      'Esta medición cambió en otro dispositivo. Vuelve a cargarla para editar la versión actual.';

  @override
  String get bodyReload => 'Cargar versión actual';

  @override
  String get bodyMonthlyLimitReached =>
      'Se alcanzó el límite de mediciones para ese mes. Puedes editar un registro existente.';

  @override
  String get bodyRetryAccess => 'Reintentar acceso a mediciones';

  @override
  String get bodySaveError =>
      'No se pudo guardar. Revisa la conexión y vuelve a intentarlo.';

  @override
  String get trainingTourTitle => 'Guía de la rutina';

  @override
  String tourStep(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String tourPrescription(int sets, String reps) {
    return '$sets series · $reps reps';
  }

  @override
  String get tourYourRoutine => 'En tu rutina';

  @override
  String get tourPrevious => 'Anterior';

  @override
  String get tourNext => 'Siguiente';

  @override
  String get tourFinish => 'Volver a la rutina';

  @override
  String get tourEmpty => 'La guía todavía no está disponible.';

  @override
  String get tourLoadError =>
      'No se pudo cargar la guía. Puedes volver a tu rutina o reintentar.';

  @override
  String get routineCalcReference => '1RM de referencia';

  @override
  String get routineCalcVolume => 'Volumen semanal';

  @override
  String get routineCalcVolumeHint =>
      'Series equivalentes por músculo, con una sesión por cada día programado.';

  @override
  String routineCalcUnknown(int count) {
    return '$count series sin coeficiente quedan fuera del desglose.';
  }

  @override
  String get routineCalcLoadError =>
      'No se pudo cargar. Comprueba la conexión y vuelve a intentarlo.';

  @override
  String get routineCalcRetry => 'Reintentar';

  @override
  String routineCalcMuscle(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'quads': 'Cuádriceps',
      'hamstrings': 'Isquiotibiales',
      'glutes': 'Glúteos',
      'chest': 'Pecho',
      'shoulders': 'Hombros',
      'back': 'Espalda',
      'rearDelts': 'Deltoides posteriores',
      'traps': 'Trapecios',
      'biceps': 'Bíceps',
      'triceps': 'Tríceps',
      'calves': 'Gemelos',
      'abs': 'Abdomen',
      'forearms': 'Antebrazos',
      'adductors': 'Aductores',
      'abductors': 'Abductores',
      'neck': 'Cuello',
      'other': 'Otro grupo',
    });
    return '$_temp0';
  }

  @override
  String get routineMusclesSubtitle =>
      'Series por semana según el músculo principal';

  @override
  String get routineMusclesFront => 'Cuerpo de frente';

  @override
  String get routineMusclesBack => 'Cuerpo de espalda';

  @override
  String get routineMusclesLoading => 'Cargando los músculos de la rutina…';

  @override
  String get routineMusclesUnavailable =>
      'No se pudieron cargar los músculos de esta rutina. Comprueba la conexión y vuelve a intentarlo.';

  @override
  String get routineMusclesUnclassified =>
      'El catálogo no indica qué músculos trabajan estos ejercicios.';

  @override
  String routineMusclesPartial(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ejercicios no aparecen aquí porque falta su músculo principal.',
      one: '1 ejercicio no aparece aquí porque falta su músculo principal.',
    );
    return '$_temp0';
  }

  @override
  String routineMuscleSets(String muscle, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return '$muscle: $_temp0';
  }

  @override
  String routineMusclesRange(int min, int max) {
    return '$min–$max series';
  }

  @override
  String routineMusclesRangeFrom(int min) {
    return '$min o más series';
  }

  @override
  String get routineCalcLoad => 'Calcular cargas';

  @override
  String get routineCalcPercent => 'Porcentaje inicial del 1RM';

  @override
  String get routineCalcStep => 'Cambio por serie (puntos porcentuales)';

  @override
  String get routineCalcHint =>
      'Usa 0 para repetir la carga o un valor negativo para reducirla.';

  @override
  String get routineCalcRange =>
      'Revisa la referencia y los porcentajes de las series.';

  @override
  String get routineCalcSubmit => 'Calcular';

  @override
  String get exercisePeriodRecords => 'Récords por ejercicio del periodo';

  @override
  String get kilogramSymbol => 'kg';

  @override
  String formattedKilograms(String weight) {
    return '$weight kg';
  }

  @override
  String get weightUnitLabel => 'Unidad de peso';

  @override
  String currentTrainingStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Racha actual: $count días',
      one: 'Racha actual: 1 día',
    );
    return '$_temp0';
  }

  @override
  String get plannedRestDay => 'Descanso programado';

  @override
  String get periodSummary => 'Resumen del periodo';

  @override
  String get periodBest => 'Mayor peso en este periodo';

  @override
  String calendarMonthSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días entrenados este mes',
      one: '1 día entrenado este mes',
      zero: 'Sin días entrenados este mes',
    );
    return '$_temp0';
  }

  @override
  String setsProgressCount(int done, int total) {
    return '$done de $total series';
  }

  @override
  String inboxUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notificaciones sin leer',
      one: '1 notificación sin leer',
      zero: 'Estás al día',
    );
    return '$_temp0';
  }

  @override
  String get inboxMarkAll => 'Marcar todas como leídas';

  @override
  String get inboxEarlier => 'Anteriores';

  @override
  String get inboxThisWeek => 'Esta semana';

  @override
  String get inboxToday => 'Hoy';

  @override
  String get appearanceTitle => 'Apariencia';

  @override
  String get appearanceSystem => 'Usar tema del sistema';

  @override
  String get appearanceLight => 'Claro';

  @override
  String get appearanceDark => 'Oscuro';

  @override
  String get recentTrainingWeek => 'Últimos 7 días';

  @override
  String get trainNavigation => 'Entrenar';

  @override
  String get progressNavigation => 'Progreso';

  @override
  String get activityDayEmpty => 'Sin entrenamiento registrado';

  @override
  String get activityDayCompleted => 'Día entrenado';

  @override
  String get accountUsername => 'Usuario de GymSAS';

  @override
  String get privacyPolicy => 'Aviso de privacidad';

  @override
  String get privacyOpenError => 'No se pudo abrir el aviso de privacidad.';

  @override
  String get accountDeletionTitle => 'Eliminar mi cuenta';

  @override
  String get accountDeletionExplanation =>
      'Solicita eliminar tu cuenta Gymzas y sus datos. Puede tardar hasta 30 días. Si tienes una suscripción, cancélala en la tienda donde la contrataste.';

  @override
  String get accountDeletionConfirm => 'Solicitar eliminación';

  @override
  String accountDeletionSent(String reference) {
    return 'Solicitud recibida. Referencia: $reference.';
  }

  @override
  String get accountDeletionError =>
      'No se pudo registrar la solicitud. Intenta de nuevo.';

  @override
  String get requiredPasswordTitle => 'Actualiza tu contraseña';

  @override
  String get requiredPasswordIntro =>
      'Elige una contraseña nueva para continuar en Gymzas.';

  @override
  String get requiredPasswordNew => 'Nueva contraseña';

  @override
  String get requiredPasswordConfirm => 'Confirma tu contraseña';

  @override
  String get requiredPasswordSave => 'Guardar contraseña';

  @override
  String get requiredPasswordBack => 'Volver al inicio de sesión';

  @override
  String get requiredPasswordPolicy =>
      'Usa al menos 8 caracteres, un número y un símbolo. El límite es de 72 bytes.';

  @override
  String get requiredPasswordMismatch => 'Las contraseñas no coinciden.';

  @override
  String get requiredPasswordSaved =>
      'Contraseña actualizada. Inicia sesión con tu nueva contraseña.';

  @override
  String get requiredPasswordExpired =>
      'El acceso temporal venció. Vuelve a iniciar sesión.';

  @override
  String get requiredPasswordInvalid =>
      'Elige una contraseña nueva que cumpla los requisitos y sea distinta de la anterior.';

  @override
  String get requiredPasswordSaveError =>
      'No fue posible guardar la contraseña. Intenta nuevamente.';

  @override
  String get ownPasswordTitle => 'Cambiar mi contraseña';

  @override
  String get ownPasswordIntro =>
      'Al guardar, tendrás que iniciar sesión con tu nueva contraseña.';

  @override
  String get ownPasswordCurrent => 'Contraseña actual';

  @override
  String get ownPasswordInvalid =>
      'Revisa tu contraseña actual y elige una contraseña nueva distinta.';

  @override
  String get ownPasswordSessionExpired =>
      'Tu sesión venció. Vuelve a iniciar sesión para cambiar tu contraseña.';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get routineAssignmentInvalid =>
      'No se pudo guardar la rutina. Intenta de nuevo.';

  @override
  String routinePlanDayLimit(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: 'Tu plan permite hasta $limit días por semana en cada rutina.',
      one: 'Tu plan permite hasta 1 día por semana en cada rutina.',
    );
    return '$_temp0';
  }

  @override
  String get routineStartDateInPast =>
      'Elige una fecha de inicio que no haya pasado.';

  @override
  String get routineStartDateRequired =>
      'Elige una fecha de inicio para la rutina.';

  @override
  String get routineTrainingDayRequired =>
      'Selecciona al menos un día de entrenamiento.';

  @override
  String get routineExercisePerDayRequired =>
      'Agrega un ejercicio en cada día de entrenamiento que esté vacío.';

  @override
  String routineExercisePerDayMaximum(int maximum) {
    return 'Cada día admite hasta $maximum ejercicios. Quita los que sobren.';
  }

  @override
  String get routineExerciseUnavailable =>
      'Un ejercicio ya no está disponible. Reemplázalo desde el catálogo.';

  @override
  String get routineSelectedMethodUnavailable =>
      'Un método seleccionado ya no está disponible. Cámbialo o quítalo para guardar la rutina.';

  @override
  String get routineSelectedMethodSettingsInvalid =>
      'Revisa la configuración del método y sus ejercicios vinculados, o quita el método para guardar la rutina.';

  @override
  String get routineSetTargetsInvalid =>
      'Revisa las repeticiones, las cargas y el orden en la configuración de series.';

  @override
  String get routineAssignmentAuth =>
      'Tu sesión expiró. Inicia sesión nuevamente.';

  @override
  String get routineAssignmentForbidden =>
      'No tienes permisos para asignar esta rutina.';

  @override
  String get routineAssignmentConflict =>
      'La rutina cambió o ya existe. Actualiza e intenta de nuevo.';

  @override
  String get routineAssignmentQuota =>
      'Alcanzaste el límite de rutinas de tu plan.';

  @override
  String get routineAssignmentNetwork =>
      'No fue posible conectar con el servicio. Intenta nuevamente.';

  @override
  String get routineAssignmentError => 'No fue posible asignar la rutina.';

  @override
  String get routineAssignmentMissing =>
      'Primero crea una rutina para poder asignarla.';

  @override
  String get routineAssignmentNoClients =>
      'No hay clientes activos para asignar.';

  @override
  String routineTrainingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días de entrenamiento',
      one: '1 día de entrenamiento',
    );
    return '$_temp0';
  }

  @override
  String get pushRemovalPending =>
      'Desactivación pendiente en el servidor. Se reintentará al recuperar conexión con esta cuenta.';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notificationsDescription =>
      'Permisos del dispositivo y estado de solicitudes';

  @override
  String get notificationQuotaTitle => 'Cuota de notificaciones';

  @override
  String get notificationQuotaLoading => 'Consultando cuota…';

  @override
  String get notificationQuotaUnavailable =>
      'No se pudo comprobar la cuota. Actualiza antes de confirmar.';

  @override
  String get notificationQuotaDisabled =>
      'Las notificaciones no están habilitadas en este plan.';

  @override
  String get notificationQuotaUnlimited =>
      'Notificaciones sin límite. El servidor revalidará los permisos.';

  @override
  String notificationQuotaRemaining(int remaining, int reserved) {
    return 'Disponibles: $remaining. Reservadas: $reserved.';
  }

  @override
  String get notificationQuotaStale =>
      'Cuota guardada, sin comprobar ahora. Se revalidará al recuperar conexión.';

  @override
  String notificationQuotaReset(String date) {
    return 'Reinicio de cuota: $date UTC';
  }

  @override
  String get notificationQuotaExhausted =>
      'No quedan notificaciones disponibles en este período.';

  @override
  String get notificationRefresh => 'Actualizar estado y cuota';

  @override
  String get notificationNotifyClient => 'Notificar al cliente';

  @override
  String get notificationConfirmTitle => '¿Notificar al cliente?';

  @override
  String get notificationConfirmBody =>
      'La rutina ya está confirmada en el servidor. Si no hay conexión, guardaremos tu decisión para enviarla cuando vuelva, revalidando permisos y cuota.';

  @override
  String get notificationConfirm => 'Confirmar notificación';

  @override
  String get notificationCancel => 'Ahora no';

  @override
  String get notificationReady =>
      'Rutina confirmada en el servidor. No se ha solicitado una notificación.';

  @override
  String get notificationQueued =>
      'Decisión guardada en este dispositivo; esperando confirmación del servidor.';

  @override
  String notificationPending(String brandName) {
    return 'Solicitud aceptada por $brandName; envío pendiente.';
  }

  @override
  String get notificationProcessing => 'El servidor está procesando el envío.';

  @override
  String get notificationAccepted =>
      'Aceptada por el proveedor push. No confirma entrega ni lectura.';

  @override
  String get notificationFailed =>
      'El envío falló definitivamente. La rutina sigue disponible.';

  @override
  String get notificationUncertain =>
      'Resultado incierto. La cuota sigue reservada; no se repetirá automáticamente.';

  @override
  String get notificationNoDevices =>
      'El cliente no tiene dispositivos registrados para recibir notificaciones.';

  @override
  String get notificationRetry => 'Reintentar la misma solicitud';

  @override
  String get notificationRiskTitle => 'El cliente podría recibir un duplicado';

  @override
  String get notificationRiskBody =>
      'El proveedor pudo aceptar el envío anterior. Este reintento requiere tu confirmación y conservará la misma solicitud y cuota.';

  @override
  String get notificationHistoryEmpty =>
      'Aquí aparecerán las rutinas confirmadas y sus notificaciones.';

  @override
  String get notificationErrorNetwork =>
      'Sin conexión con el servicio. La decisión permanece guardada.';

  @override
  String get notificationErrorAuth =>
      'Inicia sesión nuevamente para enviar o consultar notificaciones.';

  @override
  String get notificationErrorForbidden =>
      'No tienes acceso a esta solicitud o la suscripción no está activa.';

  @override
  String get notificationErrorConflict =>
      'El servidor no permite este reintento. Actualiza el estado y revisa la solicitud.';

  @override
  String get notificationErrorStorage =>
      'No se pudo guardar en el dispositivo. No se ha confirmado un nuevo envío.';

  @override
  String get notificationErrorContentBlocked =>
      'No se envió la notificación porque contiene lenguaje ofensivo. Si reincides, tu suscripción será cancelada.';

  @override
  String get notificationErrorGeneric =>
      'No se pudo completar la operación de notificación. La rutina no se modifica.';

  @override
  String get pushDeviceTitle => 'Recibir notificaciones en este dispositivo';

  @override
  String get pushEnable => 'Activar notificaciones';

  @override
  String get pushDisable => 'Desactivar en este dispositivo';

  @override
  String get pushDisabled =>
      'Desactivadas. Puedes seguir usando tus rutinas sin conexión.';

  @override
  String get pushRegistered => 'Dispositivo registrado para esta cuenta.';

  @override
  String get pushRegistering => 'Registrando el dispositivo…';

  @override
  String get pushWaiting =>
      'Permiso concedido. Registro pendiente; se reintentará al recuperar conexión.';

  @override
  String get pushDenied =>
      'Permiso denegado. Actívalo en los ajustes del dispositivo y vuelve a comprobar.';

  @override
  String get pushUnsupported =>
      'Las notificaciones push están disponibles en Android y iOS.';

  @override
  String get pushVerifying => 'Comprobando acceso a la rutina en el servidor…';

  @override
  String get pushAccessUnavailable =>
      'No se pudo comprobar tu acceso. Conéctate y vuelve a intentarlo. Tus rutinas descargadas siguen disponibles desde Inicio.';

  @override
  String routineAssignmentPartial(int count) {
    return 'Rutinas confirmadas: $count. Puedes reintentar las asignaciones pendientes sin repetir las completadas.';
  }

  @override
  String offlinePending(int count) {
    return '$count cambios guardados en este dispositivo, pendientes de sincronizar.';
  }

  @override
  String get noInternetLabel => 'Sin conexión a internet';

  @override
  String get offlineDisconnected =>
      'Sin conexión con el servidor. Los cambios locales se enviarán al reconectar.';

  @override
  String get offlineSyncing => 'Sincronizando tus rutinas y entrenamientos…';

  @override
  String get offlineAuthRequired =>
      'Puedes usar tus datos locales. Inicia sesión de nuevo para sincronizar.';

  @override
  String get offlineConflict =>
      'El servidor rechazó un cambio. Se conservó localmente; revisa antes de reintentar.';

  @override
  String get offlineStorageError =>
      'No se pudo guardar en este dispositivo. No cierres la app; reintenta.';

  @override
  String get offlineRetry => 'Reintentar';

  @override
  String get offlineSignIn => 'Ingresar';

  @override
  String get emailAccountOpen => 'Entrar con correo';

  @override
  String get emailAccountCreate => 'Crear cuenta individual';

  @override
  String get emailAccountHaveAccount => 'Ya tengo una cuenta';

  @override
  String get emailAccountAddress => 'Correo electrónico';

  @override
  String get emailAccountInvalidAddress =>
      'Escribe un correo completo, por ejemplo nombre@gmail.com.';

  @override
  String emailAccountSuggestion(String email) {
    return '¿Quisiste escribir $email?';
  }

  @override
  String get emailAccountNotAccepted =>
      'Ese correo no puede recibir mensajes. Revisa que esté bien escrito y no uses correos temporales.';

  @override
  String get emailAccountLimitReached =>
      'Llegaste al límite de correos. Puedes pedir 2 cambios de contraseña cada 30 días y 3 correos de verificación al día. Revisa tu correo no deseado o escribe a soporte@gymzas.com.';

  @override
  String get emailAccountPasswordHint => 'Usa al menos 8 caracteres.';

  @override
  String get emailAccountWeakPassword =>
      'Elige una contraseña más segura e inténtalo de nuevo.';

  @override
  String get emailAccountAlreadyInUse =>
      'Ya hay una cuenta con ese correo. Entra con el acceso que configuraste.';

  @override
  String get emailAccountVerify =>
      'Abre el enlace de verificación de tu correo. Luego vuelve aquí para continuar.';

  @override
  String get emailAccountVerifyContinue => 'Ya confirmé mi correo';

  @override
  String get emailAccountResendVerification => 'Reenviar verificación';

  @override
  String get emailAccountVerificationSent =>
      'Si falta confirmar tu correo, recibirás otro enlace.';

  @override
  String get emailAccountForgotPassword => 'Olvidé mi contraseña';

  @override
  String get emailAccountResetSent =>
      'Si hay una cuenta asociada, recibirás un enlace para restablecer tu contraseña.';

  @override
  String get emailAccountDeletePending => 'Eliminar mi registro pendiente';

  @override
  String get emailAccountDeletePendingConfirm =>
      'Se eliminará tu registro pendiente de confirmar. Puedes volver a registrarte después.';

  @override
  String get emailAccountPendingDeleted => 'Se eliminó tu registro pendiente.';

  @override
  String get emailAccountCompleteProfile => 'Completa tu cuenta individual';

  @override
  String get onboardingBackupPasswordLabel => 'Contraseña local de respaldo';

  @override
  String get onboardingBackupPasswordHelp =>
      'Sirve para entrar con tu usuario de GymSAS y usar el portal de eliminación. Elige una distinta a la del correo.';

  @override
  String get loginGoogleButton => 'Continuar con Google';

  @override
  String get loginLoading => 'Iniciando sesión…';

  @override
  String get loginGoogleLoading => 'Conectando con Google…';

  @override
  String get authLoadingMessage =>
      'Estamos verificando tu acceso. Esto puede tardar unos momentos.';

  @override
  String get onboardingLoading => 'Creando tu cuenta…';

  @override
  String get onboardingCreateButton => 'Crear cuenta individual';

  @override
  String get sessionRestoring => 'Recuperando tu sesión…';

  @override
  String get loadingData => 'Cargando información…';

  @override
  String get progressRangeTooLong =>
      'Selecciona como máximo un año por consulta; puedes consultar periodos anteriores dentro de tu plan.';

  @override
  String get progressSets => 'Series completadas';

  @override
  String get progressRepetitions => 'Repeticiones';

  @override
  String get progressWeight => 'Peso máximo (kg)';

  @override
  String get progressVolume => 'Volumen de carga (kg × reps)';

  @override
  String get progressSessions => 'Sesiones';

  @override
  String get progressTrainingDays => 'Días de entrenamiento';

  @override
  String get progressDaily => 'Diario';

  @override
  String get progressWeekly => 'Semanal';

  @override
  String get progressMonthly => 'Mensual';

  @override
  String get progressMetric => 'Métrica';

  @override
  String get progressExercise => 'Ejercicio';

  @override
  String get progressAllExercises => 'Todos los ejercicios';

  @override
  String get progressNoMeasurement => 'Sin medición de carga';

  @override
  String get progressHistoryDenied =>
      'Tu suscripción no permite consultar este periodo.';

  @override
  String get progressLoadError =>
      'No pudimos cargar tu progreso. Intenta de nuevo.';

  @override
  String get progressRetry => 'Reintentar';

  @override
  String get progressEmpty =>
      'Aún no hay sesiones completadas en este periodo.';

  @override
  String get progressLegacyWarning =>
      'Hay sesiones sin series registradas. Cuentan para frecuencia, pero su peso y repeticiones no se pueden recuperar.';

  @override
  String get progressDetails => 'Ver valores por periodo';

  @override
  String get progressUnlimited =>
      'Historial sin límite por plan. Consulta hasta un año a la vez.';

  @override
  String progressHistoryMonths(int months) {
    return 'Tu plan permite consultar los últimos $months meses.';
  }

  @override
  String get progressMetricHelp =>
      'Se incluyen series marcadas como terminadas de sesiones completadas. El volumen suma kg × repeticiones con carga registrada. La semana inicia el lunes; se usa el huso horario actual del dispositivo.';

  @override
  String get progressInvalidSet =>
      'Ingresa repeticiones mayores a cero y un peso válido (kg). Deja el peso vacío si no aplica.';

  @override
  String get progressSaveError =>
      'No se pudo guardar en este dispositivo. Reintenta antes de salir.';

  @override
  String get progressSaving => 'Guardando en este dispositivo…';

  @override
  String get appTitle => 'Gymzas';

  @override
  String get loginSubtitle =>
      'Inicia sesión con las credenciales de tu gimnasio.';

  @override
  String get loginSubtitleWithGoogle =>
      'Inicia sesión con las credenciales de tu gimnasio o con Google.';

  @override
  String get loginSubtitleWithEmail =>
      'Inicia sesión con las credenciales de tu gimnasio o con tu correo.';

  @override
  String get usernameLabel => 'Usuario';

  @override
  String get usernameHint => 'tu_usuario';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get passwordHint => 'Tu contraseña';

  @override
  String get loginButton => 'Iniciar sesión';

  @override
  String get roleAutoDetected =>
      'El tipo de acceso se detecta automáticamente.';

  @override
  String get validationUserRequired => 'Ingresa tu usuario';

  @override
  String validationUserMinLength(int min) {
    return 'El usuario debe tener al menos $min caracteres';
  }

  @override
  String get validationPasswordRequired => 'Ingresa tu contraseña';

  @override
  String validationPasswordMinLength(int min) {
    return 'La contraseña debe tener al menos $min caracteres';
  }

  @override
  String get errorConfigMissing =>
      'La configuración del gimnasio está incompleta';

  @override
  String get errorInvalidCredentials => 'Usuario o contraseña incorrectos';

  @override
  String get errorAuthUnavailable => 'El servicio de acceso no está disponible';

  @override
  String get errorServer => 'El servidor no pudo completar la solicitud';

  @override
  String get errorInvalidResponse => 'La respuesta del servidor no es válida';

  @override
  String get errorTimeout => 'El servidor tardó demasiado en responder';

  @override
  String get errorNetwork =>
      'No se pudo conectar con el servidor. Revisa tu conexión.';

  @override
  String get errorInvalidSession => 'El servidor devolvió una sesión no válida';

  @override
  String get errorTenantAccessExpired =>
      'La suscripción de tu gimnasio venció. Contacta a tu gimnasio.';

  @override
  String get errorIncompleteSession =>
      'El servidor devolvió una sesión incompleta';

  @override
  String get errorUnexpected => 'Ocurrió un error inesperado';

  @override
  String get logoutTooltip => 'Cerrar sesión';

  @override
  String get trainerRole => 'Entrenador';

  @override
  String get advisedRole => 'Asesorado';

  @override
  String get onboardingBirthdateLabel => 'Fecha de nacimiento';

  @override
  String get onboardingBirthdateRequired => 'Selecciona tu fecha de nacimiento';

  @override
  String get onboardingGenderLabel => 'Sexo';

  @override
  String get onboardingGenderRequired => 'Selecciona tu sexo';

  @override
  String get onboardingGenderMale => 'Masculino';

  @override
  String get onboardingGenderFemale => 'Femenino';

  @override
  String get onboardingGenderOther => 'Otro';

  @override
  String greeting(String user) {
    return 'Hola, $user';
  }

  @override
  String get quickActionsTitle => 'Accesos rápidos';

  @override
  String get metricUnavailable => '--';

  @override
  String get trainerHeadline =>
      'Gestiona a tus asesorados y prepara sus próximas rutinas.';

  @override
  String get trainerActiveClients => 'Asesorados activos';

  @override
  String get trainerAssignedWorkouts => 'Rutinas asignadas';

  @override
  String get trainerPending => 'Pendientes';

  @override
  String get trainerClientsAction => 'Mis asesorados';

  @override
  String get trainerClientsActionDescription =>
      'Consulta perfiles y seguimiento';

  @override
  String get trainerCreateWorkoutAction => 'Crear rutina';

  @override
  String get trainerCreateWorkoutActionDescription =>
      'Arma y asigna un nuevo entrenamiento';

  @override
  String get exerciseCatalogAction => 'Catálogo de ejercicios';

  @override
  String get exerciseCatalogActionDescription =>
      'Explora ejercicios por músculo y nivel';

  @override
  String get advisedHeadline =>
      'Tu entrenamiento y progreso, en un solo lugar.';

  @override
  String get advisedWorkouts => 'Entrenamientos';

  @override
  String get advisedWeeklyStreak => 'Racha semanal';

  @override
  String get advisedProgress => 'Series completadas';

  @override
  String get advisedProgressLatestSession =>
      'Series completadas de la última sesión con registros';

  @override
  String get advisedProgressNoData => 'Sin datos';

  @override
  String get todayWorkoutAction => 'Entrenamiento de hoy';

  @override
  String get todayWorkoutActionDescription =>
      'Consulta ejercicios, series y repeticiones';

  @override
  String get selfCreateRoutineAction => 'Crear mi rutina';

  @override
  String get selfCreateRoutineActionDescription =>
      'Diseña y guarda una rutina personal para entrenar por tu cuenta';

  @override
  String get selfRoutineSaved =>
      'Tu rutina personal fue guardada correctamente.';

  @override
  String get homeTabLabel => 'Inicio';

  @override
  String get calendarTabLabel => 'Calendario';

  @override
  String get myGymTabLabel => 'Mi gimnasio';

  @override
  String get plansTabLabel => 'Planes';

  @override
  String get myGymTitle => 'Acerca de mi gimnasio';

  @override
  String get myGymDescription =>
      'Consulta la identidad de tu gimnasio y la vigencia de tu mensualidad.';

  @override
  String get gymMembershipTenantLabel => 'Gimnasio asociado a tu cuenta';

  @override
  String get gymMembershipTitle => 'Vencimiento de mensualidad';

  @override
  String get gymMembershipDescription =>
      'Esta fecha es administrada por tu gimnasio desde su panel.';

  @override
  String get gymMembershipLoading => 'Consultando tu mensualidad…';

  @override
  String get gymMembershipLoadError =>
      'No pudimos consultar la fecha de tu mensualidad.';

  @override
  String get gymMembershipRetry => 'Reintentar';

  @override
  String get gymMembershipNotConfigured => 'Sin fecha configurada';

  @override
  String get gymMembershipAskGym =>
      'Solicita a tu gimnasio que configure tu vencimiento.';

  @override
  String get gymMembershipExpired =>
      'La fecha registrada ya venció. Consulta a tu gimnasio.';

  @override
  String get gymMembershipActive =>
      'Tu mensualidad está vigente hasta esta fecha.';

  @override
  String get gymMembershipReminderTitle => 'Tu mensualidad está por vencer';

  @override
  String gymMembershipReminderBody(int days, String date, String brandName) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'vence en $days días',
      one: 'vence mañana',
      zero: 'vence hoy',
    );
    return 'Tu mensualidad de $brandName $_temp0, el $date. Renueva con tu gimnasio para mantener tu acceso.';
  }

  @override
  String get gymMembershipReminderDismiss => 'Entendido';

  @override
  String get gymMembershipReminderViewGym => 'Ver mi gimnasio';

  @override
  String completedWorkoutsStat(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas completadas',
      one: '1 rutina completada',
      zero: '0 rutinas completadas',
    );
    return '$_temp0';
  }

  @override
  String get myProgressAction => 'Mi progreso';

  @override
  String get myProgressActionDescription => 'Revisa tus avances y registros';

  @override
  String get myTrainerAction => 'Mi entrenador';

  @override
  String get myTrainerActionDescription =>
      'Consulta la información de tu entrenador';

  @override
  String get trainerSummaryNotFound =>
      'No se encontró la información del entrenador.';

  @override
  String get myTrainersEmpty => 'No tienes entrenadores asignados.';

  @override
  String get trainerSummaryAboutTitle => 'Acerca del entrenador';

  @override
  String get trainerSummaryDetailsTitle => 'Información profesional';

  @override
  String get trainerSummaryPlanLabel => 'Plan';

  @override
  String get trainerSummaryStatusLabel => 'Estado';

  @override
  String get trainerSummaryExperienceLabel => 'Experiencia';

  @override
  String trainerSummaryExperienceYears(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String get trainerSummaryCertificationsTitle => 'Certificaciones';

  @override
  String get commonBack => 'Volver';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonFinish => 'Finalizar';

  @override
  String get commonAdd => 'Agregar';

  @override
  String get commonUse => 'Usar';

  @override
  String get filtersTitle => 'Filtros';

  @override
  String get searchExercisesHint => 'Buscar ejercicios...';

  @override
  String get muscleGroupLabel => 'Grupo muscular';

  @override
  String get equipmentLabel => 'Equipo';

  @override
  String get noExercisesFound =>
      'No se encontraron ejercicios con esos filtros.';

  @override
  String get clientNotFound => 'No se encontró el asesorado.';

  @override
  String get assignRoutineAction => 'Asignar rutina';

  @override
  String clientSince(Object date) {
    return 'Cliente desde: $date';
  }

  @override
  String get ageLabel => 'Edad';

  @override
  String get currentWeightLabel => 'Peso actual';

  @override
  String get goalLabel => 'Objetivo';

  @override
  String get currentRoutineTitle => 'Rutina actual';

  @override
  String get routineHistoryTitle => 'Historial de rutinas';

  @override
  String get routineHistorySubtitle => 'Rutinas anteriores completadas';

  @override
  String get activeStatus => 'En curso';

  @override
  String get startLabel => 'Inicio';

  @override
  String get daysPerWeekLabel => 'Días/semana';

  @override
  String get progressLabel => 'Progreso';

  @override
  String get endLabel => 'Finaliza';

  @override
  String exerciseCount(Object count) {
    return '$count ejercicios';
  }

  @override
  String levelValue(Object level) {
    return 'Nivel: $level';
  }

  @override
  String routineHistoryEntry(Object date, Object duration) {
    return '$duration - Completado: $date';
  }

  @override
  String get assignRoutineTitle => 'Asignar rutina';

  @override
  String get selectSavedRoutine => 'Selecciona una rutina ya creada';

  @override
  String get startDateLabel => 'Fecha de inicio';

  @override
  String get durationWeeksLabel => 'Duración (semanas)';

  @override
  String get availableRoutinesTitle => 'Rutinas disponibles';

  @override
  String get selectClientsTitle => 'Seleccionar asesorado(s)';

  @override
  String selectedClientsCount(Object count) {
    return '$count asesorado(s) seleccionado(s)';
  }

  @override
  String get sendNotificationTitle => 'Enviar notificación';

  @override
  String get sendNotificationDescription =>
      'Los asesorados recibirán una notificación de la nueva rutina';

  @override
  String get summaryTitle => 'Resumen';

  @override
  String get routineLabel => 'Rutina';

  @override
  String get noSelection => 'Sin seleccionar';

  @override
  String get durationLabel => 'Duración';

  @override
  String get exercisesLabel => 'Ejercicios';

  @override
  String get clientsLabel => 'Asesorados';

  @override
  String weeksValue(Object count) {
    return '$count semanas';
  }

  @override
  String routinePublished(Object count) {
    return 'Rutina publicada para $count asesorado(s).';
  }

  @override
  String get publishRoutineAction => 'Publicar rutina';

  @override
  String get selectedAction => 'Seleccionada';

  @override
  String routineMetadata(Object exercises, Object weeks) {
    return '$weeks semanas - $exercises ejercicios';
  }

  @override
  String get createRoutineNameRequired =>
      'Agrega un nombre antes de guardar la rutina.';

  @override
  String createRoutineDurationRange(int minimum, int maximum) {
    return 'Ingresa una duración de $minimum a $maximum semanas.';
  }

  @override
  String createRoutineIncompleteDays(Object days) {
    return 'Agrega al menos un ejercicio en $days.';
  }

  @override
  String createRoutineTooManyExercises(String day, int maximum) {
    return '$day admite hasta $maximum ejercicios. Quita los que sobren.';
  }

  @override
  String createRoutineExerciseValueRange(
    String day,
    String exercise,
    String field,
    int maximum,
  ) {
    return '$day · $exercise. $field debe estar entre 1 y $maximum.';
  }

  @override
  String createRoutineNumberRange(int maximum) {
    return 'De 1 a $maximum';
  }

  @override
  String get createRoutineFieldRequired => 'Completa este campo.';

  @override
  String get saveRoutineAction => 'Guardar rutina';

  @override
  String get routineNameLabel => 'Nombre de la rutina';

  @override
  String get newRoutineHint => 'Nueva rutina';

  @override
  String weeklyRoutineRules(Object weeks) {
    return 'La rutina debe durar al menos $weeks semanas y tener al menos un ejercicio por día de entrenamiento.';
  }

  @override
  String get addExerciseAction => 'Agregar ejercicio';

  @override
  String get searchExerciseAction => 'Buscar ejercicio';

  @override
  String get selectExercisesAction => 'Seleccionar ejercicios';

  @override
  String selectedExercisesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
      zero: 'Ningún ejercicio seleccionado',
    );
    return '$_temp0';
  }

  @override
  String addSelectedExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Agregar $count ejercicios',
      one: 'Agregar 1 ejercicio',
      zero: 'Agregar ejercicios',
    );
    return '$_temp0';
  }

  @override
  String exercisesAddedToDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se agregaron $count ejercicios al día.',
      one: 'Se agregó 1 ejercicio al día.',
    );
    return '$_temp0';
  }

  @override
  String get selectedExercisesAlreadyAdded =>
      'Los ejercicios seleccionados ya están incluidos en este día.';

  @override
  String get removeSelectionAction => 'Quitar selección';

  @override
  String get emptyRoutineDay =>
      'Selecciona al menos un ejercicio para este día.';

  @override
  String get exerciseLabel => 'Ejercicio';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get setsLabel => 'Series';

  @override
  String get trainingChooseMethod => 'Elegir método de entrenamiento';

  @override
  String get trainingOptionalMethod => 'Método de entrenamiento (opcional)';

  @override
  String get trainingMethodHowTo => 'Cómo hacerlo';

  @override
  String get trainingChangeMethod => 'Cambiar método';

  @override
  String get trainingAddMethod => 'Agregar método';

  @override
  String get trainingEditMethod => 'Editar método';

  @override
  String get trainingCustomizeMethod => 'Personalizar método';

  @override
  String get trainingCustomizeMethodHint =>
      'Tu gimnasio usará esta adaptación en sus rutinas.';

  @override
  String get trainingMethodSpanish => 'Español';

  @override
  String get trainingMethodEnglish => 'Inglés';

  @override
  String get trainingMethodName => 'Nombre';

  @override
  String get trainingMethodDescription => 'Descripción';

  @override
  String get trainingMethodFieldRequired => 'Completa este campo.';

  @override
  String get trainingMethodSaveAndUse => 'Guardar y usar';

  @override
  String get trainingMethodSaving => 'Guardando…';

  @override
  String get trainingMethodSaveFailed =>
      'No se pudo guardar el método. Verifica tu conexión e inténtalo de nuevo.';

  @override
  String get trainingMethodEditConflict =>
      'El método cambió. Vuelve al selector y abre la versión actualizada.';

  @override
  String get trainingSearchMethods => 'Buscar métodos';

  @override
  String get trainingRemoveMethod => 'Quitar método';

  @override
  String get trainingMethodUnavailable =>
      'El método de entrenamiento no está disponible.';

  @override
  String get trainingRetryMethods => 'Volver a intentar';

  @override
  String get trainingMethodsNoResults => 'No hay métodos con ese nombre.';

  @override
  String get repsLabel => 'Reps';

  @override
  String get weightLabel => 'Peso';

  @override
  String get restLabel => 'Descanso';

  @override
  String get todayRoutineTitle => 'Rutina de hoy';

  @override
  String exerciseProgress(Object completed, Object total) {
    return '$completed de $total ejercicios';
  }

  @override
  String get completedStatus => 'Completada';

  @override
  String get estimatedDurationLabel => 'Duración estimada';

  @override
  String minutesValue(Object count) {
    return '$count minutos';
  }

  @override
  String get totalSetsLabel => 'Total de series';

  @override
  String setsValue(Object count) {
    return '$count series';
  }

  @override
  String exercisePosition(Object current, Object total) {
    return 'Ejercicio $current de $total';
  }

  @override
  String setLabel(Object number) {
    return 'Serie $number';
  }

  @override
  String get completeSetAction => 'Marcar serie como terminada';

  @override
  String get setCompletedStatus => 'Serie terminada';

  @override
  String get completeAndContinue => 'Completar y seguir';

  @override
  String get restBetweenSets => 'Descanso entre series';

  @override
  String get restBlockedMessage =>
      'Puedes continuar cuando quieras o saltar el descanso.';

  @override
  String get skipRestLabel => 'Saltar descanso';

  @override
  String previousSetReps(int reps) {
    return 'Anterior: $reps reps';
  }

  @override
  String previousSetWeightAndReps(String weight, int reps) {
    return 'Anterior: $weight kg × $reps reps';
  }

  @override
  String get usePreviousSet => 'Usar valores anteriores';

  @override
  String sessionElapsedValue(String time) {
    return '$time de sesión';
  }

  @override
  String sessionSetsValue(int completed, int total) {
    return '$completed de $total series';
  }

  @override
  String get finishWorkoutShortAction => 'Finalizar';

  @override
  String get weightUnitShort => 'kg';

  @override
  String get repsUnitShort => 'reps';

  @override
  String setLoadValue(String weight, int reps) {
    return '$weight kg × $reps';
  }

  @override
  String finishSetAction(int number) {
    return 'Terminé la serie $number';
  }

  @override
  String startSetAction(int number) {
    return 'Empezar serie $number';
  }

  @override
  String restUpcoming(String time) {
    return 'Al terminar empieza un descanso de $time';
  }

  @override
  String restNextSet(int number) {
    return 'Sigue la serie $number';
  }

  @override
  String restGoToSet(int number) {
    return 'A la serie $number';
  }

  @override
  String restEndedAgo(String time) {
    return 'El descanso terminó hace $time';
  }

  @override
  String get restLessLabel => '−15 s';

  @override
  String get restMoreLabel => '+15 s';

  @override
  String get restLessSemantics => 'Quitar 15 segundos de descanso';

  @override
  String get restMoreSemantics => 'Añadir 15 segundos de descanso';

  @override
  String get skipRestShortLabel => 'Saltar';

  @override
  String restRemainingSemantics(String time) {
    return 'Quedan $time de descanso';
  }

  @override
  String get restAlertMute => 'Silenciar el aviso del descanso';

  @override
  String get restAlertUnmute => 'Activar el aviso del descanso';

  @override
  String get restAlertTitle => 'Se acabó el descanso';

  @override
  String restAlertBody(int number, String exercise) {
    return 'Te toca la serie $number de $exercise';
  }

  @override
  String get restAlertDelayedMessage =>
      'Con el teléfono bloqueado, el aviso puede llegar tarde.';

  @override
  String get restAlertDelayedAction => 'Permitir alarmas';

  @override
  String get restAlertBlockedMessage =>
      'Con el teléfono bloqueado no recibirás el aviso. Activa las notificaciones.';

  @override
  String get restAlertBlockedAction => 'Ajustes';

  @override
  String get upcomingExercisesLabel => 'Después';

  @override
  String get finishedExercisesLabel => 'Terminados';

  @override
  String previousSetLabel(String value) {
    return 'Anterior: $value';
  }

  @override
  String get sessionDurationLabel => 'Tiempo de sesión';

  @override
  String get workoutCompleted => 'Has completado la rutina de hoy';

  @override
  String get workoutCompletedDescription =>
      'Buen trabajo. Puedes volver al listado de ejercicios.';

  @override
  String get workoutSessionEmpty =>
      'Esta sesión todavía no contiene ejercicios.';

  @override
  String get workoutDayFallback => 'Día de entrenamiento';

  @override
  String exerciseForceMetadata(Object value) {
    return 'Tipo: $value';
  }

  @override
  String exerciseLevelMetadata(Object value) {
    return 'Nivel: $value';
  }

  @override
  String exerciseMechanicMetadata(Object value) {
    return 'Mecánica: $value';
  }

  @override
  String exerciseEquipmentMetadata(Object value) {
    return 'Equipo: $value';
  }

  @override
  String exerciseCategoryMetadata(Object value) {
    return 'Categoría: $value';
  }

  @override
  String exercisePrimaryMusclesMetadata(Object value) {
    return 'Músculos: $value';
  }

  @override
  String exerciseSecondaryMusclesMetadata(Object value) {
    return 'Secundarios: $value';
  }

  @override
  String get pauseSessionAction => 'Pausar sesión';

  @override
  String get finishWorkoutAction => 'Finalizar rutina';

  @override
  String get sessionActionsNoProgress =>
      'Completa al menos una serie para poder finalizar.';

  @override
  String sessionActionsIncomplete(Object completed, Object total) {
    return '$completed de $total series realizadas. Puedes finalizar o continuar.';
  }

  @override
  String get sessionActionsReady =>
      'Todas las series están realizadas. Ya puedes finalizar.';

  @override
  String get finishWorkoutConfirmationTitle => '¿Finalizar esta rutina?';

  @override
  String get finishWorkoutConfirmationDescription =>
      'La sesión se marcará como completada y ya no podrás registrar más series.';

  @override
  String get finishPartialWorkoutConfirmationTitle =>
      '¿Finalizar la rutina incompleta?';

  @override
  String finishPartialWorkoutConfirmationDescription(
    Object completed,
    Object remaining,
    Object total,
  ) {
    return 'Se guardarán $completed de $total series como realizadas. Las series pendientes ($remaining) quedarán como no realizadas.';
  }

  @override
  String get continueWorkoutAction => 'Seguir entrenando';

  @override
  String get startWorkoutAction => 'Iniciar entrenamiento';

  @override
  String get chooseWorkoutDay => 'Elige el día que vas a entrenar.';

  @override
  String get finishPartialWorkoutAction => 'Finalizar de todos modos';

  @override
  String get nextLabel => 'Siguiente:';

  @override
  String nextExerciseSummary(Object reps, Object sets) {
    return '$sets series x $reps reps';
  }

  @override
  String selectedClientLabel(Object name) {
    return 'Asesorado seleccionado: $name';
  }

  @override
  String get exerciseCatalogTitle => 'Catálogo de ejercicios';

  @override
  String get exerciseSearchHint => 'Buscar por nombre o identificador...';

  @override
  String exerciseResultsCount(Object count) {
    return '$count ejercicios';
  }

  @override
  String get exerciseFiltersAction => 'Filtrar';

  @override
  String get exerciseApplyFilters => 'Aplicar filtros';

  @override
  String get exerciseClearFilters => 'Limpiar filtros';

  @override
  String get exerciseLoadMore => 'Cargar más';

  @override
  String get exerciseEmptyTitle => 'No encontramos ejercicios';

  @override
  String get exerciseEmptyDescription =>
      'Prueba con otra búsqueda o elimina algunos filtros.';

  @override
  String get exerciseRetry => 'Reintentar';

  @override
  String get exerciseDetailsTitle => 'Detalle del ejercicio';

  @override
  String get exerciseInstructionsTitle => 'Instrucciones';

  @override
  String get exerciseNoInstructions =>
      'No hay instrucciones disponibles en este idioma.';

  @override
  String exerciseImagePosition(int position, int total) {
    return 'Imagen $position de $total';
  }

  @override
  String get exerciseImagePrevious => 'Imagen anterior';

  @override
  String get exerciseImageNext => 'Imagen siguiente';

  @override
  String get exerciseVideoTitle => 'Video de ejecución';

  @override
  String get exerciseVideoPlay => 'Ver video de ejecución';

  @override
  String get exerciseVideoAssign => 'Asignar video de YouTube';

  @override
  String get exerciseVideoEdit => 'Editar video de YouTube';

  @override
  String get exerciseVideoUrlLabel => 'Enlace de YouTube';

  @override
  String get exerciseVideoUrlHelp =>
      'Puedes pegar un enlace de YouTube, Shorts o youtu.be. Déjalo vacío para eliminarlo.';

  @override
  String get exerciseVideoInvalid =>
      'Ingresa un enlace HTTPS válido de YouTube.';

  @override
  String get exerciseVideoSave => 'Guardar video';

  @override
  String get exerciseVideoSaved =>
      'El video quedó asignado para este gimnasio.';

  @override
  String get exerciseVideoRemoved => 'Se eliminó el video de este ejercicio.';

  @override
  String get exerciseVideoSaveError => 'No fue posible guardar el video.';

  @override
  String get exerciseVideoOpenError => 'No fue posible abrir el video.';

  @override
  String get exerciseLevelLabel => 'Nivel';

  @override
  String get exerciseCategoryLabel => 'Categoría';

  @override
  String get exerciseMuscleLabel => 'Músculo principal';

  @override
  String get exerciseAllFilter => 'Todos';

  @override
  String get exerciseErrorUnauthorized =>
      'Tu sesión ya no permite consultar el catálogo.';

  @override
  String get exerciseErrorUnavailable =>
      'El catálogo no está disponible por el momento.';

  @override
  String get exerciseErrorServer => 'No se pudo consultar el catálogo.';

  @override
  String get exerciseErrorInvalidResponse =>
      'El catálogo devolvió una respuesta inválida.';

  @override
  String get exerciseErrorTimeout =>
      'El catálogo tardó demasiado en responder.';

  @override
  String get exerciseErrorNetwork => 'No se pudo conectar con el catálogo.';

  @override
  String get exerciseErrorUnexpected =>
      'Ocurrió un error inesperado al consultar ejercicios.';

  @override
  String get exerciseFilterBeginner => 'Principiante';

  @override
  String get exerciseFilterIntermediate => 'Intermedio';

  @override
  String get exerciseFilterExpert => 'Experto';

  @override
  String get exerciseFilterStrength => 'Fuerza';

  @override
  String get exerciseFilterStretching => 'Estiramiento';

  @override
  String get exerciseFilterCardio => 'Cardio';

  @override
  String get exerciseFilterPowerlifting => 'Powerlifting';

  @override
  String get exerciseFilterPlyometrics => 'Pliometría';

  @override
  String get exerciseFilterOlympicWeightlifting => 'Halterofilia olímpica';

  @override
  String get exerciseFilterStrongman => 'Strongman';

  @override
  String get exerciseFilterBands => 'Bandas';

  @override
  String get exerciseFilterBarbell => 'Barra';

  @override
  String get exerciseFilterBodyOnly => 'Peso corporal';

  @override
  String get exerciseFilterCable => 'Cable';

  @override
  String get exerciseFilterDumbbell => 'Mancuernas';

  @override
  String get exerciseFilterEzCurlBar => 'Barra Z';

  @override
  String get exerciseFilterExerciseBall => 'Pelota de ejercicio';

  @override
  String get exerciseFilterFoamRoll => 'Rodillo de espuma';

  @override
  String get exerciseFilterKettlebells => 'Kettlebells';

  @override
  String get exerciseFilterMachine => 'Máquina';

  @override
  String get exerciseFilterMedicineBall => 'Balón medicinal';

  @override
  String get exerciseFilterOther => 'Otro';

  @override
  String get exerciseFilterAbdominals => 'Abdominales';

  @override
  String get exerciseFilterAbductors => 'Abductores';

  @override
  String get exerciseFilterAdductors => 'Aductores';

  @override
  String get exerciseFilterBiceps => 'Bíceps';

  @override
  String get exerciseFilterCalves => 'Pantorrillas';

  @override
  String get exerciseFilterChest => 'Pecho';

  @override
  String get exerciseFilterForearms => 'Antebrazos';

  @override
  String get exerciseFilterGlutes => 'Glúteos';

  @override
  String get exerciseFilterHamstrings => 'Isquiotibiales';

  @override
  String get exerciseFilterLats => 'Dorsales';

  @override
  String get exerciseFilterLowerBack => 'Espalda baja';

  @override
  String get exerciseFilterMiddleBack => 'Espalda media';

  @override
  String get exerciseFilterNeck => 'Cuello';

  @override
  String get exerciseFilterQuadriceps => 'Cuádriceps';

  @override
  String get exerciseFilterShoulders => 'Hombros';

  @override
  String get exerciseFilterTraps => 'Trapecios';

  @override
  String get exerciseFilterTriceps => 'Tríceps';

  @override
  String get clientsEmptyTitle => 'No hay asesorados asignados';

  @override
  String get clientsEmptyDescription =>
      'Aquí aparecerán los asesorados que tengas asignados.';

  @override
  String assignedWorkoutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas asignadas',
      one: '1 rutina asignada',
      zero: 'Sin rutinas asignadas',
    );
    return '$_temp0';
  }

  @override
  String get clientDetailsTitle => 'Datos del asesorado';

  @override
  String get assignedRoutinesTitle => 'Rutinas asignadas';

  @override
  String get assignedRoutinesSubtitle =>
      'Entrenamientos asignados por este entrenador';

  @override
  String get assignedRoutinesEmpty =>
      'Este asesorado todavía no tiene rutinas asignadas.';

  @override
  String get myAssignedRoutinesEmpty => 'Aún no tienes rutinas asignadas.';

  @override
  String get birthdateLabel => 'Fecha de nacimiento';

  @override
  String get clientCreatedAtLabel => 'Registrado';

  @override
  String get goalsTitle => 'Objetivos';

  @override
  String get goalsEmpty => 'No se han registrado objetivos.';

  @override
  String get valueNotAvailable => 'No disponible';

  @override
  String weightKilograms(double weight) {
    return '$weight kg';
  }

  @override
  String workoutMetadata(int count, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$day · $count ejercicios',
      one: '$day · 1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String workoutPlannedMetadata(int count, String date, String day, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$day · $count ejercicios',
      one: '$day · 1 ejercicio',
    );
    String _temp1 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semanas',
      one: '1 semana',
    );
    return '$_temp0 · $_temp1 · Inicia $date';
  }

  @override
  String workoutWeeklyMetadata(
    int days,
    String date,
    int exercises,
    int weeks,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    String _temp1 = intl.Intl.pluralLogic(
      exercises,
      locale: localeName,
      other: '$exercises ejercicios',
      one: '1 ejercicio',
    );
    String _temp2 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semanas',
      one: '1 semana',
    );
    return '$_temp0 · $_temp1 · $_temp2 · Inicia $date';
  }

  @override
  String workoutDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String workoutExerciseDay(String day, String exerciseId) {
    return '$day: $exerciseId';
  }

  @override
  String workoutExerciseDaySetsReps(
    String day,
    String exerciseId,
    int sets,
    int reps,
  ) {
    return '$day: $exerciseId · $sets × $reps';
  }

  @override
  String workoutExerciseSetsReps(String exerciseId, int sets, int reps) {
    return '$exerciseId: $sets × $reps';
  }

  @override
  String get viewRoutineDetails => 'Ver detalle';

  @override
  String get pauseLabel => 'Pausar';

  @override
  String get routineDetailTitle => 'Detalle de rutina';

  @override
  String get routineNotFound => 'No se encontró la rutina.';

  @override
  String routineAssignedTo(String name) {
    return 'Asignada a $name';
  }

  @override
  String get weeklyPlanTitle => 'Plan semanal';

  @override
  String get weeklyPlanSubtitle =>
      'Abre cada día para consultar ejercicios, series, repeticiones y descanso.';

  @override
  String routineDayExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios programados',
      one: '1 ejercicio programado',
    );
    return '$_temp0';
  }

  @override
  String restSecondsValue(int count) {
    return '$count s';
  }

  @override
  String get inactiveStatus => 'Por iniciar';

  @override
  String get assignedStatus => 'Asignada';

  @override
  String get pendingStatus => 'Pendiente';

  @override
  String get weekdayMonday => 'Lunes';

  @override
  String get weekdayTuesday => 'Martes';

  @override
  String get weekdayWednesday => 'Miércoles';

  @override
  String get weekdayThursday => 'Jueves';

  @override
  String get weekdayFriday => 'Viernes';

  @override
  String get weekdaySaturday => 'Sábado';

  @override
  String get weekdaySunday => 'Domingo';

  @override
  String get dayNotAssigned => 'Día sin asignar';

  @override
  String get clientErrorUnauthorized =>
      'Tu sesión ya no permite consultar asesorados.';

  @override
  String get clientErrorUnavailable =>
      'El servicio de asesorados no está disponible por el momento.';

  @override
  String get clientErrorServer => 'No se pudieron consultar los asesorados.';

  @override
  String get clientErrorInvalidResponse =>
      'El servicio de asesorados devolvió una respuesta inválida.';

  @override
  String get clientErrorTimeout =>
      'El servicio de asesorados tardó demasiado en responder.';

  @override
  String get clientErrorNetwork =>
      'No se pudo conectar con el servicio de asesorados.';

  @override
  String get clientErrorUnexpected =>
      'Ocurrió un error inesperado al consultar asesorados.';

  @override
  String get personalPlansTitle => 'Planes personales';

  @override
  String get personalPlansCurrent => 'Plan actual';

  @override
  String get personalPlansFree => 'Gratis';

  @override
  String get personalPlansError => 'No se pudieron cargar los planes.';

  @override
  String get personalPlansEmpty => 'No hay planes disponibles por el momento.';

  @override
  String get personalPlansRetry => 'Volver a intentar';

  @override
  String get personalPlansRefresh => 'Consultar plan vigente';

  @override
  String get personalPlansPayerEmail => 'Correo para el pago';

  @override
  String get personalPlansInvalidEmail => 'Ingresa un correo válido.';

  @override
  String get personalPlansPaymentSubmitted =>
      'Pago enviado. El plan se actualizará cuando Mercado Pago confirme el cobro.';

  @override
  String get personalPlansPaymentCancelled => 'Cancelaste el pago.';

  @override
  String get personalPlansPaymentFailed =>
      'No se pudo completar el pago. Vuelve a intentarlo.';

  @override
  String get personalPlansCheckoutUnavailable =>
      'El pago no está disponible en este momento.';

  @override
  String get personalPlansOpeningCheckout => 'Abriendo el pago…';

  @override
  String get personalPlansRestore => 'Restaurar compras';

  @override
  String get personalPlansSubscribe => 'Suscribirme';

  @override
  String personalPlansMonthlyPrice(String price) {
    return '$price al mes';
  }

  @override
  String get personalPlansAppleTerms => 'Términos de uso de App Store';

  @override
  String get personalPlansStoreSubmitted =>
      'Consulta tu plan vigente para ver si se confirmó la compra.';

  @override
  String get personalPlansPay => 'Pagar con Mercado Pago';

  @override
  String get personalPlansTaxIncluded => 'Impuestos incluidos';

  @override
  String get personalPlansUnlimitedRoutines => 'Rutinas personales ilimitadas';

  @override
  String personalPlansWeeklyDays(int count) {
    return 'Hasta $count días semanales por rutina';
  }

  @override
  String get personalPlansUnlimitedHistory => 'Historial de progreso ilimitado';

  @override
  String personalPlansRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas personales',
      one: '1 rutina personal',
    );
    return '$_temp0';
  }

  @override
  String personalPlansHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses de historial',
      one: '1 mes de historial',
    );
    return '$_temp0';
  }

  @override
  String get editRoutineAction => 'Editar rutina';

  @override
  String get deleteRoutineAction => 'Eliminar rutina';

  @override
  String get deleteRoutineDescription =>
      'La rutina dejará de aparecer en la lista. Las sesiones registradas se conservarán.';

  @override
  String get routineChangesSaved => 'Cambios guardados.';

  @override
  String get routineDeleted => 'Rutina eliminada.';

  @override
  String get routineStartDateLabel => 'Fecha de inicio';

  @override
  String get routineManagementError =>
      'No se pudo actualizar la rutina. Intenta de nuevo.';

  @override
  String get settingsTabLabel => 'Ajustes';

  @override
  String get pushSettingsTitle => 'Notificaciones push';

  @override
  String get notificationInboxEmpty => 'Todavía no tienes notificaciones.';

  @override
  String get notificationInboxUnavailable =>
      'No se pudieron actualizar tus notificaciones.';

  @override
  String get notificationInboxRefresh => 'Actualizar notificaciones';

  @override
  String get workoutWallpaperTitle => 'Resumen del entrenamiento';

  @override
  String get workoutWallpaperCompleted => 'Entrenamiento terminado';

  @override
  String get workoutWallpaperSetsLabel => 'Series realizadas';

  @override
  String get workoutWallpaperReps => 'Repeticiones';

  @override
  String get workoutWallpaperVolume => 'Volumen';

  @override
  String workoutWallpaperSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String workoutWallpaperMoreExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count ejercicios',
      one: '+1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String workoutWallpaperHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String workoutWallpaperMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String workoutWallpaperSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get workoutWallpaperShare => 'Compartir';

  @override
  String get workoutWallpaperDownload => 'Descargar imagen';

  @override
  String get workoutWallpaperFull => 'Completa';

  @override
  String get workoutWallpaperCompact => 'Sin ejercicios';

  @override
  String get workoutWallpaperSaved => 'Imagen guardada.';

  @override
  String get workoutWallpaperExportError =>
      'No se pudo exportar la imagen. Intenta de nuevo.';

  @override
  String get workoutHistoryCompleted => 'Entrenamientos terminados';

  @override
  String get workoutHistoryMonthEmpty =>
      'Aún no hay entrenamientos terminados en este mes.';

  @override
  String get workoutHistoryRoutineFallback => 'Entrenamiento';

  @override
  String get workoutHistoryGenerateWallpaper =>
      'Generar imagen del entrenamiento';

  @override
  String workoutWallpaperQuotaRemaining(int remaining, int limit) {
    return '$remaining de $limit generaciones disponibles este mes';
  }

  @override
  String get workoutWallpaperQuotaExhausted =>
      'Se agotaron las generaciones de este mes.';

  @override
  String workoutWallpaperQuotaResets(String date) {
    return 'La cuota se reinicia el $date.';
  }

  @override
  String get workoutWallpaperQuotaUnavailable =>
      'Conéctate a internet para comprobar la cuota de imágenes.';

  @override
  String get workoutWallpaperSyncRequired =>
      'La imagen estará disponible cuando se sincronice el entrenamiento.';

  @override
  String get seriesTargetsTitle => 'Configurar series';

  @override
  String get seriesTargetsChainsHelp =>
      'Indica la carga base y el peso total de las cadenas por separado.';

  @override
  String get seriesTargetsWavesHelp =>
      'Fija la carga y las repeticiones de cada serie. Usa Agregar onda para iniciar el siguiente grupo.';

  @override
  String get seriesBaseWeightLabel => 'Carga base';

  @override
  String get seriesChainWeightLabel => 'Peso de cadenas';

  @override
  String get seriesTargetInvalidLoad => 'Ingresa de 0 a 10 000 kg.';

  @override
  String get seriesTargetInvalidReps => 'Ingresa de 1 a 1000.';

  @override
  String get seriesTargetAddSet => 'Agregar serie';

  @override
  String get seriesTargetAddWave => 'Agregar onda';

  @override
  String get seriesTargetRemoveSet => 'Quitar última serie';

  @override
  String get seriesTargetApply => 'Aplicar series';

  @override
  String get seriesTargetUseUniform => 'Usar series iguales';

  @override
  String get seriesTargetUse => 'Usar objetivo';

  @override
  String seriesWaveLabel(int number) {
    return 'Onda $number';
  }

  @override
  String seriesTargetsConfigured(int number) {
    return 'Editar $number series';
  }

  @override
  String seriesTargetReps(int number) {
    return 'Objetivo: $number reps';
  }

  @override
  String seriesTargetLoad(String weight) {
    return '$weight kg';
  }

  @override
  String seriesTargetChainLoad(String weight) {
    return '$weight kg de cadenas';
  }

  @override
  String get seriesFormulaTitle => 'Cálculo automático';

  @override
  String get seriesFormulaHelp =>
      'Completa los parámetros para calcular la pauta. Puedes ajustar los valores generados antes de guardar.';

  @override
  String get seriesFormulaInputInvalid =>
      'Ingresa un valor válido para este parámetro.';

  @override
  String get seriesFormulaInvalidResult =>
      'Ajusta los parámetros. Se permiten hasta 100 series, con pesos de 0 a 10 000 kg y de 1 a 1000 repeticiones.';

  @override
  String get seriesFormulaLoadStep => 'Cambio de peso por serie';

  @override
  String get seriesFormulaWaveStep => 'Cambio de peso entre ondas';

  @override
  String get seriesFormulaChains => 'Peso de cadenas por serie';

  @override
  String get seriesFormulaDrop => 'Reducción de peso por descarga';

  @override
  String get seriesFormulaFirstReps => 'Repeticiones iniciales';

  @override
  String get seriesFormulaRepStep => 'Cambio de repeticiones por serie';

  @override
  String get seriesFormulaRepDecrease => 'Repeticiones que se restan';

  @override
  String get seriesFormulaWaveSize => 'Series por onda';

  @override
  String get seriesFormulaWaves => 'Número de ondas';

  @override
  String get seriesFormulaBlocks => 'Número de bloques';

  @override
  String get seriesFormulaBlockSize => 'Repeticiones por bloque';

  @override
  String get seriesFormulaDropBlockReps => 'Repeticiones por descarga';

  @override
  String get seriesAscendingTitle => 'Configurar carga ascendente';

  @override
  String get seriesWavesTitle => 'Configurar ondas';

  @override
  String get seriesChainsTitle => 'Configurar carga con cadenas';

  @override
  String get seriesLadderTitle => 'Configurar escalera';

  @override
  String get seriesPyramidTitle => 'Configurar pirámide de carga fija';

  @override
  String seriesTargetCount(int count) {
    return '$count series pautadas';
  }

  @override
  String get seriesAscendingHint =>
      'Indica el peso inicial y el incremento. La carga pautada se calcula al escribir y puedes ajustar cada serie.';

  @override
  String get seriesAscendingManualHint =>
      'Indica la carga de cada serie. Cada peso debe superar al anterior.';

  @override
  String get seriesAscendingInitial => 'Peso inicial';

  @override
  String get seriesAscendingIncrement => 'Incremento por serie';

  @override
  String get seriesPrescribedLoad => 'Carga pautada';

  @override
  String get seriesAscendingLoadRequired => 'Indica la carga.';

  @override
  String get seriesAscendingOrderError => 'Supera la carga anterior.';

  @override
  String get seriesAscendingIncrementError =>
      'Ingresa un incremento mayor a 0.';

  @override
  String get seriesAscendingOverflowError =>
      'La última serie supera los 10 000 kg.';

  @override
  String get seriesLadderHint =>
      'Usa una sola carga y pauta los escalones de repeticiones.';

  @override
  String get seriesPyramidHint =>
      'Mantén una sola carga y pauta las repeticiones de cada serie de la pirámide.';

  @override
  String get methodSettingsConfigure => 'Configurar pauta';

  @override
  String methodSettingsTitle(String method) {
    return 'Pauta de $method';
  }

  @override
  String get methodSettingsApplied => 'Pauta del método';

  @override
  String get methodSettingMinutesUnit => 'min';

  @override
  String get methodSettingSecondsUnit => 's';

  @override
  String get methodSettingListHelp => 'Separa los valores con punto y coma.';

  @override
  String get methodSettingLineHelp => 'Escribe un paso por línea.';

  @override
  String get methodSettingExerciseRequired =>
      'Elige un ejercicio distinto del mismo día.';

  @override
  String methodSettingNumberRange(int min, int max) {
    return 'Rango de $min a $max';
  }

  @override
  String get methodSettingInvalidText =>
      'Usa hasta 20 pasos de 180 caracteres cada uno.';

  @override
  String get methodSettingSingleText => 'Usa hasta 180 caracteres.';

  @override
  String get methodSettingListLimit => 'Usa hasta 20 valores.';

  @override
  String get methodSettingPairs =>
      'Indica una carga y las repeticiones para cada descarga.';

  @override
  String get methodSettingZones => 'Indica las repeticiones para cada zona.';

  @override
  String get methodSettingHundred =>
      'Si divides la serie, los bloques deben sumar 100 repeticiones.';

  @override
  String get methodSettingReferenceSet => 'Serie de referencia';

  @override
  String get methodSettingBlockReps => 'Repeticiones por bloque';

  @override
  String get methodSettingIntraRest => 'Pausa entre bloques';

  @override
  String get methodSettingPrimerReps => 'Repeticiones de activación';

  @override
  String get methodSettingPrimerWeight => 'Carga de activación';

  @override
  String get methodSettingTransitionRest =>
      'Descanso antes del bloque principal';

  @override
  String get methodSettingAssistedReps => 'Repeticiones asistidas';

  @override
  String get methodSettingAssistanceCue => 'Indicaciones para el apoyo';

  @override
  String get methodSettingLoweringSeconds => 'Bajada';

  @override
  String get methodSettingLiftingSeconds => 'Subida';

  @override
  String get methodSettingBottomPause => 'Pausa abajo';

  @override
  String get methodSettingTopPause => 'Pausa arriba';

  @override
  String get methodSettingHoldSeconds => 'Duración de la isometría';

  @override
  String get methodSettingHoldPosition => 'Posición de la isometría';

  @override
  String get methodSettingPartialReps => 'Repeticiones parciales';

  @override
  String get methodSettingMovementRange => 'Tramo del recorrido';

  @override
  String get methodSettingDropWeight => 'Carga en la descarga';

  @override
  String get methodSettingDropReps => 'Repeticiones de la descarga';

  @override
  String get methodSettingDropLoads => 'Cargas de descarga en orden';

  @override
  String get methodSettingDropBlocks => 'Repeticiones de cada descarga';

  @override
  String get methodSettingZoneOrder => 'Zonas en orden';

  @override
  String get methodSettingNextExercise => 'Segundo ejercicio';

  @override
  String get methodSettingThirdExercise => 'Tercer ejercicio';

  @override
  String get methodSettingRounds => 'Rondas';

  @override
  String get methodSettingAlternateRest => 'Descanso entre ejercicios';

  @override
  String get methodSettingEasierVariation => 'Variante para continuar';

  @override
  String get methodSettingVariationReps => 'Repeticiones de la variante';

  @override
  String get methodSettingBandSetup => 'Banda y punto de anclaje';

  @override
  String get methodSettingChainSetup => 'Montaje de las cadenas';

  @override
  String get methodSettingPumpTarget => 'Bombeo objetivo (1 a 10)';

  @override
  String get methodSettingStopCue => 'Criterio para terminar';

  @override
  String get methodSettingMinimumReps =>
      'Mínimo de repeticiones para continuar';

  @override
  String get methodSettingRir => 'Repeticiones en reserva (RIR)';

  @override
  String get methodSettingSupervisedProtocol =>
      'Pauta del profesional responsable';

  @override
  String get methodSettingWorkSeconds => 'Duración del bloque';

  @override
  String get methodSettingTotalSeconds => 'Tiempo total disponible';

  @override
  String get methodSettingTotalMinutes => 'Número de minutos';

  @override
  String get methodSettingPhaseOrder => 'Fases en orden';

  @override
  String get methodSettingLengthenedExercise =>
      'Ejercicio en posición alargada';

  @override
  String get methodSettingShortenedExercise => 'Ejercicio en posición acortada';

  @override
  String get methodSettingAccumulatedReps => 'Repeticiones acumuladas objetivo';

  @override
  String get methodSettingLowerStop => 'Tope inferior';

  @override
  String get methodSettingUpperStop => 'Tope superior';

  @override
  String get seriesPumpTitle => 'Configurar bombeo muscular';

  @override
  String get seriesPumpHint =>
      'Define el nivel de bombeo esperado, el criterio para terminar y las cargas por serie.';

  @override
  String seriesPumpGoalValue(String level) {
    return 'Bombeo objetivo $level/10';
  }

  @override
  String get seriesPumpScaleHint => '1 es leve y 10 es muy intenso.';

  @override
  String get seriesPumpInvalid => 'Elige un nivel entre 1 y 10.';

  @override
  String get productsTitle => 'Productos';

  @override
  String productsActionDescription(String brandName) {
    return 'Mira lo que vende $brandName';
  }

  @override
  String get productsSearchHint => 'Buscar';

  @override
  String get productsFilters => 'Filtros';

  @override
  String get productsAll => 'Todo';

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos',
      one: '1 producto',
    );
    return '$_temp0';
  }

  @override
  String get productsCategory => 'Categoría';

  @override
  String get productsType => 'Tipo';

  @override
  String get productsMaxPrice => 'Precio máximo';

  @override
  String get productsNoLimit => 'Sin límite';

  @override
  String productsUpTo(String price) {
    return 'Hasta $price';
  }

  @override
  String get productsSort => 'Ordenar';

  @override
  String get productsSortRecent => 'Recientes';

  @override
  String get productsSortLowest => 'Menor precio';

  @override
  String get productsSortHighest => 'Mayor precio';

  @override
  String get productsClear => 'Borrar';

  @override
  String productsShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count productos',
      one: 'Ver 1 producto',
      zero: 'Sin resultados',
    );
    return '$_temp0';
  }

  @override
  String get productsShowAny => 'Ver productos';

  @override
  String get productsEmptyTitle => 'Ningún producto coincide';

  @override
  String get productsEmptyDescription =>
      'Prueba con otra palabra o quita los filtros.';

  @override
  String get productsRemoveFilters => 'Quitar filtros';

  @override
  String productsRemoveFilter(String filter) {
    return 'Quitar filtro: $filter';
  }

  @override
  String productsAskAtDesk(String brandName) {
    return 'Pregunta por él en la recepción de $brandName.';
  }

  @override
  String get productsLoadError =>
      'No se pudieron cargar los productos. Revisa tu conexión.';

  @override
  String get productsRetry => 'Reintentar';

  @override
  String bodyFoldValue(String site, String value) {
    return '$site · $value mm';
  }

  @override
  String bodyRecordSummary(String weight, String estimate) {
    return '$weight kg · $estimate';
  }

  @override
  String productPriceMxn(String price) {
    return '$price MXN';
  }

  @override
  String bodyWeightValue(String weight) {
    return '$weight kg';
  }
}
