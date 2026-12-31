import BackgroundTasks
import SwiftUI
import UserNotifications

@main
struct SolatApp: App {
    init() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "com.wildan.Solat.refresh", using: nil) { task in
            guard let refreshTask = task as? BGAppRefreshTask else {
                task.setTaskCompleted(success: false)
                return
            }
            Self.handleAppRefresh(refreshTask)
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }

    static func scheduleAppRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: "com.wildan.Solat.refresh")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 20 * 60 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }

    static func performRefresh() async {
        let defaults = UserDefaults.standard
        let zoneCode = defaults.string(forKey: "solat_selected_zone_code") ?? ""
        let zone: JakimZone
        if let selected = JakimZoneResolver.zones.first(where: { $0.code == zoneCode }) {
            zone = selected
        } else {
            zone = JakimZoneResolver.defaultZone
        }
        let timeZone = TimeZone(identifier: "Asia/Kuala_Lumpur") ?? .current
        let latitude = zone.latitude
        let longitude = zone.longitude
        let service = JakimPrayerService()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let today = calendar.startOfDay(for: Date())
        var days: [PrayerNotificationEntry] = []
        for offset in 0..<6 {
            guard let dayDate = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            let result = await service.schedule(for: dayDate, zone: zone, timeZone: timeZone, latitude: latitude, longitude: longitude)
            let formatter = DateFormatter()
            formatter.calendar = calendar
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = timeZone
            formatter.dateFormat = "yyyy-MM-dd"
            days.append(PrayerNotificationEntry(dateKey: formatter.string(from: dayDate), times: result.times))
        }
        let enabled = defaults.bool(forKey: "solat_notifications_enabled")
        if enabled {
            await NotificationManager.shared.scheduleNotifications(days: days, timeZone: timeZone, enabled: true)
        }
    }

    private static func handleAppRefresh(_ task: BGAppRefreshTask) {
        scheduleAppRefresh()
        task.expirationHandler = { }
        Task {
            await performRefresh()
            task.setTaskCompleted(success: true)
        }
    }
}
