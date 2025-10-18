// BirthdayCountDownWidget/BirthdayCountDownWidget.swift
import WidgetKit
import SwiftUI

struct BirthdayEntry: TimelineEntry {
    let date: Date
    let countdown: Countdown
}

struct Provider: TimelineProvider {
    // App Group shared container
    let appGroup = "group.com.mohanram.BirthdayCountdown"

    func placeholder(in context: Context) -> BirthdayEntry {
        BirthdayEntry(date: Date(), countdown: Calendar.current.preciseCountdown(to: Date().addingTimeInterval(60*60*24*120)))
    }

    func getSnapshot(in context: Context, completion: @escaping (BirthdayEntry) -> Void) {
        completion(BirthdayEntry(date: Date(), countdown: currentCountdown()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BirthdayEntry>) -> Void) {
        let now = Date()
        let entry = BirthdayEntry(date: now, countdown: currentCountdown())

        // For testing: update every 10 seconds. When shipping change to hourly or next midnight.
        #if DEBUG
        let nextUpdate = Date().addingTimeInterval(10) // testing, fast refresh
        #else
        let nextUpdate = Calendar.current.startOfNextHour(after: now)
        #endif

        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func currentCountdown() -> Countdown {
        let userDefaults = UserDefaults(suiteName: appGroup)
        let stored = userDefaults?.double(forKey: "birthTimestamp") ?? 0
        let birthDate: Date
        if stored > 0 {
            birthDate = Date(timeIntervalSince1970: stored)
        } else {
            var dc = DateComponents(); dc.year = 1996; dc.month = 8; dc.day = 16
            birthDate = Calendar.current.date(from: dc)!
        }

        let birthYear = Calendar.current.component(.year, from: birthDate)
        let thirtiethYear = birthYear + 30
        var targetDC = DateComponents()
        targetDC.year = thirtiethYear
        targetDC.month = 8
        targetDC.day = 16
        targetDC.hour = 0
        targetDC.minute = 0
        let targetDate = Calendar.current.date(from: targetDC)!

        if targetDate <= Date() {
            return Countdown(months: 0, days: 0, hours: 0, minutes: 0, totalDays: 0)
        }
        return Calendar.current.preciseCountdown(to: targetDate)
    }
}

struct BirthdayWidgetView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack(spacing: 8) {
            Text("🎂 Countdown to 30")
                .font(.headline)
            if entry.countdown.totalDays > 0 {
                Text("\(entry.countdown.months)M \(entry.countdown.days)D")
                    .font(.system(size: 28, weight: .semibold, design: .rounded))
                HStack(spacing: 8) {
                    Text("\(entry.countdown.hours)h")
                    Text("·")
                    Text("\(entry.countdown.minutes)m")
                }
                .font(.caption)
                .foregroundColor(.secondary)
                Text("Until Aug 16, \(Calendar.current.component(.year, from: Date()) + (entry.countdown.months > 0 ? 1 : 0))")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            } else {
                Text("Happy 30th 🎉").font(.title3)
            }
        }
        .padding()
        .containerBackground(for: .widget) {
            // Optional: add a subtle tint if you want
            Color.clear
        }
    }
}


@main
struct BirthdayCountDownWidget: Widget {
    let kind: String = "BirthdayCountDownWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            BirthdayWidgetView(entry: entry)
        }
        .configurationDisplayName("Birthday Countdown")
        .description("Shows remaining time until your 30th birthday.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
