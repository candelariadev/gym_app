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

  /// No description provided for @bodySummaryWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso corporal'**
  String get bodySummaryWeight;

  /// No description provided for @bodySummaryTab.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get bodySummaryTab;

  /// No description provided for @bodyMetricsTab.
  ///
  /// In es, this message translates to:
  /// **'Métricas'**
  String get bodyMetricsTab;

  /// No description provided for @bodyMonthChange.
  ///
  /// In es, this message translates to:
  /// **'Cambio del mes'**
  String get bodyMonthChange;

  /// No description provided for @bodyFirstRecord.
  ///
  /// In es, this message translates to:
  /// **'Primera medición del mes. Con otra podrás comparar el cambio.'**
  String get bodyFirstRecord;

  /// No description provided for @bodyFatShort.
  ///
  /// In es, this message translates to:
  /// **'Grasa estimada'**
  String get bodyFatShort;

  /// No description provided for @bodyPoints.
  ///
  /// In es, this message translates to:
  /// **'{value} p. p.'**
  String bodyPoints(String value);

  /// No description provided for @bodyRecords.
  ///
  /// In es, this message translates to:
  /// **'Registros del mes'**
  String get bodyRecords;

  /// No description provided for @bodyOpenMetrics.
  ///
  /// In es, this message translates to:
  /// **'Ir a Métricas'**
  String get bodyOpenMetrics;

  /// No description provided for @bodyComparisonDates.
  ///
  /// In es, this message translates to:
  /// **'Del {start} al {end}'**
  String bodyComparisonDates(String start, String end);

  /// No description provided for @bodyRecorded.
  ///
  /// In es, this message translates to:
  /// **'Medición registrada'**
  String get bodyRecorded;

  /// No description provided for @bodyTitle.
  ///
  /// In es, this message translates to:
  /// **'Mediciones corporales'**
  String get bodyTitle;

  /// No description provided for @bodyDescription.
  ///
  /// In es, this message translates to:
  /// **'Peso, pliegues y evolución por fecha'**
  String get bodyDescription;

  /// No description provided for @bodyLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo consultar el calendario de tu cuenta.'**
  String get bodyLoadError;

  /// No description provided for @bodyEmptyDay.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay una medición para este día.'**
  String get bodyEmptyDay;

  /// No description provided for @bodyEmptyMonth.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay mediciones este mes.'**
  String get bodyEmptyMonth;

  /// No description provided for @bodyNoEstimate.
  ///
  /// In es, this message translates to:
  /// **'Sin estimación de grasa'**
  String get bodyNoEstimate;

  /// No description provided for @bodyOutside.
  ///
  /// In es, this message translates to:
  /// **'Medidas guardadas. Fuera del rango de estimación del método.'**
  String get bodyOutside;

  /// No description provided for @bodyEstimated.
  ///
  /// In es, this message translates to:
  /// **'Grasa corporal estimada · {value} %'**
  String bodyEstimated(String value);

  /// No description provided for @bodyMethodNote.
  ///
  /// In es, this message translates to:
  /// **'Jackson–Pollock de tres pliegues y conversión de Siri. Estimación para hombres de 18–61 años o mujeres de 18–55, con suma de hasta 120 mm.'**
  String get bodyMethodNote;

  /// No description provided for @bodySite.
  ///
  /// In es, this message translates to:
  /// **'{site, select, CHEST{Pectoral} ABDOMEN{Abdominal} THIGH{Muslo anterior} TRICEPS{Tríceps} SUPRAILIAC{Suprailíaco} GLUTEAL{Glúteo} FLANK{Flanco} ADDUCTOR{Aductor} other{Pliegue}}'**
  String bodySite(String site);

  /// No description provided for @bodyAdd.
  ///
  /// In es, this message translates to:
  /// **'Registrar medición'**
  String get bodyAdd;

  /// No description provided for @bodyEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar medición'**
  String get bodyEdit;

  /// No description provided for @bodySave.
  ///
  /// In es, this message translates to:
  /// **'Guardar medición'**
  String get bodySave;

  /// No description provided for @bodyWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso (kg)'**
  String get bodyWeight;

  /// No description provided for @bodyAge.
  ///
  /// In es, this message translates to:
  /// **'Edad el día de la medición (años)'**
  String get bodyAge;

  /// No description provided for @bodyProtocol.
  ///
  /// In es, this message translates to:
  /// **'Método de registro'**
  String get bodyProtocol;

  /// No description provided for @bodyProtocolName.
  ///
  /// In es, this message translates to:
  /// **'{protocol, select, JP3_MEN{Tres pliegues · hombres} JP3_WOMEN{Tres pliegues · mujeres} other{Solo registro}}'**
  String bodyProtocolName(String protocol);

  /// No description provided for @bodyOptional.
  ///
  /// In es, this message translates to:
  /// **'Otros pliegues (opcional)'**
  String get bodyOptional;

  /// No description provided for @bodyInvalid.
  ///
  /// In es, this message translates to:
  /// **'Introduce un valor mayor que cero y hasta {max}.'**
  String bodyInvalid(int max);

  /// No description provided for @bodyConflict.
  ///
  /// In es, this message translates to:
  /// **'Esta medición cambió en otro dispositivo. Vuelve a cargarla para editar la versión actual.'**
  String get bodyConflict;

  /// No description provided for @bodyReload.
  ///
  /// In es, this message translates to:
  /// **'Cargar versión actual'**
  String get bodyReload;

  /// No description provided for @bodyMonthlyLimitReached.
  ///
  /// In es, this message translates to:
  /// **'Se alcanzó el límite de mediciones para ese mes. Puedes editar un registro existente.'**
  String get bodyMonthlyLimitReached;

  /// No description provided for @bodyRetryAccess.
  ///
  /// In es, this message translates to:
  /// **'Reintentar acceso a mediciones'**
  String get bodyRetryAccess;

  /// No description provided for @bodySaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar. Revisa la conexión y vuelve a intentarlo.'**
  String get bodySaveError;

  /// No description provided for @trainingTourTitle.
  ///
  /// In es, this message translates to:
  /// **'Guía de la rutina'**
  String get trainingTourTitle;

  /// No description provided for @tourStep.
  ///
  /// In es, this message translates to:
  /// **'Paso {current} de {total}'**
  String tourStep(int current, int total);

  /// No description provided for @tourPrescription.
  ///
  /// In es, this message translates to:
  /// **'{sets} series · {reps} reps'**
  String tourPrescription(int sets, String reps);

  /// No description provided for @tourYourRoutine.
  ///
  /// In es, this message translates to:
  /// **'En tu rutina'**
  String get tourYourRoutine;

  /// No description provided for @tourPrevious.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get tourPrevious;

  /// No description provided for @tourNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get tourNext;

  /// No description provided for @tourFinish.
  ///
  /// In es, this message translates to:
  /// **'Volver a la rutina'**
  String get tourFinish;

  /// No description provided for @tourEmpty.
  ///
  /// In es, this message translates to:
  /// **'La guía todavía no está disponible.'**
  String get tourEmpty;

  /// No description provided for @tourLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la guía. Puedes volver a tu rutina o reintentar.'**
  String get tourLoadError;

  /// No description provided for @routineCalcReference.
  ///
  /// In es, this message translates to:
  /// **'1RM de referencia'**
  String get routineCalcReference;

  /// No description provided for @routineCalcVolume.
  ///
  /// In es, this message translates to:
  /// **'Volumen semanal'**
  String get routineCalcVolume;

  /// No description provided for @routineCalcVolumeHint.
  ///
  /// In es, this message translates to:
  /// **'Series equivalentes por músculo, con una sesión por cada día programado.'**
  String get routineCalcVolumeHint;

  /// No description provided for @routineCalcUnknown.
  ///
  /// In es, this message translates to:
  /// **'{count} series sin coeficiente quedan fuera del desglose.'**
  String routineCalcUnknown(int count);

  /// No description provided for @routineCalcLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar. Comprueba la conexión y vuelve a intentarlo.'**
  String get routineCalcLoadError;

  /// No description provided for @routineCalcRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get routineCalcRetry;

  /// No description provided for @routineCalcMuscle.
  ///
  /// In es, this message translates to:
  /// **'{key, select, quads{Cuádriceps} hamstrings{Isquiotibiales} glutes{Glúteos} chest{Pecho} shoulders{Hombros} back{Espalda} rearDelts{Deltoides posteriores} traps{Trapecios} biceps{Bíceps} triceps{Tríceps} calves{Gemelos} abs{Abdomen} forearms{Antebrazos} adductors{Aductores} abductors{Abductores} neck{Cuello} other{Otro grupo}}'**
  String routineCalcMuscle(String key);

  /// No description provided for @routineMusclesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Series por semana según el músculo principal'**
  String get routineMusclesSubtitle;

  /// No description provided for @routineMusclesFront.
  ///
  /// In es, this message translates to:
  /// **'Cuerpo de frente'**
  String get routineMusclesFront;

  /// No description provided for @routineMusclesBack.
  ///
  /// In es, this message translates to:
  /// **'Cuerpo de espalda'**
  String get routineMusclesBack;

  /// No description provided for @routineMusclesLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando los músculos de la rutina…'**
  String get routineMusclesLoading;

  /// No description provided for @routineMusclesUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los músculos de esta rutina. Comprueba la conexión y vuelve a intentarlo.'**
  String get routineMusclesUnavailable;

  /// No description provided for @routineMusclesUnclassified.
  ///
  /// In es, this message translates to:
  /// **'El catálogo no indica qué músculos trabajan estos ejercicios.'**
  String get routineMusclesUnclassified;

  /// No description provided for @routineMusclesPartial.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 ejercicio no aparece aquí porque falta su músculo principal.} other{{count} ejercicios no aparecen aquí porque falta su músculo principal.}}'**
  String routineMusclesPartial(int count);

  /// No description provided for @routineMuscleSets.
  ///
  /// In es, this message translates to:
  /// **'{muscle}: {count, plural, =1{1 serie} other{{count} series}}'**
  String routineMuscleSets(String muscle, int count);

  /// No description provided for @routineMusclesRange.
  ///
  /// In es, this message translates to:
  /// **'{min}–{max} series'**
  String routineMusclesRange(int min, int max);

  /// No description provided for @routineMusclesRangeFrom.
  ///
  /// In es, this message translates to:
  /// **'{min} o más series'**
  String routineMusclesRangeFrom(int min);

  /// No description provided for @routineCalcLoad.
  ///
  /// In es, this message translates to:
  /// **'Calcular cargas'**
  String get routineCalcLoad;

  /// No description provided for @routineCalcPercent.
  ///
  /// In es, this message translates to:
  /// **'Porcentaje inicial del 1RM'**
  String get routineCalcPercent;

  /// No description provided for @routineCalcStep.
  ///
  /// In es, this message translates to:
  /// **'Cambio por serie (puntos porcentuales)'**
  String get routineCalcStep;

  /// No description provided for @routineCalcHint.
  ///
  /// In es, this message translates to:
  /// **'Usa 0 para repetir la carga o un valor negativo para reducirla.'**
  String get routineCalcHint;

  /// No description provided for @routineCalcRange.
  ///
  /// In es, this message translates to:
  /// **'Revisa la referencia y los porcentajes de las series.'**
  String get routineCalcRange;

  /// No description provided for @routineCalcSubmit.
  ///
  /// In es, this message translates to:
  /// **'Calcular'**
  String get routineCalcSubmit;

  /// No description provided for @exercisePeriodRecords.
  ///
  /// In es, this message translates to:
  /// **'Récords por ejercicio del periodo'**
  String get exercisePeriodRecords;

  /// No description provided for @kilogramSymbol.
  ///
  /// In es, this message translates to:
  /// **'kg'**
  String get kilogramSymbol;

  /// No description provided for @formattedKilograms.
  ///
  /// In es, this message translates to:
  /// **'{weight} kg'**
  String formattedKilograms(String weight);

  /// No description provided for @weightUnitLabel.
  ///
  /// In es, this message translates to:
  /// **'Unidad de peso'**
  String get weightUnitLabel;

  /// No description provided for @currentTrainingStreak.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Racha actual: 1 día} other{Racha actual: {count} días}}'**
  String currentTrainingStreak(int count);

  /// No description provided for @plannedRestDay.
  ///
  /// In es, this message translates to:
  /// **'Descanso programado'**
  String get plannedRestDay;

  /// No description provided for @periodSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen del periodo'**
  String get periodSummary;

  /// No description provided for @periodBest.
  ///
  /// In es, this message translates to:
  /// **'Mayor peso en este periodo'**
  String get periodBest;

  /// No description provided for @calendarMonthSummary.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin días entrenados este mes} one{1 día entrenado este mes} other{{count} días entrenados este mes}}'**
  String calendarMonthSummary(int count);

  /// No description provided for @setsProgressCount.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total} series'**
  String setsProgressCount(int done, int total);

  /// No description provided for @inboxUnread.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Estás al día} one{1 notificación sin leer} other{{count} notificaciones sin leer}}'**
  String inboxUnread(int count);

  /// No description provided for @inboxMarkAll.
  ///
  /// In es, this message translates to:
  /// **'Marcar todas como leídas'**
  String get inboxMarkAll;

  /// No description provided for @inboxEarlier.
  ///
  /// In es, this message translates to:
  /// **'Anteriores'**
  String get inboxEarlier;

  /// No description provided for @inboxThisWeek.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get inboxThisWeek;

  /// No description provided for @inboxToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get inboxToday;

  /// No description provided for @appearanceTitle.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get appearanceTitle;

  /// No description provided for @appearanceSystem.
  ///
  /// In es, this message translates to:
  /// **'Usar tema del sistema'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get appearanceDark;

  /// No description provided for @recentTrainingWeek.
  ///
  /// In es, this message translates to:
  /// **'Últimos 7 días'**
  String get recentTrainingWeek;

  /// No description provided for @trainNavigation.
  ///
  /// In es, this message translates to:
  /// **'Entrenar'**
  String get trainNavigation;

  /// No description provided for @progressNavigation.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get progressNavigation;

  /// No description provided for @activityDayEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin entrenamiento registrado'**
  String get activityDayEmpty;

  /// No description provided for @activityDayCompleted.
  ///
  /// In es, this message translates to:
  /// **'Día entrenado'**
  String get activityDayCompleted;

  /// No description provided for @accountUsername.
  ///
  /// In es, this message translates to:
  /// **'Usuario de GymSAS'**
  String get accountUsername;

  /// No description provided for @privacyPolicy.
  ///
  /// In es, this message translates to:
  /// **'Aviso de privacidad'**
  String get privacyPolicy;

  /// No description provided for @privacyOpenError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el aviso de privacidad.'**
  String get privacyOpenError;

  /// No description provided for @accountDeletionTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar mi cuenta'**
  String get accountDeletionTitle;

  /// No description provided for @accountDeletionExplanation.
  ///
  /// In es, this message translates to:
  /// **'Solicita eliminar tu cuenta Gymzas y sus datos. Puede tardar hasta 30 días. Si tienes una suscripción, cancélala en la tienda donde la contrataste.'**
  String get accountDeletionExplanation;

  /// No description provided for @accountDeletionConfirm.
  ///
  /// In es, this message translates to:
  /// **'Solicitar eliminación'**
  String get accountDeletionConfirm;

  /// No description provided for @accountDeletionSent.
  ///
  /// In es, this message translates to:
  /// **'Solicitud recibida. Referencia: {reference}.'**
  String accountDeletionSent(String reference);

  /// No description provided for @accountDeletionError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo registrar la solicitud. Intenta de nuevo.'**
  String get accountDeletionError;

  /// No description provided for @requiredPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Actualiza tu contraseña'**
  String get requiredPasswordTitle;

  /// No description provided for @requiredPasswordIntro.
  ///
  /// In es, this message translates to:
  /// **'Elige una contraseña nueva para continuar en Gymzas.'**
  String get requiredPasswordIntro;

  /// No description provided for @requiredPasswordNew.
  ///
  /// In es, this message translates to:
  /// **'Nueva contraseña'**
  String get requiredPasswordNew;

  /// No description provided for @requiredPasswordConfirm.
  ///
  /// In es, this message translates to:
  /// **'Confirma tu contraseña'**
  String get requiredPasswordConfirm;

  /// No description provided for @requiredPasswordSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar contraseña'**
  String get requiredPasswordSave;

  /// No description provided for @requiredPasswordBack.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio de sesión'**
  String get requiredPasswordBack;

  /// No description provided for @requiredPasswordPolicy.
  ///
  /// In es, this message translates to:
  /// **'Usa al menos 8 caracteres, un número y un símbolo. El límite es de 72 bytes.'**
  String get requiredPasswordPolicy;

  /// No description provided for @requiredPasswordMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get requiredPasswordMismatch;

  /// No description provided for @requiredPasswordSaved.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actualizada. Inicia sesión con tu nueva contraseña.'**
  String get requiredPasswordSaved;

  /// No description provided for @requiredPasswordExpired.
  ///
  /// In es, this message translates to:
  /// **'El acceso temporal venció. Vuelve a iniciar sesión.'**
  String get requiredPasswordExpired;

  /// No description provided for @requiredPasswordInvalid.
  ///
  /// In es, this message translates to:
  /// **'Elige una contraseña nueva que cumpla los requisitos y sea distinta de la anterior.'**
  String get requiredPasswordInvalid;

  /// No description provided for @requiredPasswordSaveError.
  ///
  /// In es, this message translates to:
  /// **'No fue posible guardar la contraseña. Intenta nuevamente.'**
  String get requiredPasswordSaveError;

  /// No description provided for @ownPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar mi contraseña'**
  String get ownPasswordTitle;

  /// No description provided for @ownPasswordIntro.
  ///
  /// In es, this message translates to:
  /// **'Al guardar, tendrás que iniciar sesión con tu nueva contraseña.'**
  String get ownPasswordIntro;

  /// No description provided for @ownPasswordCurrent.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actual'**
  String get ownPasswordCurrent;

  /// No description provided for @ownPasswordInvalid.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu contraseña actual y elige una contraseña nueva distinta.'**
  String get ownPasswordInvalid;

  /// No description provided for @ownPasswordSessionExpired.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión venció. Vuelve a iniciar sesión para cambiar tu contraseña.'**
  String get ownPasswordSessionExpired;

  /// No description provided for @showPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get hidePassword;

  /// No description provided for @routineAssignmentInvalid.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la rutina. Intenta de nuevo.'**
  String get routineAssignmentInvalid;

  /// No description provided for @routinePlanDayLimit.
  ///
  /// In es, this message translates to:
  /// **'{limit, plural, =1 {Tu plan permite hasta 1 día por semana en cada rutina.} other {Tu plan permite hasta {limit} días por semana en cada rutina.}}'**
  String routinePlanDayLimit(int limit);

  /// No description provided for @routineStartDateInPast.
  ///
  /// In es, this message translates to:
  /// **'Elige una fecha de inicio que no haya pasado.'**
  String get routineStartDateInPast;

  /// No description provided for @routineStartDateRequired.
  ///
  /// In es, this message translates to:
  /// **'Elige una fecha de inicio para la rutina.'**
  String get routineStartDateRequired;

  /// No description provided for @routineTrainingDayRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona al menos un día de entrenamiento.'**
  String get routineTrainingDayRequired;

  /// No description provided for @routineExercisePerDayRequired.
  ///
  /// In es, this message translates to:
  /// **'Agrega un ejercicio en cada día de entrenamiento que esté vacío.'**
  String get routineExercisePerDayRequired;

  /// No description provided for @routineExercisePerDayMaximum.
  ///
  /// In es, this message translates to:
  /// **'Cada día admite hasta {maximum} ejercicios. Quita los que sobren.'**
  String routineExercisePerDayMaximum(int maximum);

  /// No description provided for @routineExerciseUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Un ejercicio ya no está disponible. Reemplázalo desde el catálogo.'**
  String get routineExerciseUnavailable;

  /// No description provided for @routineSelectedMethodUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Un método seleccionado ya no está disponible. Cámbialo o quítalo para guardar la rutina.'**
  String get routineSelectedMethodUnavailable;

  /// No description provided for @routineSelectedMethodSettingsInvalid.
  ///
  /// In es, this message translates to:
  /// **'Revisa la configuración del método y sus ejercicios vinculados, o quita el método para guardar la rutina.'**
  String get routineSelectedMethodSettingsInvalid;

  /// No description provided for @routineSetTargetsInvalid.
  ///
  /// In es, this message translates to:
  /// **'Revisa las repeticiones, las cargas y el orden en la configuración de series.'**
  String get routineSetTargetsInvalid;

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

  /// No description provided for @noInternetLabel.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a internet'**
  String get noInternetLabel;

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

  /// No description provided for @emailAccountOpen.
  ///
  /// In es, this message translates to:
  /// **'Entrar con correo'**
  String get emailAccountOpen;

  /// No description provided for @emailAccountCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta individual'**
  String get emailAccountCreate;

  /// No description provided for @emailAccountHaveAccount.
  ///
  /// In es, this message translates to:
  /// **'Ya tengo una cuenta'**
  String get emailAccountHaveAccount;

  /// No description provided for @emailAccountAddress.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get emailAccountAddress;

  /// No description provided for @emailAccountInvalidAddress.
  ///
  /// In es, this message translates to:
  /// **'Escribe un correo completo, por ejemplo nombre@gmail.com.'**
  String get emailAccountInvalidAddress;

  /// No description provided for @emailAccountSuggestion.
  ///
  /// In es, this message translates to:
  /// **'¿Quisiste escribir {email}?'**
  String emailAccountSuggestion(String email);

  /// No description provided for @emailAccountNotAccepted.
  ///
  /// In es, this message translates to:
  /// **'Ese correo no puede recibir mensajes. Revisa que esté bien escrito y no uses correos temporales.'**
  String get emailAccountNotAccepted;

  /// No description provided for @emailAccountLimitReached.
  ///
  /// In es, this message translates to:
  /// **'Llegaste al límite de correos. Puedes pedir 2 cambios de contraseña cada 30 días y 3 correos de verificación al día. Revisa tu correo no deseado o escribe a soporte@gymzas.com.'**
  String get emailAccountLimitReached;

  /// No description provided for @emailAccountPasswordHint.
  ///
  /// In es, this message translates to:
  /// **'Usa al menos 8 caracteres.'**
  String get emailAccountPasswordHint;

  /// No description provided for @emailAccountWeakPassword.
  ///
  /// In es, this message translates to:
  /// **'Elige una contraseña más segura e inténtalo de nuevo.'**
  String get emailAccountWeakPassword;

  /// No description provided for @emailAccountAlreadyInUse.
  ///
  /// In es, this message translates to:
  /// **'Ya hay una cuenta con ese correo. Entra con el acceso que configuraste.'**
  String get emailAccountAlreadyInUse;

  /// No description provided for @emailAccountVerify.
  ///
  /// In es, this message translates to:
  /// **'Abre el enlace de verificación de tu correo. Luego vuelve aquí para continuar.'**
  String get emailAccountVerify;

  /// No description provided for @emailAccountVerifyContinue.
  ///
  /// In es, this message translates to:
  /// **'Ya confirmé mi correo'**
  String get emailAccountVerifyContinue;

  /// No description provided for @emailAccountResendVerification.
  ///
  /// In es, this message translates to:
  /// **'Reenviar verificación'**
  String get emailAccountResendVerification;

  /// No description provided for @emailAccountVerificationSent.
  ///
  /// In es, this message translates to:
  /// **'Si falta confirmar tu correo, recibirás otro enlace.'**
  String get emailAccountVerificationSent;

  /// No description provided for @emailAccountForgotPassword.
  ///
  /// In es, this message translates to:
  /// **'Olvidé mi contraseña'**
  String get emailAccountForgotPassword;

  /// No description provided for @emailAccountResetSent.
  ///
  /// In es, this message translates to:
  /// **'Si hay una cuenta asociada, recibirás un enlace para restablecer tu contraseña.'**
  String get emailAccountResetSent;

  /// No description provided for @emailAccountDeletePending.
  ///
  /// In es, this message translates to:
  /// **'Eliminar mi registro pendiente'**
  String get emailAccountDeletePending;

  /// No description provided for @emailAccountDeletePendingConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se eliminará tu registro pendiente de confirmar. Puedes volver a registrarte después.'**
  String get emailAccountDeletePendingConfirm;

  /// No description provided for @emailAccountPendingDeleted.
  ///
  /// In es, this message translates to:
  /// **'Se eliminó tu registro pendiente.'**
  String get emailAccountPendingDeleted;

  /// No description provided for @emailAccountCompleteProfile.
  ///
  /// In es, this message translates to:
  /// **'Completa tu cuenta individual'**
  String get emailAccountCompleteProfile;

  /// No description provided for @onboardingBackupPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña local de respaldo'**
  String get onboardingBackupPasswordLabel;

  /// No description provided for @onboardingBackupPasswordHelp.
  ///
  /// In es, this message translates to:
  /// **'Sirve para entrar con tu usuario de GymSAS y usar el portal de eliminación. Elige una distinta a la del correo.'**
  String get onboardingBackupPasswordHelp;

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
  /// **'Inicia sesión con las credenciales de tu gimnasio.'**
  String get loginSubtitle;

  /// No description provided for @loginSubtitleWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión con las credenciales de tu gimnasio o con Google.'**
  String get loginSubtitleWithGoogle;

  /// No description provided for @loginSubtitleWithEmail.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión con las credenciales de tu gimnasio o con tu correo.'**
  String get loginSubtitleWithEmail;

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

  /// No description provided for @errorTenantAccessExpired.
  ///
  /// In es, this message translates to:
  /// **'La suscripción de tu gimnasio venció. Contacta a tu gimnasio.'**
  String get errorTenantAccessExpired;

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

  /// No description provided for @createRoutineDurationRange.
  ///
  /// In es, this message translates to:
  /// **'Ingresa una duración de {minimum} a {maximum} semanas.'**
  String createRoutineDurationRange(int minimum, int maximum);

  /// No description provided for @createRoutineIncompleteDays.
  ///
  /// In es, this message translates to:
  /// **'Agrega al menos un ejercicio en {days}.'**
  String createRoutineIncompleteDays(Object days);

  /// No description provided for @createRoutineTooManyExercises.
  ///
  /// In es, this message translates to:
  /// **'{day} admite hasta {maximum} ejercicios. Quita los que sobren.'**
  String createRoutineTooManyExercises(String day, int maximum);

  /// No description provided for @createRoutineExerciseValueRange.
  ///
  /// In es, this message translates to:
  /// **'{day} · {exercise}. {field} debe estar entre 1 y {maximum}.'**
  String createRoutineExerciseValueRange(
    String day,
    String exercise,
    String field,
    int maximum,
  );

  /// No description provided for @createRoutineNumberRange.
  ///
  /// In es, this message translates to:
  /// **'De 1 a {maximum}'**
  String createRoutineNumberRange(int maximum);

  /// No description provided for @createRoutineFieldRequired.
  ///
  /// In es, this message translates to:
  /// **'Completa este campo.'**
  String get createRoutineFieldRequired;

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
  /// **'La rutina debe durar al menos {weeks} semanas y tener al menos un ejercicio por día de entrenamiento.'**
  String weeklyRoutineRules(Object weeks);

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
  /// **'Selecciona al menos un ejercicio para este día.'**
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

  /// No description provided for @trainingOptionalMethod.
  ///
  /// In es, this message translates to:
  /// **'Método de entrenamiento (opcional)'**
  String get trainingOptionalMethod;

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

  /// No description provided for @sessionElapsedValue.
  ///
  /// In es, this message translates to:
  /// **'{time} de sesión'**
  String sessionElapsedValue(String time);

  /// No description provided for @sessionSetsValue.
  ///
  /// In es, this message translates to:
  /// **'{completed} de {total} series'**
  String sessionSetsValue(int completed, int total);

  /// No description provided for @finishWorkoutShortAction.
  ///
  /// In es, this message translates to:
  /// **'Finalizar'**
  String get finishWorkoutShortAction;

  /// No description provided for @weightUnitShort.
  ///
  /// In es, this message translates to:
  /// **'kg'**
  String get weightUnitShort;

  /// No description provided for @repsUnitShort.
  ///
  /// In es, this message translates to:
  /// **'reps'**
  String get repsUnitShort;

  /// No description provided for @setLoadValue.
  ///
  /// In es, this message translates to:
  /// **'{weight} kg × {reps}'**
  String setLoadValue(String weight, int reps);

  /// No description provided for @finishSetAction.
  ///
  /// In es, this message translates to:
  /// **'Terminé la serie {number}'**
  String finishSetAction(int number);

  /// No description provided for @startSetAction.
  ///
  /// In es, this message translates to:
  /// **'Empezar serie {number}'**
  String startSetAction(int number);

  /// No description provided for @restUpcoming.
  ///
  /// In es, this message translates to:
  /// **'Al terminar empieza un descanso de {time}'**
  String restUpcoming(String time);

  /// No description provided for @restNextSet.
  ///
  /// In es, this message translates to:
  /// **'Sigue la serie {number}'**
  String restNextSet(int number);

  /// No description provided for @restGoToSet.
  ///
  /// In es, this message translates to:
  /// **'A la serie {number}'**
  String restGoToSet(int number);

  /// No description provided for @restEndedAgo.
  ///
  /// In es, this message translates to:
  /// **'El descanso terminó hace {time}'**
  String restEndedAgo(String time);

  /// No description provided for @restLessLabel.
  ///
  /// In es, this message translates to:
  /// **'−15 s'**
  String get restLessLabel;

  /// No description provided for @restMoreLabel.
  ///
  /// In es, this message translates to:
  /// **'+15 s'**
  String get restMoreLabel;

  /// No description provided for @restLessSemantics.
  ///
  /// In es, this message translates to:
  /// **'Quitar 15 segundos de descanso'**
  String get restLessSemantics;

  /// No description provided for @restMoreSemantics.
  ///
  /// In es, this message translates to:
  /// **'Añadir 15 segundos de descanso'**
  String get restMoreSemantics;

  /// No description provided for @skipRestShortLabel.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get skipRestShortLabel;

  /// No description provided for @restRemainingSemantics.
  ///
  /// In es, this message translates to:
  /// **'Quedan {time} de descanso'**
  String restRemainingSemantics(String time);

  /// No description provided for @restAlertMute.
  ///
  /// In es, this message translates to:
  /// **'Silenciar el aviso del descanso'**
  String get restAlertMute;

  /// No description provided for @restAlertUnmute.
  ///
  /// In es, this message translates to:
  /// **'Activar el aviso del descanso'**
  String get restAlertUnmute;

  /// No description provided for @restAlertTitle.
  ///
  /// In es, this message translates to:
  /// **'Se acabó el descanso'**
  String get restAlertTitle;

  /// No description provided for @restAlertBody.
  ///
  /// In es, this message translates to:
  /// **'Te toca la serie {number} de {exercise}'**
  String restAlertBody(int number, String exercise);

  /// No description provided for @restAlertDelayedMessage.
  ///
  /// In es, this message translates to:
  /// **'Con el teléfono bloqueado, el aviso puede llegar tarde.'**
  String get restAlertDelayedMessage;

  /// No description provided for @restAlertDelayedAction.
  ///
  /// In es, this message translates to:
  /// **'Permitir alarmas'**
  String get restAlertDelayedAction;

  /// No description provided for @restAlertBlockedMessage.
  ///
  /// In es, this message translates to:
  /// **'Con el teléfono bloqueado no recibirás el aviso. Activa las notificaciones.'**
  String get restAlertBlockedMessage;

  /// No description provided for @restAlertBlockedAction.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get restAlertBlockedAction;

  /// No description provided for @upcomingExercisesLabel.
  ///
  /// In es, this message translates to:
  /// **'Después'**
  String get upcomingExercisesLabel;

  /// No description provided for @finishedExercisesLabel.
  ///
  /// In es, this message translates to:
  /// **'Terminados'**
  String get finishedExercisesLabel;

  /// No description provided for @previousSetLabel.
  ///
  /// In es, this message translates to:
  /// **'Anterior: {value}'**
  String previousSetLabel(String value);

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

  /// No description provided for @exerciseImagePosition.
  ///
  /// In es, this message translates to:
  /// **'Imagen {position} de {total}'**
  String exerciseImagePosition(int position, int total);

  /// No description provided for @exerciseImagePrevious.
  ///
  /// In es, this message translates to:
  /// **'Imagen anterior'**
  String get exerciseImagePrevious;

  /// No description provided for @exerciseImageNext.
  ///
  /// In es, this message translates to:
  /// **'Imagen siguiente'**
  String get exerciseImageNext;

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

  /// No description provided for @personalPlansRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar compras'**
  String get personalPlansRestore;

  /// No description provided for @personalPlansSubscribe.
  ///
  /// In es, this message translates to:
  /// **'Suscribirme'**
  String get personalPlansSubscribe;

  /// No description provided for @personalPlansMonthlyPrice.
  ///
  /// In es, this message translates to:
  /// **'{price} al mes'**
  String personalPlansMonthlyPrice(String price);

  /// No description provided for @personalPlansAppleTerms.
  ///
  /// In es, this message translates to:
  /// **'Términos de uso de App Store'**
  String get personalPlansAppleTerms;

  /// No description provided for @personalPlansStoreSubmitted.
  ///
  /// In es, this message translates to:
  /// **'Consulta tu plan vigente para ver si se confirmó la compra.'**
  String get personalPlansStoreSubmitted;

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

  /// No description provided for @personalPlansWeeklyDays.
  ///
  /// In es, this message translates to:
  /// **'Hasta {count} días semanales por rutina'**
  String personalPlansWeeklyDays(int count);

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

  /// No description provided for @workoutWallpaperFull.
  ///
  /// In es, this message translates to:
  /// **'Completa'**
  String get workoutWallpaperFull;

  /// No description provided for @workoutWallpaperCompact.
  ///
  /// In es, this message translates to:
  /// **'Sin ejercicios'**
  String get workoutWallpaperCompact;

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

  /// No description provided for @seriesTargetsTitle.
  ///
  /// In es, this message translates to:
  /// **'Configurar series'**
  String get seriesTargetsTitle;

  /// No description provided for @seriesTargetsChainsHelp.
  ///
  /// In es, this message translates to:
  /// **'Indica la carga base y el peso total de las cadenas por separado.'**
  String get seriesTargetsChainsHelp;

  /// No description provided for @seriesTargetsWavesHelp.
  ///
  /// In es, this message translates to:
  /// **'Fija la carga y las repeticiones de cada serie. Usa Agregar onda para iniciar el siguiente grupo.'**
  String get seriesTargetsWavesHelp;

  /// No description provided for @seriesBaseWeightLabel.
  ///
  /// In es, this message translates to:
  /// **'Carga base'**
  String get seriesBaseWeightLabel;

  /// No description provided for @seriesChainWeightLabel.
  ///
  /// In es, this message translates to:
  /// **'Peso de cadenas'**
  String get seriesChainWeightLabel;

  /// No description provided for @seriesTargetInvalidLoad.
  ///
  /// In es, this message translates to:
  /// **'Ingresa de 0 a 10 000 kg.'**
  String get seriesTargetInvalidLoad;

  /// No description provided for @seriesTargetInvalidReps.
  ///
  /// In es, this message translates to:
  /// **'Ingresa de 1 a 1000.'**
  String get seriesTargetInvalidReps;

  /// No description provided for @seriesTargetAddSet.
  ///
  /// In es, this message translates to:
  /// **'Agregar serie'**
  String get seriesTargetAddSet;

  /// No description provided for @seriesTargetAddWave.
  ///
  /// In es, this message translates to:
  /// **'Agregar onda'**
  String get seriesTargetAddWave;

  /// No description provided for @seriesTargetRemoveSet.
  ///
  /// In es, this message translates to:
  /// **'Quitar última serie'**
  String get seriesTargetRemoveSet;

  /// No description provided for @seriesTargetApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar series'**
  String get seriesTargetApply;

  /// No description provided for @seriesTargetUseUniform.
  ///
  /// In es, this message translates to:
  /// **'Usar series iguales'**
  String get seriesTargetUseUniform;

  /// No description provided for @seriesTargetUse.
  ///
  /// In es, this message translates to:
  /// **'Usar objetivo'**
  String get seriesTargetUse;

  /// No description provided for @seriesWaveLabel.
  ///
  /// In es, this message translates to:
  /// **'Onda {number}'**
  String seriesWaveLabel(int number);

  /// No description provided for @seriesTargetsConfigured.
  ///
  /// In es, this message translates to:
  /// **'Editar {number} series'**
  String seriesTargetsConfigured(int number);

  /// No description provided for @seriesTargetReps.
  ///
  /// In es, this message translates to:
  /// **'Objetivo: {number} reps'**
  String seriesTargetReps(int number);

  /// No description provided for @seriesTargetLoad.
  ///
  /// In es, this message translates to:
  /// **'{weight} kg'**
  String seriesTargetLoad(String weight);

  /// No description provided for @seriesTargetChainLoad.
  ///
  /// In es, this message translates to:
  /// **'{weight} kg de cadenas'**
  String seriesTargetChainLoad(String weight);

  /// No description provided for @seriesFormulaTitle.
  ///
  /// In es, this message translates to:
  /// **'Cálculo automático'**
  String get seriesFormulaTitle;

  /// No description provided for @seriesFormulaHelp.
  ///
  /// In es, this message translates to:
  /// **'Completa los parámetros para calcular la pauta. Puedes ajustar los valores generados antes de guardar.'**
  String get seriesFormulaHelp;

  /// No description provided for @seriesFormulaInputInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un valor válido para este parámetro.'**
  String get seriesFormulaInputInvalid;

  /// No description provided for @seriesFormulaInvalidResult.
  ///
  /// In es, this message translates to:
  /// **'Ajusta los parámetros. Se permiten hasta 100 series, con pesos de 0 a 10 000 kg y de 1 a 1000 repeticiones.'**
  String get seriesFormulaInvalidResult;

  /// No description provided for @seriesFormulaLoadStep.
  ///
  /// In es, this message translates to:
  /// **'Cambio de peso por serie'**
  String get seriesFormulaLoadStep;

  /// No description provided for @seriesFormulaWaveStep.
  ///
  /// In es, this message translates to:
  /// **'Cambio de peso entre ondas'**
  String get seriesFormulaWaveStep;

  /// No description provided for @seriesFormulaChains.
  ///
  /// In es, this message translates to:
  /// **'Peso de cadenas por serie'**
  String get seriesFormulaChains;

  /// No description provided for @seriesFormulaDrop.
  ///
  /// In es, this message translates to:
  /// **'Reducción de peso por descarga'**
  String get seriesFormulaDrop;

  /// No description provided for @seriesFormulaFirstReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones iniciales'**
  String get seriesFormulaFirstReps;

  /// No description provided for @seriesFormulaRepStep.
  ///
  /// In es, this message translates to:
  /// **'Cambio de repeticiones por serie'**
  String get seriesFormulaRepStep;

  /// No description provided for @seriesFormulaRepDecrease.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones que se restan'**
  String get seriesFormulaRepDecrease;

  /// No description provided for @seriesFormulaWaveSize.
  ///
  /// In es, this message translates to:
  /// **'Series por onda'**
  String get seriesFormulaWaveSize;

  /// No description provided for @seriesFormulaWaves.
  ///
  /// In es, this message translates to:
  /// **'Número de ondas'**
  String get seriesFormulaWaves;

  /// No description provided for @seriesFormulaBlocks.
  ///
  /// In es, this message translates to:
  /// **'Número de bloques'**
  String get seriesFormulaBlocks;

  /// No description provided for @seriesFormulaBlockSize.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones por bloque'**
  String get seriesFormulaBlockSize;

  /// No description provided for @seriesFormulaDropBlockReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones por descarga'**
  String get seriesFormulaDropBlockReps;

  /// No description provided for @seriesAscendingTitle.
  ///
  /// In es, this message translates to:
  /// **'Configurar carga ascendente'**
  String get seriesAscendingTitle;

  /// No description provided for @seriesWavesTitle.
  ///
  /// In es, this message translates to:
  /// **'Configurar ondas'**
  String get seriesWavesTitle;

  /// No description provided for @seriesChainsTitle.
  ///
  /// In es, this message translates to:
  /// **'Configurar carga con cadenas'**
  String get seriesChainsTitle;

  /// No description provided for @seriesLadderTitle.
  ///
  /// In es, this message translates to:
  /// **'Configurar escalera'**
  String get seriesLadderTitle;

  /// No description provided for @seriesPyramidTitle.
  ///
  /// In es, this message translates to:
  /// **'Configurar pirámide de carga fija'**
  String get seriesPyramidTitle;

  /// No description provided for @seriesTargetCount.
  ///
  /// In es, this message translates to:
  /// **'{count} series pautadas'**
  String seriesTargetCount(int count);

  /// No description provided for @seriesAscendingHint.
  ///
  /// In es, this message translates to:
  /// **'Indica el peso inicial y el incremento. La carga pautada se calcula al escribir y puedes ajustar cada serie.'**
  String get seriesAscendingHint;

  /// No description provided for @seriesAscendingManualHint.
  ///
  /// In es, this message translates to:
  /// **'Indica la carga de cada serie. Cada peso debe superar al anterior.'**
  String get seriesAscendingManualHint;

  /// No description provided for @seriesAscendingInitial.
  ///
  /// In es, this message translates to:
  /// **'Peso inicial'**
  String get seriesAscendingInitial;

  /// No description provided for @seriesAscendingIncrement.
  ///
  /// In es, this message translates to:
  /// **'Incremento por serie'**
  String get seriesAscendingIncrement;

  /// No description provided for @seriesPrescribedLoad.
  ///
  /// In es, this message translates to:
  /// **'Carga pautada'**
  String get seriesPrescribedLoad;

  /// No description provided for @seriesAscendingLoadRequired.
  ///
  /// In es, this message translates to:
  /// **'Indica la carga.'**
  String get seriesAscendingLoadRequired;

  /// No description provided for @seriesAscendingOrderError.
  ///
  /// In es, this message translates to:
  /// **'Supera la carga anterior.'**
  String get seriesAscendingOrderError;

  /// No description provided for @seriesAscendingIncrementError.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un incremento mayor a 0.'**
  String get seriesAscendingIncrementError;

  /// No description provided for @seriesAscendingOverflowError.
  ///
  /// In es, this message translates to:
  /// **'La última serie supera los 10 000 kg.'**
  String get seriesAscendingOverflowError;

  /// No description provided for @seriesLadderHint.
  ///
  /// In es, this message translates to:
  /// **'Usa una sola carga y pauta los escalones de repeticiones.'**
  String get seriesLadderHint;

  /// No description provided for @seriesPyramidHint.
  ///
  /// In es, this message translates to:
  /// **'Mantén una sola carga y pauta las repeticiones de cada serie de la pirámide.'**
  String get seriesPyramidHint;

  /// No description provided for @methodSettingsConfigure.
  ///
  /// In es, this message translates to:
  /// **'Configurar pauta'**
  String get methodSettingsConfigure;

  /// No description provided for @methodSettingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Pauta de {method}'**
  String methodSettingsTitle(String method);

  /// No description provided for @methodSettingsApplied.
  ///
  /// In es, this message translates to:
  /// **'Pauta del método'**
  String get methodSettingsApplied;

  /// No description provided for @methodSettingMinutesUnit.
  ///
  /// In es, this message translates to:
  /// **'min'**
  String get methodSettingMinutesUnit;

  /// No description provided for @methodSettingSecondsUnit.
  ///
  /// In es, this message translates to:
  /// **'s'**
  String get methodSettingSecondsUnit;

  /// No description provided for @methodSettingListHelp.
  ///
  /// In es, this message translates to:
  /// **'Separa los valores con punto y coma.'**
  String get methodSettingListHelp;

  /// No description provided for @methodSettingLineHelp.
  ///
  /// In es, this message translates to:
  /// **'Escribe un paso por línea.'**
  String get methodSettingLineHelp;

  /// No description provided for @methodSettingExerciseRequired.
  ///
  /// In es, this message translates to:
  /// **'Elige un ejercicio distinto del mismo día.'**
  String get methodSettingExerciseRequired;

  /// No description provided for @methodSettingNumberRange.
  ///
  /// In es, this message translates to:
  /// **'Rango de {min} a {max}'**
  String methodSettingNumberRange(int min, int max);

  /// No description provided for @methodSettingInvalidText.
  ///
  /// In es, this message translates to:
  /// **'Usa hasta 20 pasos de 180 caracteres cada uno.'**
  String get methodSettingInvalidText;

  /// No description provided for @methodSettingSingleText.
  ///
  /// In es, this message translates to:
  /// **'Usa hasta 180 caracteres.'**
  String get methodSettingSingleText;

  /// No description provided for @methodSettingListLimit.
  ///
  /// In es, this message translates to:
  /// **'Usa hasta 20 valores.'**
  String get methodSettingListLimit;

  /// No description provided for @methodSettingPairs.
  ///
  /// In es, this message translates to:
  /// **'Indica una carga y las repeticiones para cada descarga.'**
  String get methodSettingPairs;

  /// No description provided for @methodSettingZones.
  ///
  /// In es, this message translates to:
  /// **'Indica las repeticiones para cada zona.'**
  String get methodSettingZones;

  /// No description provided for @methodSettingHundred.
  ///
  /// In es, this message translates to:
  /// **'Si divides la serie, los bloques deben sumar 100 repeticiones.'**
  String get methodSettingHundred;

  /// No description provided for @methodSettingReferenceSet.
  ///
  /// In es, this message translates to:
  /// **'Serie de referencia'**
  String get methodSettingReferenceSet;

  /// No description provided for @methodSettingBlockReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones por bloque'**
  String get methodSettingBlockReps;

  /// No description provided for @methodSettingIntraRest.
  ///
  /// In es, this message translates to:
  /// **'Pausa entre bloques'**
  String get methodSettingIntraRest;

  /// No description provided for @methodSettingPrimerReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones de activación'**
  String get methodSettingPrimerReps;

  /// No description provided for @methodSettingPrimerWeight.
  ///
  /// In es, this message translates to:
  /// **'Carga de activación'**
  String get methodSettingPrimerWeight;

  /// No description provided for @methodSettingTransitionRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso antes del bloque principal'**
  String get methodSettingTransitionRest;

  /// No description provided for @methodSettingAssistedReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones asistidas'**
  String get methodSettingAssistedReps;

  /// No description provided for @methodSettingAssistanceCue.
  ///
  /// In es, this message translates to:
  /// **'Indicaciones para el apoyo'**
  String get methodSettingAssistanceCue;

  /// No description provided for @methodSettingLoweringSeconds.
  ///
  /// In es, this message translates to:
  /// **'Bajada'**
  String get methodSettingLoweringSeconds;

  /// No description provided for @methodSettingLiftingSeconds.
  ///
  /// In es, this message translates to:
  /// **'Subida'**
  String get methodSettingLiftingSeconds;

  /// No description provided for @methodSettingBottomPause.
  ///
  /// In es, this message translates to:
  /// **'Pausa abajo'**
  String get methodSettingBottomPause;

  /// No description provided for @methodSettingTopPause.
  ///
  /// In es, this message translates to:
  /// **'Pausa arriba'**
  String get methodSettingTopPause;

  /// No description provided for @methodSettingHoldSeconds.
  ///
  /// In es, this message translates to:
  /// **'Duración de la isometría'**
  String get methodSettingHoldSeconds;

  /// No description provided for @methodSettingHoldPosition.
  ///
  /// In es, this message translates to:
  /// **'Posición de la isometría'**
  String get methodSettingHoldPosition;

  /// No description provided for @methodSettingPartialReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones parciales'**
  String get methodSettingPartialReps;

  /// No description provided for @methodSettingMovementRange.
  ///
  /// In es, this message translates to:
  /// **'Tramo del recorrido'**
  String get methodSettingMovementRange;

  /// No description provided for @methodSettingDropWeight.
  ///
  /// In es, this message translates to:
  /// **'Carga en la descarga'**
  String get methodSettingDropWeight;

  /// No description provided for @methodSettingDropReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones de la descarga'**
  String get methodSettingDropReps;

  /// No description provided for @methodSettingDropLoads.
  ///
  /// In es, this message translates to:
  /// **'Cargas de descarga en orden'**
  String get methodSettingDropLoads;

  /// No description provided for @methodSettingDropBlocks.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones de cada descarga'**
  String get methodSettingDropBlocks;

  /// No description provided for @methodSettingZoneOrder.
  ///
  /// In es, this message translates to:
  /// **'Zonas en orden'**
  String get methodSettingZoneOrder;

  /// No description provided for @methodSettingNextExercise.
  ///
  /// In es, this message translates to:
  /// **'Segundo ejercicio'**
  String get methodSettingNextExercise;

  /// No description provided for @methodSettingThirdExercise.
  ///
  /// In es, this message translates to:
  /// **'Tercer ejercicio'**
  String get methodSettingThirdExercise;

  /// No description provided for @methodSettingRounds.
  ///
  /// In es, this message translates to:
  /// **'Rondas'**
  String get methodSettingRounds;

  /// No description provided for @methodSettingAlternateRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso entre ejercicios'**
  String get methodSettingAlternateRest;

  /// No description provided for @methodSettingEasierVariation.
  ///
  /// In es, this message translates to:
  /// **'Variante para continuar'**
  String get methodSettingEasierVariation;

  /// No description provided for @methodSettingVariationReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones de la variante'**
  String get methodSettingVariationReps;

  /// No description provided for @methodSettingBandSetup.
  ///
  /// In es, this message translates to:
  /// **'Banda y punto de anclaje'**
  String get methodSettingBandSetup;

  /// No description provided for @methodSettingChainSetup.
  ///
  /// In es, this message translates to:
  /// **'Montaje de las cadenas'**
  String get methodSettingChainSetup;

  /// No description provided for @methodSettingPumpTarget.
  ///
  /// In es, this message translates to:
  /// **'Bombeo objetivo (1 a 10)'**
  String get methodSettingPumpTarget;

  /// No description provided for @methodSettingStopCue.
  ///
  /// In es, this message translates to:
  /// **'Criterio para terminar'**
  String get methodSettingStopCue;

  /// No description provided for @methodSettingMinimumReps.
  ///
  /// In es, this message translates to:
  /// **'Mínimo de repeticiones para continuar'**
  String get methodSettingMinimumReps;

  /// No description provided for @methodSettingRir.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones en reserva (RIR)'**
  String get methodSettingRir;

  /// No description provided for @methodSettingSupervisedProtocol.
  ///
  /// In es, this message translates to:
  /// **'Pauta del profesional responsable'**
  String get methodSettingSupervisedProtocol;

  /// No description provided for @methodSettingWorkSeconds.
  ///
  /// In es, this message translates to:
  /// **'Duración del bloque'**
  String get methodSettingWorkSeconds;

  /// No description provided for @methodSettingTotalSeconds.
  ///
  /// In es, this message translates to:
  /// **'Tiempo total disponible'**
  String get methodSettingTotalSeconds;

  /// No description provided for @methodSettingTotalMinutes.
  ///
  /// In es, this message translates to:
  /// **'Número de minutos'**
  String get methodSettingTotalMinutes;

  /// No description provided for @methodSettingPhaseOrder.
  ///
  /// In es, this message translates to:
  /// **'Fases en orden'**
  String get methodSettingPhaseOrder;

  /// No description provided for @methodSettingLengthenedExercise.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio en posición alargada'**
  String get methodSettingLengthenedExercise;

  /// No description provided for @methodSettingShortenedExercise.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio en posición acortada'**
  String get methodSettingShortenedExercise;

  /// No description provided for @methodSettingAccumulatedReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones acumuladas objetivo'**
  String get methodSettingAccumulatedReps;

  /// No description provided for @methodSettingLowerStop.
  ///
  /// In es, this message translates to:
  /// **'Tope inferior'**
  String get methodSettingLowerStop;

  /// No description provided for @methodSettingUpperStop.
  ///
  /// In es, this message translates to:
  /// **'Tope superior'**
  String get methodSettingUpperStop;

  /// No description provided for @seriesPumpTitle.
  ///
  /// In es, this message translates to:
  /// **'Configurar bombeo muscular'**
  String get seriesPumpTitle;

  /// No description provided for @seriesPumpHint.
  ///
  /// In es, this message translates to:
  /// **'Define el nivel de bombeo esperado, el criterio para terminar y las cargas por serie.'**
  String get seriesPumpHint;

  /// No description provided for @seriesPumpGoalValue.
  ///
  /// In es, this message translates to:
  /// **'Bombeo objetivo {level}/10'**
  String seriesPumpGoalValue(String level);

  /// No description provided for @seriesPumpScaleHint.
  ///
  /// In es, this message translates to:
  /// **'1 es leve y 10 es muy intenso.'**
  String get seriesPumpScaleHint;

  /// No description provided for @seriesPumpInvalid.
  ///
  /// In es, this message translates to:
  /// **'Elige un nivel entre 1 y 10.'**
  String get seriesPumpInvalid;

  /// No description provided for @productsTitle.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get productsTitle;

  /// No description provided for @productsActionDescription.
  ///
  /// In es, this message translates to:
  /// **'Mira lo que vende {brandName}'**
  String productsActionDescription(String brandName);

  /// No description provided for @productsSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get productsSearchHint;

  /// No description provided for @productsFilters.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get productsFilters;

  /// No description provided for @productsAll.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get productsAll;

  /// No description provided for @productsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 producto} other{{count} productos}}'**
  String productsCount(int count);

  /// No description provided for @productsCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get productsCategory;

  /// No description provided for @productsType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get productsType;

  /// No description provided for @productsMaxPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio máximo'**
  String get productsMaxPrice;

  /// No description provided for @productsNoLimit.
  ///
  /// In es, this message translates to:
  /// **'Sin límite'**
  String get productsNoLimit;

  /// No description provided for @productsUpTo.
  ///
  /// In es, this message translates to:
  /// **'Hasta {price}'**
  String productsUpTo(String price);

  /// No description provided for @productsSort.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get productsSort;

  /// No description provided for @productsSortRecent.
  ///
  /// In es, this message translates to:
  /// **'Recientes'**
  String get productsSortRecent;

  /// No description provided for @productsSortLowest.
  ///
  /// In es, this message translates to:
  /// **'Menor precio'**
  String get productsSortLowest;

  /// No description provided for @productsSortHighest.
  ///
  /// In es, this message translates to:
  /// **'Mayor precio'**
  String get productsSortHighest;

  /// No description provided for @productsClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get productsClear;

  /// No description provided for @productsShow.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin resultados} one{Ver 1 producto} other{Ver {count} productos}}'**
  String productsShow(int count);

  /// No description provided for @productsShowAny.
  ///
  /// In es, this message translates to:
  /// **'Ver productos'**
  String get productsShowAny;

  /// No description provided for @productsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Ningún producto coincide'**
  String get productsEmptyTitle;

  /// No description provided for @productsEmptyDescription.
  ///
  /// In es, this message translates to:
  /// **'Prueba con otra palabra o quita los filtros.'**
  String get productsEmptyDescription;

  /// No description provided for @productsRemoveFilters.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtros'**
  String get productsRemoveFilters;

  /// No description provided for @productsRemoveFilter.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtro: {filter}'**
  String productsRemoveFilter(String filter);

  /// No description provided for @productsAskAtDesk.
  ///
  /// In es, this message translates to:
  /// **'Pregunta por él en la recepción de {brandName}.'**
  String productsAskAtDesk(String brandName);

  /// No description provided for @productsLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los productos. Revisa tu conexión.'**
  String get productsLoadError;

  /// No description provided for @productsRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get productsRetry;

  /// No description provided for @bodyFoldValue.
  ///
  /// In es, this message translates to:
  /// **'{site} · {value} mm'**
  String bodyFoldValue(String site, String value);

  /// No description provided for @bodyRecordSummary.
  ///
  /// In es, this message translates to:
  /// **'{weight} kg · {estimate}'**
  String bodyRecordSummary(String weight, String estimate);

  /// No description provided for @productPriceMxn.
  ///
  /// In es, this message translates to:
  /// **'{price} MXN'**
  String productPriceMxn(String price);

  /// No description provided for @bodyWeightValue.
  ///
  /// In es, this message translates to:
  /// **'{weight} kg'**
  String bodyWeightValue(String weight);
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
