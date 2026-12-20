import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate,
  UIDocumentPickerDelegate
{
  private var playthroughExport: FlutterResult?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PlaythroughExport")
    else { return }
    let channel = FlutterMethodChannel(
      name: "tarot/playthrough_export",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "save" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let self, let path = call.arguments as? String else {
        result(FlutterError(code: "export_unavailable", message: nil, details: nil))
        return
      }
      self.savePlaythroughs(path: path, result: result)
    }
  }

  private func savePlaythroughs(path: String, result: @escaping FlutterResult) {
    let sceneWindow = UIApplication.shared.connectedScenes
      .compactMap { ($0 as? UIWindowScene)?.keyWindow }
      .first(where: { $0.windowScene?.activationState == .foregroundActive })
    var presenter = (sceneWindow ?? window)?.rootViewController
    while let next = presenter?.presentedViewController { presenter = next }
    guard playthroughExport == nil, let presenter,
      FileManager.default.fileExists(atPath: path)
    else {
      result(FlutterError(code: "export_unavailable", message: nil, details: nil))
      return
    }
    let picker = UIDocumentPickerViewController(
      forExporting: [URL(fileURLWithPath: path)],
      asCopy: true
    )
    playthroughExport = result
    picker.delegate = self
    presenter.present(picker, animated: true)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    finishPlaythroughExport(saved: !urls.isEmpty)
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    finishPlaythroughExport(saved: false)
  }

  private func finishPlaythroughExport(saved: Bool) {
    let result = playthroughExport
    playthroughExport = nil
    result?(saved)
  }
}
