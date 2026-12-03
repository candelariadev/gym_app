import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @routineAssignmentInvalid.
  ///
  /// In es, this message translates to:
  /// **'Revisa los días, ejercicios y valores de la rutina.'**
  String get routineAssignmentInvalid;

  /// No description provided for @routineAssignmentAuth.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión expiró. Inicia sesión nuevamente.'**
  String get routineAssignmentAuth;

  /// No description provided for @routineAssignmentForbidden.
  ///
  /// In es, this message translates to:
  /// **'No tienes permisos para asignar esta rutina.'**
  String get routineAssignmentForbidden;

  /// No description provided for @routineAssignmentConflict.
  ///
  /// In es, this message translates to:
  /// **'La rutina cambió o ya existe. Actualiza e intenta de nuevo.'**
  String get routineAssignmentConflict;

  /// No description provided for @routineAssignmentQuota.
  ///
  /// In es, this message translates to:
  /// **'Alcanzaste el límite de rutinas de tu plan.'**
  String get routineAssignmentQuota;

  /// No description provided for @routineAssignmentNetwork.
  ///
  /// In es, this message translates to:
  /// **'No fue posible conectar con el servicio. Intenta nuevamente.'**
  String get routineAssignmentNetwork;

  /// No description provided for @routineAssignmentError.
  ///
  /// In es, this message translates to:
  /// **'No fue posible asignar la rutina.'**
  String get routineAssignmentError;

  /// No description provided for @routineAssignmentMissing.
  ///
  /// In es, this message translates to:
  /// **'Primero crea una rutina para poder asignarla.'**
  String get routineAssignmentMissing;

  /// No description provided for @routineAssignmentNoClients.
  ///
  /// In es, this message translates to:
  /// **'No hay clientes activos para asignar.'**
  String get routineAssignmentNoClients;

  /// No description provided for @routineTrainingDays.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1 {1 día de entrenamiento} other {{count} días de entrenamiento}}'**
  String routineTrainingDays(int count);

  /// No description provided for @pushRemovalPending.
  ///
  /// In es, this message translates to:
  /// **'Desactivación pendiente en el servidor. Se reintentará al recuperar conexión con esta cuenta.'**
  String get pushRemovalPending;

  /// No description provided for @notificationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notificationsTitle;

  /// No description provided for @notificationsDescription.
  ///
  /// In es, this message translates to:
  /// **'Permisos del dispositivo y estado de solicitudes'**
  String get notificationsDescription;

  /// No description provided for @notificationQuotaTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuota de notificaciones'**
  String get notificationQuotaTitle;

  /// No description provided for @notificationQuotaLoading.
  ///
  /// In es, this message translates to:
  /// **'Consultando cuota…'**
  String get notificationQuotaLoading;

  /// No description provided for @notificationQuotaUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo comprobar la cuota. Actualiza antes de confirmar.'**
  String get notificationQuotaUnavailable;

  /// No description provided for @notificationQuotaDisabled.
  ///
  /// In es, this message translates to:
  /// **'Las notificaciones no están habilitadas en este plan.'**
  String get notificationQuotaDisabled;

  /// No description provided for @notificationQuotaUnlimited.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones sin límite. El servidor revalidará los permisos.'**
  String get notificationQuotaUnlimited;

  /// No description provided for @notificationQuotaRemaining.
  ///
  /// In es, this message translates to:
  /// **'Disponibles: {remaining}. Reservadas: {reserved}.'**
  String notificationQuotaRemaining(int remaining, int reserved);

  /// No description provided for @notificationQuotaStale.
  ///
  /// In es, this message translates to:
  /// **'Cuota guardada, sin comprobar ahora. Se revalidará al recuperar conexión.'**
  String get notificationQuotaStale;

  /// No description provided for @notificationQuotaReset.
  ///
  /// In es, this message translates to:
  /// **'Reinicio de cuota: {date} UTC'**
  String notificationQuotaReset(String date);

  /// No description provided for @notificationQuotaExhausted.
  ///
  /// In es, this message translates to:
  /// **'No quedan notificaciones disponibles en este período.'**
  String get notificationQuotaExhausted;

  /// No description provided for @notificationRefresh.
  ///
  /// In es, this message translates to:
  /// **'Actualizar estado y cuota'**
  String get notificationRefresh;

  /// No description provided for @notificationNotifyClient.
  ///
  /// In es, this message translates to:
  /// **'Notificar al cliente'**
  String get notificationNotifyClient;

  /// No description provided for @notificationConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Notificar al cliente?'**
  String get notificationConfirmTitle;

  /// No description provided for @notificationConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'La rutina ya está confirmada en el servidor. Si no hay conexión, guardaremos tu decisión para enviarla cuando vuelva, revalidando permisos y cuota.'**
  String get notificationConfirmBody;

  /// No description provided for @notificationConfirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar notificación'**
  String get notificationConfirm;

  /// No description provided for @notificationCancel.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get notificationCancel;

  /// No description provided for @notificationReady.
  ///
  /// In es, this message translates to:
  /// **'Rutina confirmada en el servidor. No se ha solicitado una notificación.'**
  String get notificationReady;

  /// No description provided for @notificationQueued.
  ///
  /// In es, this message translates to:
  /// **'Decisión guardada en este dispositivo; esperando confirmación del servidor.'**
  String get notificationQueued;

  /// No description provided for @notificationPending.
  ///
  /// In es, this message translates to:
  /// **'Solicitud aceptada por {brandName}; envío pendiente.'**
  String notificationPending(String brandName);

  /// No description provided for @notificationProcessing.
  ///
  /// In es, this message translates to:
  /// **'El servidor está procesando el envío.'**
  String get notificationProcessing;

  /// No description provided for @notificationAccepted.
  ///
  /// In es, this message translates to:
  /// **'Aceptada por el proveedor push. No confirma entrega ni lectura.'**
  String get notificationAccepted;

  /// No description provided for @notificationFailed.
  ///
  /// In es, this message translates to:
  /// **'El envío falló definitivamente. La rutina sigue disponible.'**
  String get notificationFailed;

  /// No description provided for @notificationUncertain.
  ///
  /// In es, this message translates to:
  /// **'Resultado incierto. La cuota sigue reservada; no se repetirá automáticamente.'**
  String get notificationUncertain;

  /// No description provided for @notificationNoDevices.
  ///
  /// In es, this message translates to:
  /// **'El cliente no tiene dispositivos registrados para recibir notificaciones.'**
  String get notificationNoDevices;

  /// No description provided for @notificationRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar la misma solicitud'**
  String get notificationRetry;

  /// No description provided for @notificationRiskTitle.
  ///
  /// In es, this message translates to:
  /// **'El cliente podría recibir un duplicado'**
  String get notificationRiskTitle;

  /// No description provided for @notificationRiskBody.
  ///
  /// In es, this message translates to:
  /// **'El proveedor pudo aceptar el envío anterior. Este reintento requiere tu confirmación y conservará la misma solicitud y cuota.'**
  String get notificationRiskBody;

  /// No description provided for @notificationHistoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aquí aparecerán las rutinas confirmadas y sus notificaciones.'**
  String get notificationHistoryEmpty;

  /// No description provided for @notificationErrorNetwork.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión con el servicio. La decisión permanece guardada.'**
  String get notificationErrorNetwork;

  /// No description provided for @notificationErrorAuth.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión nuevamente para enviar o consultar notificaciones.'**
  String get notificationErrorAuth;

  /// No description provided for @notificationErrorForbidden.
  ///
  /// In es, this message translates to:
  /// **'No tienes acceso a esta solicitud o la suscripción no está activa.'**
  String get notificationErrorForbidden;

  /// No description provided for @notificationErrorConflict.
  ///
  /// In es, this message translates to:
  /// **'El servidor no permite este reintento. Actualiza el estado y revisa la solicitud.'**
  String get notificationErrorConflict;

  /// No description provided for @notificationErrorStorage.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar en el dispositivo. No se ha confirmado un nuevo envío.'**
  String get notificationErrorStorage;

  /// No description provided for @notificationErrorContentBlocked.
  ///
  /// In es, this message translates to:
  /// **'No se envió la notificación porque contiene lenguaje ofensivo. Si reincides, tu suscripción será cancelada.'**
  String get notificationErrorContentBlocked;

  /// No description provided for @notificationErrorGeneric.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la operación de notificación. La rutina no se modifica.'**
  String get notificationErrorGeneric;

  /// No description provided for @pushDeviceTitle.
  ///
  /// In es, this message translates to:
  /// **'Recibir notificaciones en este dispositivo'**
  String get pushDeviceTitle;

  /// No description provided for @pushEnable.
  ///
  /// In es, this message translates to:
  /// **'Activar notificaciones'**
  String get pushEnable;

  /// No description provided for @pushDisable.
  ///
  /// In es, this message translates to:
  /// **'Desactivar en este dispositivo'**
  String get pushDisable;

  /// No description provided for @pushDisabled.
  ///
  /// In es, this message translates to:
  /// **'Desactivadas. Puedes seguir usando tus rutinas sin conexión.'**
  String get pushDisabled;

  /// No description provided for @pushRegistered.
  ///
  /// In es, this message translates to:
  /// **'Dispositivo registrado para esta cuenta.'**
  String get pushRegistered;

  /// No description provided for @pushRegistering.
  ///
  /// In es, this message translates to:
  /// **'Registrando el dispositivo…'**
  String get pushRegistering;

  /// No description provided for @pushWaiting.
  ///
  /// In es, this message translates to:
  /// **'Permiso concedido. Registro pendiente; se reintentará al recuperar conexión.'**
  String get pushWaiting;

  /// No description provided for @pushDenied.
  ///
  /// In es, this message translates to:
  /// **'Permiso denegado. Actívalo en los ajustes del dispositivo y vuelve a comprobar.'**
  String get pushDenied;

  /// No description provided for @pushUnsupported.
  ///
  /// In es, this message translates to:
  /// **'Las notificaciones push están disponibles en Android y iOS.'**
  String get pushUnsupported;

  /// No description provided for @pushVerifying.
  ///
  /// In es, this message translates to:
  /// **'Comprobando acceso a la rutina en el servidor…'**
  String get pushVerifying;

  /// No description provided for @pushAccessUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo comprobar tu acceso. Conéctate y vuelve a intentarlo. Tus rutinas descargadas siguen disponibles desde Inicio.'**
  String get pushAccessUnavailable;

  /// No description provided for @routineAssignmentPartial.
  ///
  /// In es, this message translates to:
  /// **'Rutinas confirmadas: {count}. Puedes reintentar las asignaciones pendientes sin repetir las completadas.'**
  String routineAssignmentPartial(int count);

  /// No description provided for @offlinePending.
  ///
  /// In es, this message translates to:
  /// **'{count} cambios guardados en este dispositivo, pendientes de sincronizar.'**
  String offlinePending(int count);

  /// No description provided for @offlineDisconnected.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión con el servidor. Los cambios locales se enviarán al reconectar.'**
  String get offlineDisconnected;

  /// No description provided for @offlineSyncing.
  ///
  /// In es, this message translates to:
  /// **'Sincronizando tus rutinas y entrenamientos…'**
  String get offlineSyncing;

  /// No description provided for @offlineAuthRequired.
  ///
  /// In es, this message translates to:
  /// **'Puedes usar tus datos locales. Inicia sesión de nuevo para sincronizar.'**
  String get offlineAuthRequired;

  /// No description provided for @offlineConflict.
  ///
  /// In es, this message translates to:
  /// **'El servidor rechazó un cambio. Se conservó localmente; revisa antes de reintentar.'**
  String get offlineConflict;

  /// No description provided for @offlineStorageError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar en este dispositivo. No cierres la app; reintenta.'**
  String get offlineStorageError;

  /// No description provided for @offlineRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get offlineRetry;

  /// No description provided for @offlineSignIn.
  ///
  /// In es, this message translates to:
  /// **'Ingresar'**
  String get offlineSignIn;

  /// No description provided for @loginGoogleButton.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get loginGoogleButton;

  /// No description provided for @loginLoading.
  ///
  /// In es, this message translates to:
  /// **'Iniciando sesión…'**
  String get loginLoading;

  /// No description provided for @loginGoogleLoading.
  ///
  /// In es, this message translates to:
  /// **'Conectando con Google…'**
  String get loginGoogleLoading;

  /// No description provided for @authLoadingMessage.
  ///
  /// In es, this message translates to:
  /// **'Estamos verificando tu acceso. Esto puede tardar unos momentos.'**
  String get authLoadingMessage;

  /// No description provided for @onboardingLoading.
  ///
  /// In es, this message translates to:
  /// **'Creando tu cuenta…'**
  String get onboardingLoading;

  /// No description provided for @onboardingCreateButton.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta individual'**
  String get onboardingCreateButton;

  /// No description provided for @sessionRestoring.
  ///
  /// In es, this message translates to:
  /// **'Recuperando tu sesión…'**
  String get sessionRestoring;

  /// No description provided for @loadingData.
  ///
  /// In es, this message translates to:
  /// **'Cargando información…'**
  String get loadingData;

  /// No description provided for @progressRangeTooLong.
  ///
  /// In es, this message translates to:
  /// **'Selecciona como máximo un año por consulta; puedes consultar periodos anteriores dentro de tu plan.'**
  String get progressRangeTooLong;

  /// No description provided for @progressSets.
  ///
  /// In es, this message translates to:
  /// **'Series completadas'**
  String get progressSets;

  /// No description provided for @progressRepetitions.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones'**
  String get progressRepetitions;

  /// No description provided for @progressWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso máximo (kg)'**
  String get progressWeight;

  /// No description provided for @progressVolume.
  ///
  /// In es, this message translates to:
  /// **'Volumen de carga (kg × reps)'**
  String get progressVolume;

  /// No description provided for @progressSessions.
  ///
  /// In es, this message translates to:
  /// **'Sesiones'**
  String get progressSessions;

  /// No description provided for @progressTrainingDays.
  ///
  /// In es, this message translates to:
  /// **'Días de entrenamiento'**
  String get progressTrainingDays;

  /// No description provided for @progressDaily.
  ///
  /// In es, this message translates to:
  /// **'Diario'**
  String get progressDaily;

  /// No description provided for @progressWeekly.
  ///
  /// In es, this message translates to:
  /// **'Semanal'**
  String get progressWeekly;

  /// No description provided for @progressMonthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get progressMonthly;

  /// No description provided for @progressMetric.
  ///
  /// In es, this message translates to:
  /// **'Métrica'**
  String get progressMetric;

  /// No description provided for @progressExercise.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio'**
  String get progressExercise;

  /// No description provided for @progressAllExercises.
  ///
  /// In es, this message translates to:
  /// **'Todos los ejercicios'**
  String get progressAllExercises;

  /// No description provided for @progressNoMeasurement.
  ///
  /// In es, this message translates to:
  /// **'Sin medición de carga'**
  String get progressNoMeasurement;

  /// No description provided for @progressHistoryDenied.
  ///
  /// In es, this message translates to:
  /// **'Tu suscripción no permite consultar este periodo.'**
  String get progressHistoryDenied;

  /// No description provided for @progressLoadError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar tu progreso. Intenta de nuevo.'**
  String get progressLoadError;

  /// No description provided for @progressRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get progressRetry;

  /// No description provided for @progressEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay sesiones completadas en este periodo.'**
  String get progressEmpty;

  /// No description provided for @progressLegacyWarning.
  ///
  /// In es, this message translates to:
  /// **'Hay sesiones sin series registradas. Cuentan para frecuencia, pero su peso y repeticiones no se pueden recuperar.'**
  String get progressLegacyWarning;

  /// No description provided for @progressDetails.
  ///
  /// In es, this message translates to:
  /// **'Ver valores por periodo'**
  String get progressDetails;

  /// No description provided for @progressUnlimited.
  ///
  /// In es, this message translates to:
  /// **'Historial sin límite por plan. Consulta hasta un año a la vez.'**
  String get progressUnlimited;

  /// No description provided for @progressHistoryMonths.
  ///
  /// In es, this message translates to:
  /// **'Tu plan permite consultar los últimos {months} meses.'**
  String progressHistoryMonths(int months);

  /// No description provided for @progressMetricHelp.
  ///
  /// In es, this message translates to:
  /// **'Se incluyen series marcadas como terminadas de sesiones completadas. El volumen suma kg × repeticiones con carga registrada. La semana inicia el lunes; se usa el huso horario actual del dispositivo.'**
  String get progressMetricHelp;

  /// No description provided for @progressInvalidSet.
  ///
  /// In es, this message translates to:
  /// **'Ingresa repeticiones mayores a cero y un peso válido (kg). Deja el peso vacío si no aplica.'**
  String get progressInvalidSet;

  /// No description provided for @progressSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar en este dispositivo. Reintenta antes de salir.'**
  String get progressSaveError;

  /// No description provided for @progressSaving.
  ///
  /// In es, this message translates to:
  /// **'Guardando en este dispositivo…'**
  String get progressSaving;

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Gymzas'**
  String get appTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ingresa con el usuario que te proporcionó tu gimnasio'**
  String get loginSubtitle;

  /// No description provided for @usernameLabel.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get usernameLabel;

  /// No description provided for @usernameHint.
  ///
  /// In es, this message translates to:
  /// **'tu_usuario'**
  String get usernameHint;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In es, this message translates to:
  /// **'Tu contraseña'**
  String get passwordHint;

  /// No description provided for @loginButton.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get loginButton;

  /// No description provided for @roleAutoDetected.
  ///
  /// In es, this message translates to:
  /// **'El tipo de acceso se detecta automáticamente.'**
  String get roleAutoDetected;

  /// No description provided for @validationUserRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu usuario'**
  String get validationUserRequired;

  /// No description provided for @validationUserMinLength.
  ///
  /// In es, this message translates to:
  /// **'El usuario debe tener al menos {min} caracteres'**
  String validationUserMinLength(int min);

  /// No description provided for @validationPasswordRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu contraseña'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordMinLength.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos {min} caracteres'**
  String validationPasswordMinLength(int min);

  /// No description provided for @errorConfigMissing.
  ///
  /// In es, this message translates to:
  /// **'La configuración del gimnasio está incompleta'**
  String get errorConfigMissing;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'Usuario o contraseña incorrectos'**
  String get errorInvalidCredentials;

  /// No description provided for @errorAuthUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El servicio de acceso no está disponible'**
  String get errorAuthUnavailable;

  /// No description provided for @errorServer.
  ///
  /// In es, this message translates to:
  /// **'El servidor no pudo completar la solicitud'**
  String get errorServer;

  /// No description provided for @errorInvalidResponse.
  ///
  /// In es, this message translates to:
  /// **'La respuesta del servidor no es válida'**
  String get errorInvalidResponse;

  /// No description provided for @errorTimeout.
  ///
  /// In es, this message translates to:
  /// **'El servidor tardó demasiado en responder'**
  String get errorTimeout;

  /// No description provided for @errorNetwork.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar con el servidor. Revisa tu conexión.'**
  String get errorNetwork;

  /// No description provided for @errorInvalidSession.
  ///
  /// In es, this message translates to:
  /// **'El servidor devolvió una sesión no válida'**
  String get errorInvalidSession;

  /// No description provided for @errorIncompleteSession.
  ///
  /// In es, this message translates to:
  /// **'El servidor devolvió una sesión incompleta'**
  String get errorIncompleteSession;

  /// No description provided for @errorUnexpected.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error inesperado'**
  String get errorUnexpected;

  /// No description provided for @logoutTooltip.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logoutTooltip;

  /// No description provided for @trainerRole.
  ///
  /// In es, this message translates to:
  /// **'Entrenador'**
  String get trainerRole;

  /// No description provided for @advisedRole.
  ///
  /// In es, this message translates to:
  /// **'Asesorado'**
  String get advisedRole;

  /// No description provided for @onboardingBirthdateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get onboardingBirthdateLabel;

  /// No description provided for @onboardingBirthdateRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona tu fecha de nacimiento'**
  String get onboardingBirthdateRequired;

  /// No description provided for @onboardingGenderLabel.
  ///
  /// In es, this message translates to:
  /// **'Sexo'**
  String get onboardingGenderLabel;

  /// No description provided for @onboardingGenderRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona tu sexo'**
  String get onboardingGenderRequired;

  /// No description provided for @onboardingGenderMale.
  ///
  /// In es, this message translates to:
  /// **'Masculino'**
  String get onboardingGenderMale;

  /// No description provided for @onboardingGenderFemale.
  ///
  /// In es, this message translates to:
  /// **'Femenino'**
  String get onboardingGenderFemale;

  /// No description provided for @onboardingGenderOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get onboardingGenderOther;

  /// No description provided for @greeting.
  ///
  /// In es, this message translates to:
  /// **'Hola, {user}'**
  String greeting(String user);

  /// No description provided for @quickActionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Accesos rápidos'**
  String get quickActionsTitle;

  /// No description provided for @metricUnavailable.
  ///
  /// In es, this message translates to:
  /// **'--'**
  String get metricUnavailable;

  /// No description provided for @trainerHeadline.
  ///
  /// In es, this message translates to:
  /// **'Gestiona a tus asesorados y prepara sus próximas rutinas.'**
  String get trainerHeadline;

  /// No description provided for @trainerActiveClients.
  ///
  /// In es, this message translates to:
  /// **'Asesorados activos'**
  String get trainerActiveClients;

  /// No description provided for @trainerAssignedWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Rutinas asignadas'**
  String get trainerAssignedWorkouts;

  /// No description provided for @trainerPending.
  ///
  /// In es, this message translates to:
  /// **'Pendientes'**
  String get trainerPending;

  /// No description provided for @trainerClientsAction.
  ///
  /// In es, this message translates to:
  /// **'Mis asesorados'**
  String get trainerClientsAction;

  /// No description provided for @trainerClientsActionDescription.
  ///
  /// In es, this message translates to:
  /// **'Consulta perfiles y seguimiento'**
  String get trainerClientsActionDescription;

  /// No description provided for @trainerCreateWorkoutAction.
  ///
  /// In es, this message translates to:
  /// **'Crear rutina'**
  String get trainerCreateWorkoutAction;

  /// No description provided for @trainerCreateWorkoutActionDescription.
  ///
  /// In es, this message translates to:
  /// **'Arma y asigna un nuevo entrenamiento'**
  String get trainerCreateWorkoutActionDescription;

  /// No description provided for @exerciseCatalogAction.
  ///
  /// In es, this message translates to:
  /// **'Catálogo de ejercicios'**
  String get exerciseCatalogAction;

  /// No description provided for @exerciseCatalogActionDescription.
  ///
  /// In es, this message translates to:
  /// **'Explora ejercicios por músculo y nivel'**
  String get exerciseCatalogActionDescription;

  /// No description provided for @advisedHeadline.
  ///
  /// In es, this message translates to:
  /// **'Tu entrenamiento y progreso, en un solo lugar.'**
  String get advisedHeadline;

  /// No description provided for @advisedWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Entrenamientos'**
  String get advisedWorkouts;

  /// No description provided for @advisedWeeklyStreak.
  ///
  /// In es, this message translates to:
  /// **'Racha semanal'**
  String get advisedWeeklyStreak;

  /// No description provided for @advisedProgress.
  ///
  /// In es, this message translates to:
  /// **'Series completadas'**
  String get advisedProgress;

  /// No description provided for @advisedProgressLatestSession.
  ///
  /// In es, this message translates to:
  /// **'Series completadas de la última sesión con registros'**
  String get advisedProgressLatestSession;

  /// No description provided for @advisedProgressNoData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos'**
  String get advisedProgressNoData;

  /// No description provided for @todayWorkoutAction.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento de hoy'**
  String get todayWorkoutAction;

  /// No description provided for @todayWorkoutActionDescription.
  ///
  /// In es, this message translates to:
  /// **'Consulta ejercicios, series y repeticiones'**
  String get todayWorkoutActionDescription;

  /// No description provided for @selfCreateRoutineAction.
  ///
  /// In es, this message translates to:
  /// **'Crear mi rutina'**
  String get selfCreateRoutineAction;

  /// No description provided for @selfCreateRoutineActionDescription.
  ///
  /// In es, this message translates to:
  /// **'Diseña y guarda una rutina personal para entrenar por tu cuenta'**
  String get selfCreateRoutineActionDescription;

  /// No description provided for @selfRoutineSaved.
  ///
  /// In es, this message translates to:
  /// **'Tu rutina personal fue guardada correctamente.'**
  String get selfRoutineSaved;

  /// No description provided for @homeTabLabel.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get homeTabLabel;

  /// No description provided for @calendarTabLabel.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get calendarTabLabel;

  /// No description provided for @myGymTabLabel.
  ///
  /// In es, this message translates to:
  /// **'Mi gimnasio'**
  String get myGymTabLabel;

  /// No description provided for @plansTabLabel.
  ///
  /// In es, this message translates to:
  /// **'Planes'**
  String get plansTabLabel;

  /// No description provided for @myGymTitle.
  ///
  /// In es, this message translates to:
  /// **'Acerca de mi gimnasio'**
  String get myGymTitle;

  /// No description provided for @myGymDescription.
  ///
  /// In es, this message translates to:
  /// **'Consulta la identidad de tu gimnasio y la vigencia de tu mensualidad.'**
  String get myGymDescription;

  /// No description provided for @gymMembershipTenantLabel.
  ///
  /// In es, this message translates to:
  /// **'Gimnasio asociado a tu cuenta'**
  String get gymMembershipTenantLabel;

  /// No description provided for @gymMembershipTitle.
  ///
  /// In es, this message translates to:
  /// **'Vencimiento de mensualidad'**
  String get gymMembershipTitle;

  /// No description provided for @gymMembershipDescription.
  ///
  /// In es, this message translates to:
  /// **'Esta fecha es administrada por tu gimnasio desde su panel.'**
  String get gymMembershipDescription;

  /// No description provided for @gymMembershipLoading.
  ///
  /// In es, this message translates to:
  /// **'Consultando tu mensualidad…'**
  String get gymMembershipLoading;

  /// No description provided for @gymMembershipLoadError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos consultar la fecha de tu mensualidad.'**
  String get gymMembershipLoadError;

  /// No description provided for @gymMembershipRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get gymMembershipRetry;

  /// No description provided for @gymMembershipNotConfigured.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha configurada'**
  String get gymMembershipNotConfigured;

  /// No description provided for @gymMembershipAskGym.
  ///
  /// In es, this message translates to:
  /// **'Solicita a tu gimnasio que configure tu vencimiento.'**
  String get gymMembershipAskGym;

  /// No description provided for @gymMembershipExpired.
  ///
  /// In es, this message translates to:
  /// **'La fecha registrada ya venció. Consulta a tu gimnasio.'**
  String get gymMembershipExpired;

  /// No description provided for @gymMembershipActive.
  ///
  /// In es, this message translates to:
  /// **'Tu mensualidad está vigente hasta esta fecha.'**
  String get gymMembershipActive;

  /// No description provided for @gymMembershipReminderTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu mensualidad está por vencer'**
  String get gymMembershipReminderTitle;

  /// No description provided for @gymMembershipReminderBody.
  ///
  /// In es, this message translates to:
  /// **'Tu mensualidad de {brandName} {days, plural, =0 {vence hoy} =1 {vence mañana} other {vence en {days} días}}, el {date}. Renueva con tu gimnasio para mantener tu acceso.'**
  String gymMembershipReminderBody(int days, String date, String brandName);

  /// No description provided for @gymMembershipReminderDismiss.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get gymMembershipReminderDismiss;

  /// No description provided for @gymMembershipReminderViewGym.
  ///
  /// In es, this message translates to:
  /// **'Ver mi gimnasio'**
  String get gymMembershipReminderViewGym;

  /// No description provided for @completedWorkoutsStat.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0 {0 rutinas completadas} =1 {1 rutina completada} other {{count} rutinas completadas}}'**
  String completedWorkoutsStat(num count);

  /// No description provided for @myProgressAction.
  ///
  /// In es, this message translates to:
  /// **'Mi progreso'**
  String get myProgressAction;

  /// No description provided for @myProgressActionDescription.
  ///
  /// In es, this message translates to:
  /// **'Revisa tus avances y registros'**
  String get myProgressActionDescription;

  /// No description provided for @myTrainerAction.
  ///
  /// In es, this message translates to:
  /// **'Mi entrenador'**
  String get myTrainerAction;

  /// No description provided for @myTrainerActionDescription.
  ///
  /// In es, this message translates to:
  /// **'Consulta la información de tu entrenador'**
  String get myTrainerActionDescription;

  /// No description provided for @trainerSummaryNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró la información del entrenador.'**
  String get trainerSummaryNotFound;

  /// No description provided for @myTrainersEmpty.
  ///
  /// In es, this message translates to:
  /// **'No tienes entrenadores asignados.'**
  String get myTrainersEmpty;

  /// No description provided for @trainerSummaryAboutTitle.
  ///
  /// In es, this message translates to:
  /// **'Acerca del entrenador'**
  String get trainerSummaryAboutTitle;

  /// No description provided for @trainerSummaryDetailsTitle.
  ///
  /// In es, this message translates to:
  /// **'Información profesional'**
  String get trainerSummaryDetailsTitle;

  /// No description provided for @trainerSummaryPlanLabel.
  ///
  /// In es, this message translates to:
  /// **'Plan'**
  String get trainerSummaryPlanLabel;

  /// No description provided for @trainerSummaryStatusLabel.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get trainerSummaryStatusLabel;

  /// No description provided for @trainerSummaryExperienceLabel.
  ///
  /// In es, this message translates to:
  /// **'Experiencia'**
  String get trainerSummaryExperienceLabel;

  /// No description provided for @trainerSummaryExperienceYears.
  ///
  /// In es, this message translates to:
  /// **'{years, plural, =1 {1 año} other {{years} años}}'**
  String trainerSummaryExperienceYears(int years);

  /// No description provided for @trainerSummaryCertificationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Certificaciones'**
  String get trainerSummaryCertificationsTitle;

  /// No description provided for @commonBack.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get commonBack;

  /// No description provided for @commonCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonFinish.
  ///
  /// In es, this message translates to:
  /// **'Finalizar'**
  String get commonFinish;

  /// No description provided for @commonAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get commonAdd;

  /// No description provided for @commonUse.
  ///
  /// In es, this message translates to:
  /// **'Usar'**
  String get commonUse;

  /// No description provided for @filtersTitle.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get filtersTitle;

  /// No description provided for @searchExercisesHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar ejercicios...'**
  String get searchExercisesHint;

  /// No description provided for @muscleGroupLabel.
  ///
  /// In es, this message translates to:
  /// **'Grupo muscular'**
  String get muscleGroupLabel;

  /// No description provided for @equipmentLabel.
  ///
  /// In es, this message translates to:
  /// **'Equipo'**
  String get equipmentLabel;

  /// No description provided for @noExercisesFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron ejercicios con esos filtros.'**
  String get noExercisesFound;

  /// No description provided for @clientNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró el asesorado.'**
  String get clientNotFound;

  /// No description provided for @assignRoutineAction.
  ///
  /// In es, this message translates to:
  /// **'Asignar rutina'**
  String get assignRoutineAction;

  /// No description provided for @clientSince.
  ///
  /// In es, this message translates to:
  /// **'Cliente desde: {date}'**
  String clientSince(Object date);

  /// No description provided for @ageLabel.
  ///
  /// In es, this message translates to:
  /// **'Edad'**
  String get ageLabel;

  /// No description provided for @currentWeightLabel.
  ///
  /// In es, this message translates to:
  /// **'Peso actual'**
  String get currentWeightLabel;

  /// No description provided for @goalLabel.
  ///
  /// In es, this message translates to:
  /// **'Objetivo'**
  String get goalLabel;

  /// No description provided for @currentRoutineTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutina actual'**
  String get currentRoutineTitle;

  /// No description provided for @routineHistoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial de rutinas'**
  String get routineHistoryTitle;

  /// No description provided for @routineHistorySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Rutinas anteriores completadas'**
  String get routineHistorySubtitle;

  /// No description provided for @activeStatus.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get activeStatus;

  /// No description provided for @startLabel.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get startLabel;

  /// No description provided for @daysPerWeekLabel.
  ///
  /// In es, this message translates to:
  /// **'Días/semana'**
  String get daysPerWeekLabel;

  /// No description provided for @progressLabel.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get progressLabel;

  /// No description provided for @endLabel.
  ///
  /// In es, this message translates to:
  /// **'Finaliza'**
  String get endLabel;

  /// No description provided for @exerciseCount.
  ///
  /// In es, this message translates to:
  /// **'{count} ejercicios'**
  String exerciseCount(Object count);

  /// No description provided for @levelValue.
  ///
  /// In es, this message translates to:
  /// **'Nivel: {level}'**
  String levelValue(Object level);

  /// No description provided for @routineHistoryEntry.
  ///
  /// In es, this message translates to:
  /// **'{duration} - Completado: {date}'**
  String routineHistoryEntry(Object date, Object duration);

  /// No description provided for @assignRoutineTitle.
  ///
  /// In es, this message translates to:
  /// **'Asignar rutina'**
  String get assignRoutineTitle;

  /// No description provided for @selectSavedRoutine.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una rutina ya creada'**
  String get selectSavedRoutine;

  /// No description provided for @startDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha de inicio'**
  String get startDateLabel;

  /// No description provided for @durationWeeksLabel.
  ///
  /// In es, this message translates to:
  /// **'Duración (semanas)'**
  String get durationWeeksLabel;

  /// No description provided for @availableRoutinesTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutinas disponibles'**
  String get availableRoutinesTitle;

  /// No description provided for @selectClientsTitle.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar asesorado(s)'**
  String get selectClientsTitle;

  /// No description provided for @selectedClientsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} asesorado(s) seleccionado(s)'**
  String selectedClientsCount(Object count);

  /// No description provided for @sendNotificationTitle.
  ///
  /// In es, this message translates to:
  /// **'Enviar notificación'**
  String get sendNotificationTitle;

  /// No description provided for @sendNotificationDescription.
  ///
  /// In es, this message translates to:
  /// **'Los asesorados recibirán una notificación de la nueva rutina'**
  String get sendNotificationDescription;

  /// No description provided for @summaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get summaryTitle;

  /// No description provided for @routineLabel.
  ///
  /// In es, this message translates to:
  /// **'Rutina'**
  String get routineLabel;

  /// No description provided for @noSelection.
  ///
  /// In es, this message translates to:
  /// **'Sin seleccionar'**
  String get noSelection;

  /// No description provided for @durationLabel.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get durationLabel;

  /// No description provided for @exercisesLabel.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios'**
  String get exercisesLabel;

  /// No description provided for @clientsLabel.
  ///
  /// In es, this message translates to:
  /// **'Asesorados'**
  String get clientsLabel;

  /// No description provided for @weeksValue.
  ///
  /// In es, this message translates to:
  /// **'{count} semanas'**
  String weeksValue(Object count);

  /// No description provided for @routinePublished.
  ///
  /// In es, this message translates to:
  /// **'Rutina publicada para {count} asesorado(s).'**
  String routinePublished(Object count);

  /// No description provided for @publishRoutineAction.
  ///
  /// In es, this message translates to:
  /// **'Publicar rutina'**
  String get publishRoutineAction;

  /// No description provided for @selectedAction.
  ///
  /// In es, this message translates to:
  /// **'Seleccionada'**
  String get selectedAction;

  /// No description provided for @routineMetadata.
  ///
  /// In es, this message translates to:
  /// **'{weeks} semanas - {exercises} ejercicios'**
  String routineMetadata(Object exercises, Object weeks);

  /// No description provided for @createRoutineNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Agrega un nombre antes de guardar la rutina.'**
  String get createRoutineNameRequired;

  /// No description provided for @createRoutineMinimumDuration.
  ///
  /// In es, this message translates to:
  /// **'La rutina semanal debe asignarse por al menos {count} semanas.'**
  String createRoutineMinimumDuration(Object count);

  /// No description provided for @createRoutineIncompleteDays.
  ///
  /// In es, this message translates to:
  /// **'No se puede guardar. Cada día de la semana debe tener mínimo {count} ejercicios. Revisa: {days}.'**
  String createRoutineIncompleteDays(Object count, Object days);

  /// No description provided for @saveRoutineAction.
  ///
  /// In es, this message translates to:
  /// **'Guardar rutina'**
  String get saveRoutineAction;

  /// No description provided for @routineNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la rutina'**
  String get routineNameLabel;

  /// No description provided for @newRoutineHint.
  ///
  /// In es, this message translates to:
  /// **'Nueva rutina'**
  String get newRoutineHint;

  /// No description provided for @weeklyRoutineRules.
  ///
  /// In es, this message translates to:
  /// **'Se guarda como rutina semanal. Debe durar al menos {weeks} semanas y cada día necesita mínimo {exercises} ejercicios.'**
  String weeklyRoutineRules(Object exercises, Object weeks);

  /// No description provided for @minimumExercisesHint.
  ///
  /// In es, this message translates to:
  /// **'Mínimo {count} ejercicios para poder guardar la semana.'**
  String minimumExercisesHint(Object count);

  /// No description provided for @addExerciseAction.
  ///
  /// In es, this message translates to:
  /// **'Agregar ejercicio'**
  String get addExerciseAction;

  /// No description provided for @searchExerciseAction.
  ///
  /// In es, this message translates to:
  /// **'Buscar ejercicio'**
  String get searchExerciseAction;

  /// No description provided for @selectExercisesAction.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar ejercicios'**
  String get selectExercisesAction;

  /// No description provided for @selectedExercisesCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0 {Ningún ejercicio seleccionado} =1 {1 seleccionado} other {{count} seleccionados}}'**
  String selectedExercisesCount(int count);

  /// No description provided for @addSelectedExercises.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0 {Agregar ejercicios} =1 {Agregar 1 ejercicio} other {Agregar {count} ejercicios}}'**
  String addSelectedExercises(int count);

  /// No description provided for @exercisesAddedToDay.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1 {Se agregó 1 ejercicio al día.} other {Se agregaron {count} ejercicios al día.}}'**
  String exercisesAddedToDay(int count);

  /// No description provided for @selectedExercisesAlreadyAdded.
  ///
  /// In es, this message translates to:
  /// **'Los ejercicios seleccionados ya están incluidos en este día.'**
  String get selectedExercisesAlreadyAdded;

  /// No description provided for @removeSelectionAction.
  ///
  /// In es, this message translates to:
  /// **'Quitar selección'**
  String get removeSelectionAction;

  /// No description provided for @emptyRoutineDay.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay ejercicios en este día. Usa «Seleccionar ejercicios» para agregar varios a la vez.'**
  String get emptyRoutineDay;

  /// No description provided for @exerciseLabel.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio'**
  String get exerciseLabel;

  /// No description provided for @nameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get nameLabel;

  /// No description provided for @setsLabel.
  ///
  /// In es, this message translates to:
  /// **'Series'**
  String get setsLabel;

  /// No description provided for @trainingChooseMethod.
  ///
  /// In es, this message translates to:
  /// **'Elegir método de entrenamiento'**
  String get trainingChooseMethod;

  /// No description provided for @trainingMethodHowTo.
  ///
  /// In es, this message translates to:
  /// **'Cómo hacerlo'**
  String get trainingMethodHowTo;

  /// No description provided for @trainingChangeMethod.
  ///
  /// In es, this message translates to:
  /// **'Cambiar método'**
  String get trainingChangeMethod;

  /// No description provided for @trainingAddMethod.
  ///
  /// In es, this message translates to:
  /// **'Agregar método'**
  String get trainingAddMethod;

  /// No description provided for @trainingEditMethod.
  ///
  /// In es, this message translates to:
  /// **'Editar método'**
  String get trainingEditMethod;

  /// No description provided for @trainingCustomizeMethod.
  ///
  /// In es, this message translates to:
  /// **'Personalizar método'**
  String get trainingCustomizeMethod;

  /// No description provided for @trainingCustomizeMethodHint.
  ///
  /// In es, this message translates to:
  /// **'Tu gimnasio usará esta adaptación en sus rutinas.'**
  String get trainingCustomizeMethodHint;

  /// No description provided for @trainingMethodSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get trainingMethodSpanish;

  /// No description provided for @trainingMethodEnglish.
  ///
  /// In es, this message translates to:
  /// **'Inglés'**
  String get trainingMethodEnglish;

  /// No description provided for @trainingMethodName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get trainingMethodName;

  /// No description provided for @trainingMethodDescription.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get trainingMethodDescription;

  /// No description provided for @trainingMethodFieldRequired.
  ///
  /// In es, this message translates to:
  /// **'Completa este campo.'**
  String get trainingMethodFieldRequired;

  /// No description provided for @trainingMethodSaveAndUse.
  ///
  /// In es, this message translates to:
  /// **'Guardar y usar'**
  String get trainingMethodSaveAndUse;

  /// No description provided for @trainingMethodSaving.
  ///
  /// In es, this message translates to:
  /// **'Guardando…'**
  String get trainingMethodSaving;

  /// No description provided for @trainingMethodSaveFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el método. Verifica tu conexión e inténtalo de nuevo.'**
  String get trainingMethodSaveFailed;

  /// No description provided for @trainingMethodEditConflict.
  ///
  /// In es, this message translates to:
  /// **'El método cambió. Vuelve al selector y abre la versión actualizada.'**
  String get trainingMethodEditConflict;

  /// No description provided for @trainingSearchMethods.
  ///
  /// In es, this message translates to:
  /// **'Buscar métodos'**
  String get trainingSearchMethods;

  /// No description provided for @trainingRemoveMethod.
  ///
  /// In es, this message translates to:
  /// **'Quitar método'**
  String get trainingRemoveMethod;

  /// No description provided for @trainingMethodUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El método de entrenamiento no está disponible.'**
  String get trainingMethodUnavailable;

  /// No description provided for @trainingRetryMethods.
  ///
  /// In es, this message translates to:
  /// **'Volver a intentar'**
  String get trainingRetryMethods;

  /// No description provided for @trainingMethodsNoResults.
  ///
  /// In es, this message translates to:
  /// **'No hay métodos con ese nombre.'**
  String get trainingMethodsNoResults;

  /// No description provided for @repsLabel.
  ///
  /// In es, this message translates to:
  /// **'Reps'**
  String get repsLabel;

  /// No description provided for @weightLabel.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get weightLabel;

  /// No description provided for @restLabel.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get restLabel;

  /// No description provided for @todayRoutineTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutina de hoy'**
  String get todayRoutineTitle;

  /// No description provided for @exerciseProgress.
  ///
  /// In es, this message translates to:
  /// **'{completed} de {total} ejercicios'**
  String exerciseProgress(Object completed, Object total);

  /// No description provided for @completedStatus.
  ///
  /// In es, this message translates to:
  /// **'Completada'**
  String get completedStatus;

  /// No description provided for @estimatedDurationLabel.
  ///
  /// In es, this message translates to:
  /// **'Duración estimada'**
  String get estimatedDurationLabel;

  /// No description provided for @minutesValue.
  ///
  /// In es, this message translates to:
  /// **'{count} minutos'**
  String minutesValue(Object count);

  /// No description provided for @totalSetsLabel.
  ///
  /// In es, this message translates to:
  /// **'Total de series'**
  String get totalSetsLabel;

  /// No description provided for @setsValue.
  ///
  /// In es, this message translates to:
  /// **'{count} series'**
  String setsValue(Object count);

  /// No description provided for @exercisePosition.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio {current} de {total}'**
  String exercisePosition(Object current, Object total);

  /// No description provided for @setLabel.
  ///
  /// In es, this message translates to:
  /// **'Serie {number}'**
  String setLabel(Object number);

  /// No description provided for @completeSetAction.
  ///
  /// In es, this message translates to:
  /// **'Marcar serie como terminada'**
  String get completeSetAction;

  /// No description provided for @setCompletedStatus.
  ///
  /// In es, this message translates to:
  /// **'Serie terminada'**
  String get setCompletedStatus;

  /// No description provided for @completeAndContinue.
  ///
  /// In es, this message translates to:
  /// **'Completar y seguir'**
  String get completeAndContinue;

  /// No description provided for @restBetweenSets.
  ///
  /// In es, this message translates to:
  /// **'Descanso entre series'**
  String get restBetweenSets;

  /// No description provided for @restBlockedMessage.
  ///
  /// In es, this message translates to:
  /// **'Puedes continuar cuando quieras o saltar el descanso.'**
  String get restBlockedMessage;

  /// No description provided for @skipRestLabel.
  ///
  /// In es, this message translates to:
  /// **'Saltar descanso'**
  String get skipRestLabel;

  /// No description provided for @previousSetReps.
  ///
  /// In es, this message translates to:
  /// **'Anterior: {reps} reps'**
  String previousSetReps(int reps);

  /// No description provided for @previousSetWeightAndReps.
  ///
  /// In es, this message translates to:
  /// **'Anterior: {weight} kg × {reps} reps'**
  String previousSetWeightAndReps(String weight, int reps);

  /// No description provided for @usePreviousSet.
  ///
  /// In es, this message translates to:
  /// **'Usar valores anteriores'**
  String get usePreviousSet;

  /// No description provided for @sessionDurationLabel.
  ///
  /// In es, this message translates to:
  /// **'Tiempo de sesión'**
  String get sessionDurationLabel;

  /// No description provided for @workoutCompleted.
  ///
  /// In es, this message translates to:
  /// **'Has completado la rutina de hoy'**
  String get workoutCompleted;

  /// No description provided for @workoutCompletedDescription.
  ///
  /// In es, this message translates to:
  /// **'Buen trabajo. Puedes volver al listado de ejercicios.'**
  String get workoutCompletedDescription;

  /// No description provided for @workoutSessionEmpty.
  ///
  /// In es, this message translates to:
  /// **'Esta sesión todavía no contiene ejercicios.'**
  String get workoutSessionEmpty;

  /// No description provided for @workoutDayFallback.
  ///
  /// In es, this message translates to:
  /// **'Día de entrenamiento'**
  String get workoutDayFallback;

  /// No description provided for @exerciseForceMetadata.
  ///
  /// In es, this message translates to:
  /// **'Tipo: {value}'**
  String exerciseForceMetadata(Object value);

  /// No description provided for @exerciseLevelMetadata.
  ///
  /// In es, this message translates to:
  /// **'Nivel: {value}'**
  String exerciseLevelMetadata(Object value);

  /// No description provided for @exerciseMechanicMetadata.
  ///
  /// In es, this message translates to:
  /// **'Mecánica: {value}'**
  String exerciseMechanicMetadata(Object value);

  /// No description provided for @exerciseEquipmentMetadata.
  ///
  /// In es, this message translates to:
  /// **'Equipo: {value}'**
  String exerciseEquipmentMetadata(Object value);

  /// No description provided for @exerciseCategoryMetadata.
  ///
  /// In es, this message translates to:
  /// **'Categoría: {value}'**
  String exerciseCategoryMetadata(Object value);

  /// No description provided for @exercisePrimaryMusclesMetadata.
  ///
  /// In es, this message translates to:
  /// **'Músculos: {value}'**
  String exercisePrimaryMusclesMetadata(Object value);

  /// No description provided for @exerciseSecondaryMusclesMetadata.
  ///
  /// In es, this message translates to:
  /// **'Secundarios: {value}'**
  String exerciseSecondaryMusclesMetadata(Object value);

  /// No description provided for @pauseSessionAction.
  ///
  /// In es, this message translates to:
  /// **'Pausar sesión'**
  String get pauseSessionAction;

  /// No description provided for @finishWorkoutAction.
  ///
  /// In es, this message translates to:
  /// **'Finalizar rutina'**
  String get finishWorkoutAction;

  /// No description provided for @sessionActionsNoProgress.
  ///
  /// In es, this message translates to:
  /// **'Completa al menos una serie para poder finalizar.'**
  String get sessionActionsNoProgress;

  /// No description provided for @sessionActionsIncomplete.
  ///
  /// In es, this message translates to:
  /// **'{completed} de {total} series realizadas. Puedes finalizar o continuar.'**
  String sessionActionsIncomplete(Object completed, Object total);

  /// No description provided for @sessionActionsReady.
  ///
  /// In es, this message translates to:
  /// **'Todas las series están realizadas. Ya puedes finalizar.'**
  String get sessionActionsReady;

  /// No description provided for @finishWorkoutConfirmationTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Finalizar esta rutina?'**
  String get finishWorkoutConfirmationTitle;

  /// No description provided for @finishWorkoutConfirmationDescription.
  ///
  /// In es, this message translates to:
  /// **'La sesión se marcará como completada y ya no podrás registrar más series.'**
  String get finishWorkoutConfirmationDescription;

  /// No description provided for @finishPartialWorkoutConfirmationTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Finalizar la rutina incompleta?'**
  String get finishPartialWorkoutConfirmationTitle;

  /// No description provided for @finishPartialWorkoutConfirmationDescription.
  ///
  /// In es, this message translates to:
  /// **'Se guardarán {completed} de {total} series como realizadas. Las series pendientes ({remaining}) quedarán como no realizadas.'**
  String finishPartialWorkoutConfirmationDescription(
    Object completed,
    Object remaining,
    Object total,
  );

  /// No description provided for @continueWorkoutAction.
  ///
  /// In es, this message translates to:
  /// **'Seguir entrenando'**
  String get continueWorkoutAction;

  /// No description provided for @startWorkoutAction.
  ///
  /// In es, this message translates to:
  /// **'Iniciar entrenamiento'**
  String get startWorkoutAction;

  /// No description provided for @chooseWorkoutDay.
  ///
  /// In es, this message translates to:
  /// **'Elige el día que vas a entrenar.'**
  String get chooseWorkoutDay;

  /// No description provided for @finishPartialWorkoutAction.
  ///
  /// In es, this message translates to:
  /// **'Finalizar de todos modos'**
  String get finishPartialWorkoutAction;

  /// No description provided for @nextLabel.
  ///
  /// In es, this message translates to:
  /// **'Siguiente:'**
  String get nextLabel;

  /// No description provided for @nextExerciseSummary.
  ///
  /// In es, this message translates to:
  /// **'{sets} series x {reps} reps'**
  String nextExerciseSummary(Object reps, Object sets);

  /// No description provided for @selectedClientLabel.
  ///
  /// In es, this message translates to:
  /// **'Asesorado seleccionado: {name}'**
  String selectedClientLabel(Object name);

  /// No description provided for @exerciseCatalogTitle.
  ///
  /// In es, this message translates to:
  /// **'Catálogo de ejercicios'**
  String get exerciseCatalogTitle;

  /// No description provided for @exerciseSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre o identificador...'**
  String get exerciseSearchHint;

  /// No description provided for @exerciseResultsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} ejercicios'**
  String exerciseResultsCount(Object count);

  /// No description provided for @exerciseFiltersAction.
  ///
  /// In es, this message translates to:
  /// **'Filtrar'**
  String get exerciseFiltersAction;

  /// No description provided for @exerciseApplyFilters.
  ///
  /// In es, this message translates to:
  /// **'Aplicar filtros'**
  String get exerciseApplyFilters;

  /// No description provided for @exerciseClearFilters.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtros'**
  String get exerciseClearFilters;

  /// No description provided for @exerciseLoadMore.
  ///
  /// In es, this message translates to:
  /// **'Cargar más'**
  String get exerciseLoadMore;

  /// No description provided for @exerciseEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'No encontramos ejercicios'**
  String get exerciseEmptyTitle;

  /// No description provided for @exerciseEmptyDescription.
  ///
  /// In es, this message translates to:
  /// **'Prueba con otra búsqueda o elimina algunos filtros.'**
  String get exerciseEmptyDescription;

  /// No description provided for @exerciseRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get exerciseRetry;

  /// No description provided for @exerciseDetailsTitle.
  ///
  /// In es, this message translates to:
  /// **'Detalle del ejercicio'**
  String get exerciseDetailsTitle;

  /// No description provided for @exerciseInstructionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Instrucciones'**
  String get exerciseInstructionsTitle;

  /// No description provided for @exerciseNoInstructions.
  ///
  /// In es, this message translates to:
  /// **'No hay instrucciones disponibles en este idioma.'**
  String get exerciseNoInstructions;

  /// No description provided for @exerciseVideoTitle.
  ///
  /// In es, this message translates to:
  /// **'Video de ejecución'**
  String get exerciseVideoTitle;

  /// No description provided for @exerciseVideoPlay.
  ///
  /// In es, this message translates to:
  /// **'Ver video de ejecución'**
  String get exerciseVideoPlay;

  /// No description provided for @exerciseVideoAssign.
  ///
  /// In es, this message translates to:
  /// **'Asignar video de YouTube'**
  String get exerciseVideoAssign;

  /// No description provided for @exerciseVideoEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar video de YouTube'**
  String get exerciseVideoEdit;

  /// No description provided for @exerciseVideoUrlLabel.
  ///
  /// In es, this message translates to:
  /// **'Enlace de YouTube'**
  String get exerciseVideoUrlLabel;

  /// No description provided for @exerciseVideoUrlHelp.
  ///
  /// In es, this message translates to:
  /// **'Puedes pegar un enlace de YouTube, Shorts o youtu.be. Déjalo vacío para eliminarlo.'**
  String get exerciseVideoUrlHelp;

  /// No description provided for @exerciseVideoInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un enlace HTTPS válido de YouTube.'**
  String get exerciseVideoInvalid;

  /// No description provided for @exerciseVideoSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar video'**
  String get exerciseVideoSave;

  /// No description provided for @exerciseVideoSaved.
  ///
  /// In es, this message translates to:
  /// **'El video quedó asignado para este gimnasio.'**
  String get exerciseVideoSaved;

  /// No description provided for @exerciseVideoRemoved.
  ///
  /// In es, this message translates to:
  /// **'Se eliminó el video de este ejercicio.'**
  String get exerciseVideoRemoved;

  /// No description provided for @exerciseVideoSaveError.
  ///
  /// In es, this message translates to:
  /// **'No fue posible guardar el video.'**
  String get exerciseVideoSaveError;

  /// No description provided for @exerciseVideoOpenError.
  ///
  /// In es, this message translates to:
  /// **'No fue posible abrir el video.'**
  String get exerciseVideoOpenError;

  /// No description provided for @exerciseLevelLabel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get exerciseLevelLabel;

  /// No description provided for @exerciseCategoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get exerciseCategoryLabel;

  /// No description provided for @exerciseMuscleLabel.
  ///
  /// In es, this message translates to:
  /// **'Músculo principal'**
  String get exerciseMuscleLabel;

  /// No description provided for @exerciseAllFilter.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get exerciseAllFilter;

  /// No description provided for @exerciseErrorUnauthorized.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión ya no permite consultar el catálogo.'**
  String get exerciseErrorUnauthorized;

  /// No description provided for @exerciseErrorUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El catálogo no está disponible por el momento.'**
  String get exerciseErrorUnavailable;

  /// No description provided for @exerciseErrorServer.
  ///
  /// In es, this message translates to:
  /// **'No se pudo consultar el catálogo.'**
  String get exerciseErrorServer;

  /// No description provided for @exerciseErrorInvalidResponse.
  ///
  /// In es, this message translates to:
  /// **'El catálogo devolvió una respuesta inválida.'**
  String get exerciseErrorInvalidResponse;

  /// No description provided for @exerciseErrorTimeout.
  ///
  /// In es, this message translates to:
  /// **'El catálogo tardó demasiado en responder.'**
  String get exerciseErrorTimeout;

  /// No description provided for @exerciseErrorNetwork.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar con el catálogo.'**
  String get exerciseErrorNetwork;

  /// No description provided for @exerciseErrorUnexpected.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error inesperado al consultar ejercicios.'**
  String get exerciseErrorUnexpected;

  /// No description provided for @exerciseFilterBeginner.
  ///
  /// In es, this message translates to:
  /// **'Principiante'**
  String get exerciseFilterBeginner;

  /// No description provided for @exerciseFilterIntermediate.
  ///
  /// In es, this message translates to:
  /// **'Intermedio'**
  String get exerciseFilterIntermediate;

  /// No description provided for @exerciseFilterExpert.
  ///
  /// In es, this message translates to:
  /// **'Experto'**
  String get exerciseFilterExpert;

  /// No description provided for @exerciseFilterStrength.
  ///
  /// In es, this message translates to:
  /// **'Fuerza'**
  String get exerciseFilterStrength;

  /// No description provided for @exerciseFilterStretching.
  ///
  /// In es, this message translates to:
  /// **'Estiramiento'**
  String get exerciseFilterStretching;

  /// No description provided for @exerciseFilterCardio.
  ///
  /// In es, this message translates to:
  /// **'Cardio'**
  String get exerciseFilterCardio;

  /// No description provided for @exerciseFilterPowerlifting.
  ///
  /// In es, this message translates to:
  /// **'Powerlifting'**
  String get exerciseFilterPowerlifting;

  /// No description provided for @exerciseFilterPlyometrics.
  ///
  /// In es, this message translates to:
  /// **'Pliometría'**
  String get exerciseFilterPlyometrics;

  /// No description provided for @exerciseFilterOlympicWeightlifting.
  ///
  /// In es, this message translates to:
  /// **'Halterofilia olímpica'**
  String get exerciseFilterOlympicWeightlifting;

  /// No description provided for @exerciseFilterStrongman.
  ///
  /// In es, this message translates to:
  /// **'Strongman'**
  String get exerciseFilterStrongman;

  /// No description provided for @exerciseFilterBands.
  ///
  /// In es, this message translates to:
  /// **'Bandas'**
  String get exerciseFilterBands;

  /// No description provided for @exerciseFilterBarbell.
  ///
  /// In es, this message translates to:
  /// **'Barra'**
  String get exerciseFilterBarbell;

  /// No description provided for @exerciseFilterBodyOnly.
  ///
  /// In es, this message translates to:
  /// **'Peso corporal'**
  String get exerciseFilterBodyOnly;

  /// No description provided for @exerciseFilterCable.
  ///
  /// In es, this message translates to:
  /// **'Cable'**
  String get exerciseFilterCable;

  /// No description provided for @exerciseFilterDumbbell.
  ///
  /// In es, this message translates to:
  /// **'Mancuernas'**
  String get exerciseFilterDumbbell;

  /// No description provided for @exerciseFilterEzCurlBar.
  ///
  /// In es, this message translates to:
  /// **'Barra Z'**
  String get exerciseFilterEzCurlBar;

  /// No description provided for @exerciseFilterExerciseBall.
  ///
  /// In es, this message translates to:
  /// **'Pelota de ejercicio'**
  String get exerciseFilterExerciseBall;

  /// No description provided for @exerciseFilterFoamRoll.
  ///
  /// In es, this message translates to:
  /// **'Rodillo de espuma'**
  String get exerciseFilterFoamRoll;

  /// No description provided for @exerciseFilterKettlebells.
  ///
  /// In es, this message translates to:
  /// **'Kettlebells'**
  String get exerciseFilterKettlebells;

  /// No description provided for @exerciseFilterMachine.
  ///
  /// In es, this message translates to:
  /// **'Máquina'**
  String get exerciseFilterMachine;

  /// No description provided for @exerciseFilterMedicineBall.
  ///
  /// In es, this message translates to:
  /// **'Balón medicinal'**
  String get exerciseFilterMedicineBall;

  /// No description provided for @exerciseFilterOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get exerciseFilterOther;

  /// No description provided for @exerciseFilterAbdominals.
  ///
  /// In es, this message translates to:
  /// **'Abdominales'**
  String get exerciseFilterAbdominals;

  /// No description provided for @exerciseFilterAbductors.
  ///
  /// In es, this message translates to:
  /// **'Abductores'**
  String get exerciseFilterAbductors;

  /// No description provided for @exerciseFilterAdductors.
  ///
  /// In es, this message translates to:
  /// **'Aductores'**
  String get exerciseFilterAdductors;

  /// No description provided for @exerciseFilterBiceps.
  ///
  /// In es, this message translates to:
  /// **'Bíceps'**
  String get exerciseFilterBiceps;

  /// No description provided for @exerciseFilterCalves.
  ///
  /// In es, this message translates to:
  /// **'Pantorrillas'**
  String get exerciseFilterCalves;

  /// No description provided for @exerciseFilterChest.
  ///
  /// In es, this message translates to:
  /// **'Pecho'**
  String get exerciseFilterChest;

  /// No description provided for @exerciseFilterForearms.
  ///
  /// In es, this message translates to:
  /// **'Antebrazos'**
  String get exerciseFilterForearms;

  /// No description provided for @exerciseFilterGlutes.
  ///
  /// In es, this message translates to:
  /// **'Glúteos'**
  String get exerciseFilterGlutes;

  /// No description provided for @exerciseFilterHamstrings.
  ///
  /// In es, this message translates to:
  /// **'Isquiotibiales'**
  String get exerciseFilterHamstrings;

  /// No description provided for @exerciseFilterLats.
  ///
  /// In es, this message translates to:
  /// **'Dorsales'**
  String get exerciseFilterLats;

  /// No description provided for @exerciseFilterLowerBack.
  ///
  /// In es, this message translates to:
  /// **'Espalda baja'**
  String get exerciseFilterLowerBack;

  /// No description provided for @exerciseFilterMiddleBack.
  ///
  /// In es, this message translates to:
  /// **'Espalda media'**
  String get exerciseFilterMiddleBack;

  /// No description provided for @exerciseFilterNeck.
  ///
  /// In es, this message translates to:
  /// **'Cuello'**
  String get exerciseFilterNeck;

  /// No description provided for @exerciseFilterQuadriceps.
  ///
  /// In es, this message translates to:
  /// **'Cuádriceps'**
  String get exerciseFilterQuadriceps;

  /// No description provided for @exerciseFilterShoulders.
  ///
  /// In es, this message translates to:
  /// **'Hombros'**
  String get exerciseFilterShoulders;

  /// No description provided for @exerciseFilterTraps.
  ///
  /// In es, this message translates to:
  /// **'Trapecios'**
  String get exerciseFilterTraps;

  /// No description provided for @exerciseFilterTriceps.
  ///
  /// In es, this message translates to:
  /// **'Tríceps'**
  String get exerciseFilterTriceps;

  /// No description provided for @clientsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'No hay asesorados asignados'**
  String get clientsEmptyTitle;

  /// No description provided for @clientsEmptyDescription.
  ///
  /// In es, this message translates to:
  /// **'Aquí aparecerán los asesorados que tengas asignados.'**
  String get clientsEmptyDescription;

  /// No description provided for @assignedWorkoutCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0 {Sin rutinas asignadas} =1 {1 rutina asignada} other {{count} rutinas asignadas}}'**
  String assignedWorkoutCount(int count);

  /// No description provided for @clientDetailsTitle.
  ///
  /// In es, this message translates to:
  /// **'Datos del asesorado'**
  String get clientDetailsTitle;

  /// No description provided for @assignedRoutinesTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutinas asignadas'**
  String get assignedRoutinesTitle;

  /// No description provided for @assignedRoutinesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Entrenamientos asignados por este entrenador'**
  String get assignedRoutinesSubtitle;

  /// No description provided for @assignedRoutinesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Este asesorado todavía no tiene rutinas asignadas.'**
  String get assignedRoutinesEmpty;

  /// No description provided for @myAssignedRoutinesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes rutinas asignadas.'**
  String get myAssignedRoutinesEmpty;

  /// No description provided for @birthdateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get birthdateLabel;

  /// No description provided for @clientCreatedAtLabel.
  ///
  /// In es, this message translates to:
  /// **'Registrado'**
  String get clientCreatedAtLabel;

  /// No description provided for @goalsTitle.
  ///
  /// In es, this message translates to:
  /// **'Objetivos'**
  String get goalsTitle;

  /// No description provided for @goalsEmpty.
  ///
  /// In es, this message translates to:
  /// **'No se han registrado objetivos.'**
  String get goalsEmpty;

  /// No description provided for @valueNotAvailable.
  ///
  /// In es, this message translates to:
  /// **'No disponible'**
  String get valueNotAvailable;

  /// No description provided for @weightKilograms.
  ///
  /// In es, this message translates to:
  /// **'{weight} kg'**
  String weightKilograms(double weight);

  /// No description provided for @workoutMetadata.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1 {{day} · 1 ejercicio} other {{day} · {count} ejercicios}}'**
  String workoutMetadata(int count, String day);

  /// No description provided for @workoutPlannedMetadata.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1 {{day} · 1 ejercicio} other {{day} · {count} ejercicios}} · {weeks, plural, =1 {1 semana} other {{weeks} semanas}} · Inicia {date}'**
  String workoutPlannedMetadata(int count, String date, String day, int weeks);

  /// No description provided for @workoutWeeklyMetadata.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =1 {1 día} other {{days} días}} · {exercises, plural, =1 {1 ejercicio} other {{exercises} ejercicios}} · {weeks, plural, =1 {1 semana} other {{weeks} semanas}} · Inicia {date}'**
  String workoutWeeklyMetadata(int days, String date, int exercises, int weeks);

  /// No description provided for @workoutDaysCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1 {1 día} other {{count} días}}'**
  String workoutDaysCount(int count);

  /// No description provided for @workoutExerciseDay.
  ///
  /// In es, this message translates to:
  /// **'{day}: {exerciseId}'**
  String workoutExerciseDay(String day, String exerciseId);

  /// No description provided for @workoutExerciseDaySetsReps.
  ///
  /// In es, this message translates to:
  /// **'{day}: {exerciseId} · {sets} × {reps}'**
  String workoutExerciseDaySetsReps(
    String day,
    String exerciseId,
    int sets,
    int reps,
  );

  /// No description provided for @workoutExerciseSetsReps.
  ///
  /// In es, this message translates to:
  /// **'{exerciseId}: {sets} × {reps}'**
  String workoutExerciseSetsReps(String exerciseId, int sets, int reps);

  /// No description provided for @viewRoutineDetails.
  ///
  /// In es, this message translates to:
  /// **'Ver detalle'**
  String get viewRoutineDetails;

  /// No description provided for @pauseLabel.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get pauseLabel;

  /// No description provided for @routineDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Detalle de rutina'**
  String get routineDetailTitle;

  /// No description provided for @routineNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró la rutina.'**
  String get routineNotFound;

  /// No description provided for @routineAssignedTo.
  ///
  /// In es, this message translates to:
  /// **'Asignada a {name}'**
  String routineAssignedTo(String name);

  /// No description provided for @weeklyPlanTitle.
  ///
  /// In es, this message translates to:
  /// **'Plan semanal'**
  String get weeklyPlanTitle;

  /// No description provided for @weeklyPlanSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Abre cada día para consultar ejercicios, series, repeticiones y descanso.'**
  String get weeklyPlanSubtitle;

  /// No description provided for @routineDayExerciseCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1 {1 ejercicio programado} other {{count} ejercicios programados}}'**
  String routineDayExerciseCount(int count);

  /// No description provided for @restSecondsValue.
  ///
  /// In es, this message translates to:
  /// **'{count} s'**
  String restSecondsValue(int count);

  /// No description provided for @inactiveStatus.
  ///
  /// In es, this message translates to:
  /// **'Por iniciar'**
  String get inactiveStatus;

  /// No description provided for @assignedStatus.
  ///
  /// In es, this message translates to:
  /// **'Asignada'**
  String get assignedStatus;

  /// No description provided for @pendingStatus.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get pendingStatus;

  /// No description provided for @weekdayMonday.
  ///
  /// In es, this message translates to:
  /// **'Lunes'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In es, this message translates to:
  /// **'Martes'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In es, this message translates to:
  /// **'Miércoles'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In es, this message translates to:
  /// **'Jueves'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In es, this message translates to:
  /// **'Viernes'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In es, this message translates to:
  /// **'Sábado'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In es, this message translates to:
  /// **'Domingo'**
  String get weekdaySunday;

  /// No description provided for @dayNotAssigned.
  ///
  /// In es, this message translates to:
  /// **'Día sin asignar'**
  String get dayNotAssigned;

  /// No description provided for @clientErrorUnauthorized.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión ya no permite consultar asesorados.'**
  String get clientErrorUnauthorized;

  /// No description provided for @clientErrorUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El servicio de asesorados no está disponible por el momento.'**
  String get clientErrorUnavailable;

  /// No description provided for @clientErrorServer.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron consultar los asesorados.'**
  String get clientErrorServer;

  /// No description provided for @clientErrorInvalidResponse.
  ///
  /// In es, this message translates to:
  /// **'El servicio de asesorados devolvió una respuesta inválida.'**
  String get clientErrorInvalidResponse;

  /// No description provided for @clientErrorTimeout.
  ///
  /// In es, this message translates to:
  /// **'El servicio de asesorados tardó demasiado en responder.'**
  String get clientErrorTimeout;

  /// No description provided for @clientErrorNetwork.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar con el servicio de asesorados.'**
  String get clientErrorNetwork;

  /// No description provided for @clientErrorUnexpected.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error inesperado al consultar asesorados.'**
  String get clientErrorUnexpected;

  /// No description provided for @personalPlansTitle.
  ///
  /// In es, this message translates to:
  /// **'Planes personales'**
  String get personalPlansTitle;

  /// No description provided for @personalPlansCurrent.
  ///
  /// In es, this message translates to:
  /// **'Plan actual'**
  String get personalPlansCurrent;

  /// No description provided for @personalPlansFree.
  ///
  /// In es, this message translates to:
  /// **'Gratis'**
  String get personalPlansFree;

  /// No description provided for @personalPlansError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los planes.'**
  String get personalPlansError;

  /// No description provided for @personalPlansEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay planes disponibles por el momento.'**
  String get personalPlansEmpty;

  /// No description provided for @personalPlansRetry.
  ///
  /// In es, this message translates to:
  /// **'Volver a intentar'**
  String get personalPlansRetry;

  /// No description provided for @personalPlansRefresh.
  ///
  /// In es, this message translates to:
  /// **'Consultar plan vigente'**
  String get personalPlansRefresh;

  /// No description provided for @personalPlansPayerEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo para el pago'**
  String get personalPlansPayerEmail;

  /// No description provided for @personalPlansInvalidEmail.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo válido.'**
  String get personalPlansInvalidEmail;

  /// No description provided for @personalPlansPaymentSubmitted.
  ///
  /// In es, this message translates to:
  /// **'Pago enviado. El plan se actualizará cuando Mercado Pago confirme el cobro.'**
  String get personalPlansPaymentSubmitted;

  /// No description provided for @personalPlansPaymentCancelled.
  ///
  /// In es, this message translates to:
  /// **'Cancelaste el pago.'**
  String get personalPlansPaymentCancelled;

  /// No description provided for @personalPlansPaymentFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar el pago. Vuelve a intentarlo.'**
  String get personalPlansPaymentFailed;

  /// No description provided for @personalPlansCheckoutUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El pago no está disponible en este momento.'**
  String get personalPlansCheckoutUnavailable;

  /// No description provided for @personalPlansOpeningCheckout.
  ///
  /// In es, this message translates to:
  /// **'Abriendo el pago…'**
  String get personalPlansOpeningCheckout;

  /// No description provided for @personalPlansPay.
  ///
  /// In es, this message translates to:
  /// **'Pagar con Mercado Pago'**
  String get personalPlansPay;

  /// No description provided for @personalPlansTaxIncluded.
  ///
  /// In es, this message translates to:
  /// **'Impuestos incluidos'**
  String get personalPlansTaxIncluded;

  /// No description provided for @personalPlansUnlimitedRoutines.
  ///
  /// In es, this message translates to:
  /// **'Rutinas personales ilimitadas'**
  String get personalPlansUnlimitedRoutines;

  /// No description provided for @personalPlansUnlimitedHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial de progreso ilimitado'**
  String get personalPlansUnlimitedHistory;

  /// No description provided for @personalPlansRoutines.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 rutina personal} other{{count} rutinas personales}}'**
  String personalPlansRoutines(int count);

  /// No description provided for @personalPlansHistory.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 mes de historial} other{{count} meses de historial}}'**
  String personalPlansHistory(int count);

  /// No description provided for @editRoutineAction.
  ///
  /// In es, this message translates to:
  /// **'Editar rutina'**
  String get editRoutineAction;

  /// No description provided for @deleteRoutineAction.
  ///
  /// In es, this message translates to:
  /// **'Eliminar rutina'**
  String get deleteRoutineAction;

  /// No description provided for @deleteRoutineDescription.
  ///
  /// In es, this message translates to:
  /// **'La rutina dejará de aparecer en la lista. Las sesiones registradas se conservarán.'**
  String get deleteRoutineDescription;

  /// No description provided for @routineChangesSaved.
  ///
  /// In es, this message translates to:
  /// **'Cambios guardados.'**
  String get routineChangesSaved;

  /// No description provided for @routineDeleted.
  ///
  /// In es, this message translates to:
  /// **'Rutina eliminada.'**
  String get routineDeleted;

  /// No description provided for @routineStartDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha de inicio'**
  String get routineStartDateLabel;

  /// No description provided for @routineManagementError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar la rutina. Intenta de nuevo.'**
  String get routineManagementError;

  /// No description provided for @settingsTabLabel.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTabLabel;

  /// No description provided for @pushSettingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones push'**
  String get pushSettingsTitle;

  /// No description provided for @notificationInboxEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes notificaciones.'**
  String get notificationInboxEmpty;

  /// No description provided for @notificationInboxUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron actualizar tus notificaciones.'**
  String get notificationInboxUnavailable;

  /// No description provided for @notificationInboxRefresh.
  ///
  /// In es, this message translates to:
  /// **'Actualizar notificaciones'**
  String get notificationInboxRefresh;

  /// No description provided for @workoutWallpaperTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen del entrenamiento'**
  String get workoutWallpaperTitle;

  /// No description provided for @workoutWallpaperCompleted.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento terminado'**
  String get workoutWallpaperCompleted;

  /// No description provided for @workoutWallpaperSetsLabel.
  ///
  /// In es, this message translates to:
  /// **'Series realizadas'**
  String get workoutWallpaperSetsLabel;

  /// No description provided for @workoutWallpaperReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones'**
  String get workoutWallpaperReps;

  /// No description provided for @workoutWallpaperVolume.
  ///
  /// In es, this message translates to:
  /// **'Volumen'**
  String get workoutWallpaperVolume;

  /// No description provided for @workoutWallpaperSets.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 serie} other{{count} series}}'**
  String workoutWallpaperSets(int count);

  /// No description provided for @workoutWallpaperMoreExercises.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{+1 ejercicio} other{+{count} ejercicios}}'**
  String workoutWallpaperMoreExercises(int count);

  /// No description provided for @workoutWallpaperHoursMinutes.
  ///
  /// In es, this message translates to:
  /// **'{hours} h {minutes} min'**
  String workoutWallpaperHoursMinutes(int hours, int minutes);

  /// No description provided for @workoutWallpaperMinutes.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String workoutWallpaperMinutes(int minutes);

  /// No description provided for @workoutWallpaperSeconds.
  ///
  /// In es, this message translates to:
  /// **'{seconds} s'**
  String workoutWallpaperSeconds(int seconds);

  /// No description provided for @workoutWallpaperShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get workoutWallpaperShare;

  /// No description provided for @workoutWallpaperDownload.
  ///
  /// In es, this message translates to:
  /// **'Descargar imagen'**
  String get workoutWallpaperDownload;

  /// No description provided for @workoutWallpaperSaved.
  ///
  /// In es, this message translates to:
  /// **'Imagen guardada.'**
  String get workoutWallpaperSaved;

  /// No description provided for @workoutWallpaperExportError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo exportar la imagen. Intenta de nuevo.'**
  String get workoutWallpaperExportError;

  /// No description provided for @workoutHistoryCompleted.
  ///
  /// In es, this message translates to:
  /// **'Entrenamientos terminados'**
  String get workoutHistoryCompleted;

  /// No description provided for @workoutHistoryMonthEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay entrenamientos terminados en este mes.'**
  String get workoutHistoryMonthEmpty;

  /// No description provided for @workoutHistoryRoutineFallback.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get workoutHistoryRoutineFallback;

  /// No description provided for @workoutHistoryGenerateWallpaper.
  ///
  /// In es, this message translates to:
  /// **'Generar imagen del entrenamiento'**
  String get workoutHistoryGenerateWallpaper;

  /// No description provided for @workoutWallpaperQuotaRemaining.
  ///
  /// In es, this message translates to:
  /// **'{remaining} de {limit} generaciones disponibles este mes'**
  String workoutWallpaperQuotaRemaining(int remaining, int limit);

  /// No description provided for @workoutWallpaperQuotaExhausted.
  ///
  /// In es, this message translates to:
  /// **'Se agotaron las generaciones de este mes.'**
  String get workoutWallpaperQuotaExhausted;

  /// No description provided for @workoutWallpaperQuotaResets.
  ///
  /// In es, this message translates to:
  /// **'La cuota se reinicia el {date}.'**
  String workoutWallpaperQuotaResets(String date);

  /// No description provided for @workoutWallpaperQuotaUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Conéctate a internet para comprobar la cuota de imágenes.'**
  String get workoutWallpaperQuotaUnavailable;

  /// No description provided for @workoutWallpaperSyncRequired.
  ///
  /// In es, this message translates to:
  /// **'La imagen estará disponible cuando se sincronice el entrenamiento.'**
  String get workoutWallpaperSyncRequired;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
