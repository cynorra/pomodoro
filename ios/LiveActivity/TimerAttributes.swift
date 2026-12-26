import ActivityKit
import Foundation

/// Shared by the app (starts it) and the widget extension (draws it).
@available(iOS 16.2, *)
struct TimerAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    var title: String
    var startedAt: Date
    var endsAt: Date
  }
}
