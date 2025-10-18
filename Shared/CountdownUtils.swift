// Shared/CountdownUtils.swift
import Foundation

struct Countdown {
    let months: Int
    let days: Int
    let hours: Int
    let minutes: Int
    let totalDays: Int
}

extension Calendar {
    func preciseCountdown(to target: Date, from now: Date = Date()) -> Countdown {
        let totalDays = dateComponents([.day], from: now, to: target).day ?? 0
        let comps = dateComponents([.month, .day, .hour, .minute], from: now, to: target)
        return Countdown(
            months: max(comps.month ?? 0, 0),
            days: max(comps.day ?? 0, 0),
            hours: max(comps.hour ?? 0, 0),
            minutes: max(comps.minute ?? 0, 0),
            totalDays: max(totalDays, 0)
        )
    }

    func startOfNextHour(after date: Date = Date()) -> Date {
        // returns the start of the next hour from `date`
        var comps = Calendar.current.dateComponents([.year, .month, .day, .hour], from: date)
        comps.hour = (comps.hour ?? 0) + 1
        comps.minute = 0
        comps.second = 0
        return Calendar.current.date(from: comps)!
    }

    func startOfNextMidnight(after date: Date = Date()) -> Date {
        let midnight = self.startOfDay(for: date)
        return self.date(byAdding: .day, value: 1, to: midnight)!
    }
}
