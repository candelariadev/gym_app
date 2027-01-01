import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var restAlert: RestAlert?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    FlutterMethodChannel(
      name: "gymsas/push_notifications", binaryMessenger: engineBridge.applicationRegistrar.messenger()
    ).setMethodCallHandler { call, result in
      guard call.method == "clear" else {
        result(FlutterMethodNotImplemented)
        return
      }
      LogoutNotifications.clear { result(nil) }
    }
    WorkoutWallpaperExport.register(messenger: engineBridge.applicationRegistrar.messenger())
    restAlert = RestAlert(messenger: engineBridge.applicationRegistrar.messenger())
  }
}

enum LogoutNotifications {
  static func clear(completion: @escaping () -> Void) {
    let notifications = UNUserNotificationCenter.current()
    notifications.removeAllPendingNotificationRequests()
    notifications.removeAllDeliveredNotifications()
    if #available(iOS 16.0, *) {
      notifications.setBadgeCount(0) { _ in DispatchQueue.main.async { completion() } }
    } else {
      UIApplication.shared.applicationIconBadgeNumber = 0
      completion()
    }
  }
}
