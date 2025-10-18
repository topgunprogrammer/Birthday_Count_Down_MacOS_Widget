// BirthdayCountDown/ContentView.swift
import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var birthDate: Date = {
        var dc = DateComponents()
        dc.year = 1996; dc.month = 8; dc.day = 16
        return Calendar.current.date(from: dc) ?? Date()
    }()

    // Use the App Group you told me
    let shared = UserDefaults(suiteName: "group.com.mohanram.BirthdayCountdown")

    var body: some View {
        VStack(spacing: 16) {
            Text("Birthday Countdown")
                .font(.title2).bold()
            DatePicker("Your birthdate", selection: $birthDate, displayedComponents: .date)
                .datePickerStyle(.field)
                .labelsHidden()
            HStack(spacing: 12) {
                Button("Save to Widget") {
                    saveDate(birthDate)
                }
                .buttonStyle(.borderedProminent)

                Button("Reset to Aug 16, 1996") {
                    resetDefault()
                }
                .buttonStyle(.bordered)
            }

            Text("Widget reads this saved date to compute time until your 30th birthday.")
                .font(.footnote)
                .foregroundColor(.secondary)
                .padding(.top, 6)
            Spacer()
        }
        .padding()
        .frame(minWidth: 380, minHeight: 160)
        .onAppear(perform: loadSaved)
    }

    func saveDate(_ date: Date) {
        shared?.set(date.timeIntervalSince1970, forKey: "birthTimestamp")
        // Ask WidgetKit to refresh
        WidgetCenter.shared.reloadAllTimelines()
    }

    func loadSaved() {
        if let ts = shared?.double(forKey: "birthTimestamp"), ts > 0 {
            birthDate = Date(timeIntervalSince1970: ts)
        }
    }

    func resetDefault() {
        var dc = DateComponents(); dc.year = 1996; dc.month = 8; dc.day = 16
        birthDate = Calendar.current.date(from: dc) ?? Date()
        saveDate(birthDate)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
