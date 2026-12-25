import AVFAudio
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "YfmpSound") {
      SoundKeeper.start(registrar.messenger())
    }
  }
}

/// Two players take turns in a crossfade. When the one that has finished closes, libmpv switches the sound of the whole app
/// off, and the song that has just begun falls silent. While something plays, that request is ignored.
enum SoundKeeper {
  static var playing = false
  private static var ready = false
  private static var work = UIBackgroundTaskIdentifier.invalid

  /// An app without a sound is put to sleep. For a short video or a call that is not taken yfmp stays awake, as long as the iPhone
  /// allows, so that it notices the end. After a longer one the iPhone wakes it.
  private static func wait(_ on: Bool) {
    UIApplication.shared.endBackgroundTask(work)
    work = .invalid
    guard on else { return }
    work = UIApplication.shared.beginBackgroundTask {
      UIApplication.shared.endBackgroundTask(work)
      work = .invalid
    }
  }

  static func start(_ messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "yfmp/sound", binaryMessenger: messenger).setMethodCallHandler { call, result in
      guard let on = call.arguments as? Bool else { return result(FlutterMethodNotImplemented) }
      switch call.method {
      case "playing": playing = on
      case "waiting": wait(on)
      default: return result(FlutterMethodNotImplemented)
      }
      result(nil)
    }
    guard !ready else { return }
    ready = true
    if let theirs = class_getInstanceMethod(AVAudioSession.self, NSSelectorFromString("setActive:withOptions:error:")),
      let ours = class_getInstanceMethod(AVAudioSession.self, NSSelectorFromString("yfmpSetActive:withOptions:error:"))
    {
      method_exchangeImplementations(theirs, ours)
    }
  }
}

extension AVAudioSession {
  /// After the exchange this name calls Apple's own one.
  @objc(yfmpSetActive:withOptions:error:)
  func yfmpSetActive(_ active: Bool, options: AVAudioSession.SetActiveOptions) throws {
    if !active && SoundKeeper.playing { return }
    try yfmpSetActive(active, options: options)
  }
}
