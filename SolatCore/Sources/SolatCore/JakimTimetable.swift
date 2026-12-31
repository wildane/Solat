import Foundation

public struct JakimDayPrayerTimes: Equatable, Sendable {
    public let date: String
    public let fajr: String
    public let dhuhr: String
    public let asr: String
    public let maghrib: String
    public let isha: String

    public init(date: String, fajr: String, dhuhr: String, asr: String, maghrib: String, isha: String) {
        self.date = date
        self.fajr = fajr
        self.dhuhr = dhuhr
        self.asr = asr
        self.maghrib = maghrib
        self.isha = isha
    }
}

public enum JakimTimetableParser {
    public static func parse(data: Data) throws -> [JakimDayPrayerTimes] {
        let root = try JSONSerialization.jsonObject(with: data)
        guard let dict = root as? [String: Any],
              let items = dict["prayerTime"] as? [[String: Any]] else {
            throw JakimTimetableError.invalidFormat
        }
        return items.compactMap { item in
            guard let date = item["date"] as? String,
                  let fajr = item["fajr"] as? String,
                  let dhuhr = item["dhuhr"] as? String,
                  let asr = item["asr"] as? String,
                  let maghrib = item["maghrib"] as? String,
                  let isha = item["isha"] as? String else {
                return nil
            }
            return JakimDayPrayerTimes(date: date, fajr: fajr, dhuhr: dhuhr, asr: asr, maghrib: maghrib, isha: isha)
        }
    }

    public static func prayerTimes(for date: Date, zone: String, data: Data, timeZone: TimeZone) throws -> PrayerTimes {
        let days = try parse(data: data)
        let target = dayKey(for: date, timeZone: timeZone)
        guard let day = days.first(where: { normalizeDate($0.date) == target }) else {
            throw JakimTimetableError.dateNotFound
        }
        let calendar = Calendar(identifier: .gregorian)
        var comps = calendar.dateComponents(in: timeZone, from: date)
        comps.timeZone = timeZone
        let year = comps.year ?? 2000
        let month = comps.month ?? 1
        let d = comps.day ?? 1

        func makeDate(_ hhmmss: String) -> Date? {
            let parts = hhmmss.split(separator: ":").compactMap { Int($0) }
            guard parts.count >= 2 else { return nil }
            var c = DateComponents()
            c.year = year
            c.month = month
            c.day = d
            c.hour = parts[0]
            c.minute = parts[1]
            c.second = parts.count > 2 ? parts[2] : 0
            c.timeZone = timeZone
            return calendar.date(from: c)
        }

        guard let fajr = makeDate(day.fajr),
              let dhuhr = makeDate(day.dhuhr),
              let asr = makeDate(day.asr),
              let maghrib = makeDate(day.maghrib),
              let isha = makeDate(day.isha) else {
            throw JakimTimetableError.invalidFormat
        }

        // Sunrise is not used by UI; keep a stable value between fajr and dhuhr.
        let sunrise = fajr.addingTimeInterval(3600)
        let anchor = makeDate("12:00:00") ?? date
        _ = zone
        return PrayerTimes(date: anchor, fajr: fajr, sunrise: sunrise, dhuhr: dhuhr, asr: asr, maghrib: maghrib, isha: isha)
    }

    public static func dayKey(for date: Date, timeZone: TimeZone) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let comps = calendar.dateComponents([.day, .month, .year], from: date)
        let day = String(format: "%02d", comps.day ?? 1)
        let month = comps.month ?? 1
        let year = comps.year ?? 2000
        return "\(day)-\(monthName(month))-\(year)"
    }

    private static func normalizeDate(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func monthName(_ month: Int) -> String {
        let names = ["", "Jan", "Feb", "Mac", "Apr", "Mei", "Jun", "Jul", "Ogs", "Sep", "Okt", "Nov", "Dis"]
        guard month >= 1, month < names.count else { return "Jan" }
        return names[month]
    }
}

public enum JakimTimetableError: Error {
    case invalidFormat
    case dateNotFound
}
