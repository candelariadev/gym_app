/// Texto localizado del aviso que se muestra fuera de la app.
class RestAlertCopy {
  const RestAlertCopy({required this.title, required this.body});

  final String title;
  final String body;
}

/// Lo que el sistema permite hacer con el aviso cuando la app no está a la
/// vista.
enum RestAlertDelivery {
  /// Llegará al terminar el descanso.
  exact,

  /// Puede retrasarse: falta el permiso de alarmas exactas (Android).
  delayed,

  /// No se mostrará: las notificaciones están desactivadas.
  blocked,
}

/// Avisa del fin del descanso con la app abierta, en segundo plano o con el
/// teléfono bloqueado.
abstract interface class RestAlert {
  /// Prepara el aviso del sistema para cuando la app deje de estar a la vista.
  Future<RestAlertDelivery> schedule(DateTime endsAt, RestAlertCopy copy);

  /// Retira el aviso pendiente y el que ya se haya mostrado.
  Future<void> cancel();

  /// Marca con un toque corto los últimos segundos.
  Future<void> countdown();

  /// Suena y vibra si la app está a la vista. [late] es el tiempo transcurrido
  /// desde el final previsto.
  Future<void> restFinished(Duration late);

  /// Abre el ajuste del sistema que corrige [delivery].
  Future<void> openSettings(RestAlertDelivery delivery);

  Future<bool> isEnabled();
  Future<void> setEnabled(bool enabled);
}
