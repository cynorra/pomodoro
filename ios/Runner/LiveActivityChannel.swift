import ActivityKit
import Flutter
import Foundation

/// "start" shows the running session on the lock screen, "stop" removes it.
enum LiveActivityChannel {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "study_cafe/live_activity", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard #available(iOS 16.2, *) else { return result(nil) }
      let args = call.arguments as? [String: Any]
      switch call.method {
      case "start":
        guard let title = args?["title"] as? String,
          let endsAtMs = args?["endsAt"] as? Double
        else { return result(nil) }
        start(title: title, endsAt: Date(timeIntervalSince1970: endsAtMs / 1000))
      case "stop":
        stopAll()
      default:
        return result(FlutterMethodNotImplemented)
      }
      result(nil)
    }
  }

  @available(iOS 16.2, *)
  static func start(title: String, endsAt: Date) {
    // Listed before the request, so the new one is never among those ended.
    stopAll()
    let now = Date()
    guard endsAt > now, ActivityAuthorizationInfo().areActivitiesEnabled else { return }
    let state = TimerAttributes.ContentState(title: title, startedAt: now, endsAt: endsAt)
    _ = try? Activity.request(
      attributes: TimerAttributes(),
      content: ActivityContent(state: state, staleDate: endsAt))
  }

  @available(iOS 16.2, *)
  static func stopAll() {
    let running = Activity<TimerAttributes>.activities
    Task {
      for activity in running {
        await activity.end(nil, dismissalPolicy: .immediate)
      }
    }
  }
}
