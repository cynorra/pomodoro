import ActivityKit
import SwiftUI
import WidgetKit

private let amber = Color(red: 0.83, green: 0.69, blue: 0.22)

/// The system counts down by itself, so this stays right with the app closed.
/// It only shows the time; pausing happens in the app.
@available(iOS 16.2, *)
private struct Countdown: View {
  let context: ActivityViewContext<TimerAttributes>

  var body: some View {
    if context.isStale {
      Image(systemName: "checkmark.circle.fill").foregroundColor(amber)
    } else {
      Text(timerInterval: context.state.startedAt...context.state.endsAt, countsDown: true)
        .monospacedDigit()
        .multilineTextAlignment(.trailing)
        .foregroundColor(amber)
    }
  }
}

@available(iOS 16.2, *)
struct TimerLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: TimerAttributes.self) { context in
      HStack(spacing: 12) {
        Image(systemName: "cup.and.saucer.fill").foregroundColor(amber)
        VStack(alignment: .leading, spacing: 2) {
          Text("Study Cafe").font(.caption).foregroundColor(.secondary)
          Text(context.state.title).font(.headline).foregroundColor(.white)
        }
        Spacer()
        Countdown(context: context)
          .font(.system(size: 32, weight: .semibold, design: .rounded))
          .frame(maxWidth: 130, alignment: .trailing)
      }
      .padding(16)
      .activityBackgroundTint(Color(red: 0.09, green: 0.07, blue: 0.05))
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          Image(systemName: "cup.and.saucer.fill").foregroundColor(amber)
        }
        DynamicIslandExpandedRegion(.trailing) {
          Countdown(context: context).font(.title2).frame(maxWidth: 90)
        }
        DynamicIslandExpandedRegion(.bottom) {
          Text(context.state.title).font(.headline)
        }
      } compactLeading: {
        Image(systemName: "cup.and.saucer.fill").foregroundColor(amber)
      } compactTrailing: {
        Countdown(context: context).frame(maxWidth: 52)
      } minimal: {
        Image(systemName: "timer").foregroundColor(amber)
      }
    }
  }
}

@main
struct LiveActivityBundle: WidgetBundle {
  var body: some Widget {
    if #available(iOS 16.2, *) {
      TimerLiveActivity()
    }
  }
}
