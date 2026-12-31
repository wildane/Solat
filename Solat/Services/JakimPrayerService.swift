import Foundation

struct PrayerScheduleResult {
    let times: PrayerTimes
    let zone: JakimZone
    let source: String
}

final class JakimPrayerService {
    private let defaults: UserDefaults
    private let session: URLSession
    private let calculator = PrayerTimeCalculator(method: .jakim)

    init(defaults: UserDefaults = .standard, session: URLSession = .shared) {
        self.defaults = defaults
        self.session = session
    }

    func resolveZone(state: String?, locality: String?, latitude: Double?, longitude: Double?) -> JakimZone {
        JakimZoneResolver.resolve(state: state, locality: locality, latitude: latitude, longitude: longitude)
    }

    func schedule(for date: Date, zone: JakimZone, timeZone: TimeZone, latitude: Double, longitude: Double) async -> PrayerScheduleResult {
        let cacheKey = monthCacheKey(zone: zone.code, date: date, timeZone: timeZone)
        if let cached = defaults.data(forKey: cacheKey),
           let times = try? JakimTimetableParser.prayerTimes(for: date, zone: zone.code, data: cached, timeZone: timeZone) {
            return PrayerScheduleResult(times: times, zone: zone, source: "Jadual JAKIM (\(zone.code))")
        }

        if let data = await fetchMonthData(zone: zone.code, date: date, timeZone: timeZone) {
            defaults.set(data, forKey: cacheKey)
            if let times = try? JakimTimetableParser.prayerTimes(for: date, zone: zone.code, data: data, timeZone: timeZone) {
                return PrayerScheduleResult(times: times, zone: zone, source: "Jadual JAKIM (\(zone.code))")
            }
        }

        // Backward-compatible lookup for old cache key.
        let oldKey = "jakim_timetable_\(zone.code)"
        if let cached = defaults.data(forKey: oldKey),
           let times = try? JakimTimetableParser.prayerTimes(for: date, zone: zone.code, data: cached, timeZone: timeZone) {
            return PrayerScheduleResult(times: times, zone: zone, source: "Jadual JAKIM (\(zone.code), cache)")
        }

        let fallback = calculator.calculate(date: date, latitude: latitude, longitude: longitude, timeZone: timeZone)
        return PrayerScheduleResult(times: fallback, zone: zone, source: "Anggaran (kiraan)")
    }

    func timesForDate(_ date: Date, zone: JakimZone, timeZone: TimeZone, latitude: Double, longitude: Double) -> PrayerTimes {
        let cacheKey = monthCacheKey(zone: zone.code, date: date, timeZone: timeZone)
        if let cached = defaults.data(forKey: cacheKey),
           let times = try? JakimTimetableParser.prayerTimes(for: date, zone: zone.code, data: cached, timeZone: timeZone) {
            return times
        }
        let oldKey = "jakim_timetable_\(zone.code)"
        if let cached = defaults.data(forKey: oldKey),
           let times = try? JakimTimetableParser.prayerTimes(for: date, zone: zone.code, data: cached, timeZone: timeZone) {
            return times
        }
        return calculator.calculate(date: date, latitude: latitude, longitude: longitude, timeZone: timeZone)
    }

    func prefetchMonthIfNeeded(zone: JakimZone, date: Date, timeZone: TimeZone) async {
        let cacheKey = monthCacheKey(zone: zone.code, date: date, timeZone: timeZone)
        if let cached = defaults.data(forKey: cacheKey),
           (try? JakimTimetableParser.parse(data: cached))?.isEmpty == false {
            return
        }
        if let data = await fetchMonthData(zone: zone.code, date: date, timeZone: timeZone) {
            defaults.set(data, forKey: cacheKey)
        }
    }

    private func fetchMonthData(zone: String, date: Date, timeZone: TimeZone) async -> Data? {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = "yyyy-MM-dd"
        let dateText = formatter.string(from: date)
        var components = URLComponents(string: "https://www.e-solat.gov.my/index.php")
        components?.queryItems = [
            URLQueryItem(name: "r", value: "esolatApi/takwimsolat"),
            URLQueryItem(name: "period", value: "month"),
            URLQueryItem(name: "zone", value: zone),
            URLQueryItem(name: "date", value: dateText)
        ]
        guard let url = components?.url else { return nil }
        do {
            let (data, response) = try await session.data(from: url)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { return nil }
            // Validate payload can be parsed.
            _ = try JakimTimetableParser.parse(data: data)
            return data
        } catch {
            return nil
        }
    }

    private func monthCacheKey(zone: String, date: Date, timeZone: TimeZone) -> String {
        "jakim_timetable_\(zone)_\(cacheStamp(for: date, timeZone: timeZone))"
    }

    private func cacheStamp(for date: Date, timeZone: TimeZone) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let comps = calendar.dateComponents([.year, .month], from: date)
        let year = comps.year ?? 0
        let month = String(format: "%02d", comps.month ?? 0)
        return "\(year)-\(month)"
    }
}
