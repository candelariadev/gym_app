import AVFoundation
import AudioToolbox
import Flutter
import UIKit
import UserNotifications

/// Aviso del fin del descanso. Con la app a la vista suena desde aquí; al pasar
/// a segundo plano se programa una notificación local.
final class RestAlert {
  private struct Pending {
    let endsAt: Date
    let title: String
    let body: String
  }

  private static let identifier = "gymsas-rest-finished"
  private let notifications = UNUserNotificationCenter.current()
  private var pending: Pending?
  private var inBackground = false
  private var player: AVAudioPlayer?
  private var releaseSession: DispatchWorkItem?

  init(messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "gymsas/rest_alert", binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in
        guard let self else { return result(nil) }
        self.handle(call, result)
      }
    let center = NotificationCenter.default
    center.addObserver(
      self, selector: #selector(didEnterBackground),
      name: UIApplication.didEnterBackgroundNotification, object: nil)
    center.addObserver(
      self, selector: #selector(willEnterForeground),
      name: UIApplication.willEnterForegroundNotification, object: nil)
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "schedule":
      guard let arguments = call.arguments as? [String: Any],
        let endsAt = arguments["endsAt"] as? NSNumber
      else {
        return result(FlutterError(code: "invalid_time", message: "endsAt is required", details: nil))
      }
      pending = Pending(
        endsAt: Date(timeIntervalSince1970: endsAt.doubleValue / 1000),
        title: arguments["title"] as? String ?? "",
        body: arguments["body"] as? String ?? "")
      if inBackground { addNotification() }
      notifications.getNotificationSettings { settings in
        let allowed = [.authorized, .provisional, .ephemeral].contains(settings.authorizationStatus)
        DispatchQueue.main.async { result(allowed ? "exact" : "blocked") }
      }
    case "cancel":
      pending = nil
      clear()
      result(nil)
    case "tick":
      play("rest_tick")
      result(nil)
    case "play":
      play("rest_finished")
      vibrate()
      result(nil)
    case "openSettings":
      if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  @objc private func didEnterBackground() {
    inBackground = true
    addNotification()
  }

  @objc private func willEnterForeground() {
    inBackground = false
    clear()
  }

  private func addNotification() {
    guard let pending, pending.endsAt.timeIntervalSinceNow > 0 else { return }
    let content = UNMutableNotificationContent()
    content.title = pending.title
    content.body = pending.body
    content.sound = UNNotificationSound(named: UNNotificationSoundName("rest_finished.wav"))
    let trigger = UNTimeIntervalNotificationTrigger(
      timeInterval: pending.endsAt.timeIntervalSinceNow, repeats: false)
    // Margen para que el sistema reciba la petición antes de suspender la app.
    var task = UIBackgroundTaskIdentifier.invalid
    let finish = {
      guard task != .invalid else { return }
      UIApplication.shared.endBackgroundTask(task)
      task = .invalid
    }
    task = UIApplication.shared.beginBackgroundTask(expirationHandler: finish)
    notifications.add(
      UNNotificationRequest(identifier: Self.identifier, content: content, trigger: trigger)
    ) { _ in DispatchQueue.main.async(execute: finish) }
  }

  private func clear() {
    notifications.removePendingNotificationRequests(withIdentifiers: [Self.identifier])
    notifications.removeDeliveredNotifications(withIdentifiers: [Self.identifier])
  }

  /// `.playback` suena aunque el teléfono esté en silencio, y `.duckOthers` baja
  /// la música mientras dura el aviso en vez de detenerla.
  private func play(_ sound: String) {
    guard let url = Bundle.main.url(forResource: sound, withExtension: "wav") else { return }
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(.playback, options: [.duckOthers])
      try session.setActive(true)
      let next = try AVAudioPlayer(contentsOf: url)
      player = next
      next.play()
      releaseSession?.cancel()
      let release = DispatchWorkItem { [weak self] in
        self?.player = nil
        try? session.setActive(false, options: .notifyOthersOnDeactivation)
      }
      releaseSession = release
      DispatchQueue.main.asyncAfter(deadline: .now() + next.duration + 0.2, execute: release)
    } catch {
      NSLog("[gymsas.rest] sound_failed \(error.localizedDescription)")
    }
  }

  private func vibrate() {
    for delay in [0, 0.5, 1.0] {
      DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
      }
    }
  }
}
