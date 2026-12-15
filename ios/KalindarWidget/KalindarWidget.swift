// WidgetKit extension for Kalindar.
//
// Setup (one time, in Xcode):
//  1. File ▸ New ▸ Target ▸ Widget Extension, name it "KalindarWidget"
//     (uncheck "Include Configuration App Intent"). Replace the generated
//     Swift file with this one.
//  2. Add the App Group "group.com.kalindar.kalindar" to BOTH the Runner and
//     KalindarWidget targets (Signing & Capabilities ▸ + App Groups).
//  3. Set the widget target's deployment target to iOS 17+ (or remove
//     `.containerBackground` for older versions).
// Data is written from Dart by HomeWidgetService (lib/services/integrations_service.dart).
import SwiftUI
import WidgetKit

private let appGroup = "group.com.kalindar.kalindar"

struct KalindarEntry: TimelineEntry {
  let date: Date
  let dateLabel: String
  let nextTitle: String
  let nextTime: String
  let progress: Int
  let tasks: String
  let habits: String
  let rtl: Bool
}

struct Provider: TimelineProvider {
  func placeholder(in context: Context) -> KalindarEntry {
    KalindarEntry(date: .now, dateLabel: "Tuesday, Dec 15", nextTitle: "Team standup",
                  nextTime: "9:30 – 9:45", progress: 40, tasks: "✓ 2/5", habits: "◎ 1/3", rtl: false)
  }

  func getSnapshot(in context: Context, completion: @escaping (KalindarEntry) -> Void) {
    completion(read())
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<KalindarEntry>) -> Void) {
    // The app pushes fresh data whenever it changes; also refresh every 30 min.
    completion(Timeline(entries: [read()], policy: .after(.now.addingTimeInterval(1800))))
  }

  private func read() -> KalindarEntry {
    let d = UserDefaults(suiteName: appGroup)
    return KalindarEntry(
      date: .now,
      dateLabel: d?.string(forKey: "date_label") ?? "Kalindar",
      nextTitle: d?.string(forKey: "next_title") ?? "",
      nextTime: d?.string(forKey: "next_time") ?? "",
      progress: d?.integer(forKey: "progress") ?? 0,
      tasks: d?.string(forKey: "tasks_label") ?? "",
      habits: d?.string(forKey: "habits_label") ?? "",
      rtl: d?.bool(forKey: "rtl") ?? false)
  }
}

struct KalindarWidgetView: View {
  let entry: KalindarEntry
  private let navy = Color(red: 0.184, green: 0.290, blue: 0.541)
  private let sky = Color(red: 0.612, green: 0.796, blue: 0.961)
  private let lime = Color(red: 0.549, green: 0.776, blue: 0.247)

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(entry.dateLabel).font(.caption.bold()).foregroundStyle(sky)
      Text(entry.nextTitle).font(.headline).foregroundStyle(.white).lineLimit(1)
      Text(entry.nextTime).font(.subheadline).foregroundStyle(.white.opacity(0.8))
      Spacer(minLength: 4)
      ProgressView(value: Double(entry.progress), total: 100).tint(lime)
      HStack {
        Text(entry.tasks)
        Spacer()
        Text(entry.habits)
      }
      .font(.caption).foregroundStyle(.white.opacity(0.8))
    }
    .environment(\.layoutDirection, entry.rtl ? .rightToLeft : .leftToRight)
    .containerBackground(navy, for: .widget)
  }
}

@main
struct KalindarWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "KalindarWidget", provider: Provider()) { entry in
      KalindarWidgetView(entry: entry)
    }
    .configurationDisplayName("Kalindar")
    .description("Next event and today's progress.")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
