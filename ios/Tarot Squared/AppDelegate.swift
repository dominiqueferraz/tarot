import CoreHaptics
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate,
  UIDocumentPickerDelegate
{
  private var hapticEngine: CHHapticEngine?
  private var playthroughExport: FlutterResult?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "GameHaptics") {
      let haptics = FlutterMethodChannel(
        name: "tarot/haptics", binaryMessenger: registrar.messenger()
      )
      haptics.setMethodCallHandler { [weak self] call, result in
        guard call.method == "impact", let cue = call.arguments as? String else {
          result(FlutterMethodNotImplemented)
          return
        }
        result(self?.playImpact(cue) ?? false)
      }
    }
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

  private func playImpact(_ cue: String) -> Bool {
    let intensity: Float
    let sharpness: Float
    switch cue {
    case "move": (intensity, sharpness) = (0.75, 0.55)
    case "soft": (intensity, sharpness) = (0.6, 0.45)
    case "shape": (intensity, sharpness) = (0.8, 0.65)
    case "medium": (intensity, sharpness) = (0.8, 0.75)
    case "heavy": (intensity, sharpness) = (1, 0.35)
    default: return false
    }
    guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return false }
    do {
      let engine: CHHapticEngine
      if let existing = hapticEngine {
        engine = existing
      } else {
        engine = try CHHapticEngine()
        engine.playsHapticsOnly = true
        engine.isAutoShutdownEnabled = true
        hapticEngine = engine
      }
      let impact = CHHapticEvent(
        eventType: .hapticTransient,
        parameters: [
          CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
          CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness),
        ],
        relativeTime: 0
      )
      let pattern = try CHHapticPattern(events: [impact], parameters: [])
      try engine.start()
      let player = try engine.makePlayer(with: pattern)
      try player.start(atTime: CHHapticTimeImmediate)
      return true
    } catch {
      hapticEngine = nil
      return false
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
