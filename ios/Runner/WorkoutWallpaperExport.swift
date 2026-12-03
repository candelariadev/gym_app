import Flutter
import Photos
import UIKit

enum WorkoutWallpaperExport {
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "gymsas/workout_wallpaper", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "share" || call.method == "save" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let arguments = call.arguments as? [String: Any],
        let png = arguments["png"] as? FlutterStandardTypedData, !png.data.isEmpty
      else {
        result(FlutterError(code: "invalid_image", message: "PNG data is required", details: nil))
        return
      }
      let filename = "gymzas-entrenamiento-\(Int(Date().timeIntervalSince1970 * 1000)).png"
      if call.method == "save" {
        save(png.data, filename: filename, result: result)
      } else {
        share(png.data, filename: filename, result: result)
      }
    }
  }

  private static func share(_ data: Data, filename: String, result: @escaping FlutterResult) {
    let foreground = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
      .first { $0.activationState == .foregroundActive }
    guard var presenter = foreground?.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
      result(exportError)
      return
    }
    while let presented = presenter.presentedViewController { presenter = presented }

    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let file = folder.appendingPathComponent(filename)
    do {
      try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      try data.write(to: file, options: .atomic)
    } catch {
      try? FileManager.default.removeItem(at: folder)
      result(exportError)
      return
    }

    let sheet = UIActivityViewController(activityItems: [file], applicationActivities: nil)
    sheet.popoverPresentationController?.sourceView = presenter.view
    sheet.popoverPresentationController?.sourceRect = CGRect(
      x: presenter.view.bounds.midX, y: presenter.view.bounds.maxY - 50, width: 1, height: 1
    )
    sheet.completionWithItemsHandler = { _, completed, _, error in
      try? FileManager.default.removeItem(at: folder)
      if error == nil { result(completed) } else { result(exportError) }
    }
    presenter.present(sheet, animated: true)
  }

  private static func save(_ data: Data, filename: String, result: @escaping FlutterResult) {
    PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
      guard status == .authorized || status == .limited else {
        DispatchQueue.main.async { result(exportError) }
        return
      }
      PHPhotoLibrary.shared().performChanges {
        let asset = PHAssetCreationRequest.forAsset()
        let options = PHAssetResourceCreationOptions()
        options.originalFilename = filename
        asset.addResource(with: .photo, data: data, options: options)
      } completionHandler: { success, _ in
        DispatchQueue.main.async {
          if success { result(true) } else { result(exportError) }
        }
      }
    }
  }

  private static var exportError: FlutterError {
    FlutterError(code: "export_failed", message: "Could not export the workout image", details: nil)
  }
}
