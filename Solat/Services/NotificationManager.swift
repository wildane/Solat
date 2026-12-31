import Foundation
import UserNotifications

struct PrayerNotificationEntry: Sendable {
    let dateKey: String
    let times: PrayerTimes
}

final class NotificationManager {
    static let shared = NotificationManager()

    private let center = UNUserNotificationCenter.current()

    func authorizationStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    func requestPermission() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    func scheduleNotifications(days: [PrayerNotificationEntry], timeZone: TimeZone, enabled: Bool) async {
        center.removeAllPendingNotificationRequests()
        guard enabled else { return }

        let status = await authorizationStatus()
        guard status == .authorized || status == .provisional else { return }

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let now = Date()

        for day in days {
            let prayers: [(PrayerName, Date)] = [
                (.fajr, day.times.fajr),
                (.dhuhr, day.times.dhuhr),
                (.asr, day.times.asr),
                (.maghrib, day.times.maghrib),
                (.isha, day.times.isha)
            ]

            for (name, date) in prayers {
                await scheduleExact(name: name, date: date, dateKey: day.dateKey, timeZone: timeZone, calendar: calendar, now: now)
                await scheduleEarly(name: name, date: date, dateKey: day.dateKey, timeZone: timeZone, calendar: calendar, now: now)
            }
        }
    }

    func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    private func scheduleExact(name: PrayerName, date: Date, dateKey: String, timeZone: TimeZone, calendar: Calendar, now: Date) async {
        guard date > now else { return }

        let content = UNMutableNotificationContent()
        content.title = "Waktu \(name.displayName)"
        content.body = "Masa solat \(name.displayName)."
        content.sound = .default

        await addRequest(identifier: "solat.\(name.rawValue.lowercased()).\(dateKey).exact", content: content, date: date, timeZone: timeZone, calendar: calendar)
    }

    private func scheduleEarly(name: PrayerName, date: Date, dateKey: String, timeZone: TimeZone, calendar: Calendar, now: Date) async {
        let early = date.addingTimeInterval(-10 * 60)
        guard early > now else { return }
        guard calendar.isDate(early, inSameDayAs: date) else { return }

        let content = UNMutableNotificationContent()
        content.title = "\(name.displayName) 10 minit lagi"
        content.body = "Solat \(name.displayName) dalam 10 minit."
        content.sound = .default

        await addRequest(identifier: "solat.\(name.rawValue.lowercased()).\(dateKey).early", content: content, date: early, timeZone: timeZone, calendar: calendar)
    }

    private func addRequest(identifier: String, content: UNMutableNotificationContent, date: Date, timeZone: TimeZone, calendar: Calendar) async {
        var components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        components.timeZone = timeZone
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        try? await center.add(request)
    }
}
