enum PushPermission { unsupported, notDetermined, denied, allowed }

class PushRoutineReference {
  const PushRoutineReference({
    required this.routineId,
    required this.notificationId,
  });
  final String routineId, notificationId;
}

class PushForegroundMessage {
  const PushForegroundMessage({
    required this.notificationId,
    required this.type,
    this.title,
    this.body,
    this.platformMessageId,
  });

  final String notificationId, type;
  final String? title, body;
  final String? platformMessageId;
}

abstract interface class PushDevice {
  bool get supported;
  Stream<String> get tokenChanges;
  Stream<PushRoutineReference> get opened;
  Stream<PushForegroundMessage> get foreground;
  Future<void> presentForeground(PushForegroundMessage message);
  Future<PushPermission> permission();
  Future<PushPermission> requestPermission();
  Future<String?> token();
  Future<void> deleteToken();
  Future<PushRoutineReference?> initialMessage();
}
