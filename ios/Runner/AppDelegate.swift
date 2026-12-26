import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    GeneratedPluginRegistrant.register(with: self)
    if let registrar = self.registrar(forPlugin: "StudyCafeLiveActivity") {
      LiveActivityChannel.register(with: registrar)
    }
    // The timer does not survive a restart, so neither does its countdown.
    if #available(iOS 16.2, *) { LiveActivityChannel.stopAll() }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
