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
        let cacheKey = "jakim_timetable_\(zone.code)"
        if let cached = defaults.data(forKey: cacheKey),
           let times = try? JakimTimetableParser.prayerTimes(for: date, zone: zone.code, data: cached, timeZone: timeZone) {
            // Refresh in background-like manner by trying network next time; this cached value is valid.
            if isCacheFresh(for: cacheKey, date: date, timeZone: timeZone) {
                return PrayerScheduleResult(times: times, zone: zone, source: "Jadual JAKIM (\(zone.code))")
            }
        }

        if let data = await fetchMonthData(zone: zone.code, date: date, timeZone: timeZone) {
            defaults.set(data, forKey: cacheKey)
            defaults.set(cacheStamp(for: date, timeZone: timeZone), forKey: cacheKey + "_stamp")
            if let times = try? JakimTimetableParser.prayerTimes(for: date, zone: zone.code, data: data, timeZone: timeZone) {
                return PrayerScheduleResult(times: times, zone: zone, source: "Jadual JAKIM (\(zone.code))")
            }
        }

        if let cached = defaults.data(forKey: cacheKey),
           let times = try? JakimTimetableParser.prayerTimes(for: date, zone: zone.code, data: cached, timeZone: timeZone) {
            return PrayerScheduleResult(times: times, zone: zone, source: "Jadual JAKIM (\(zone.code), cache)")
        }

        let fallback = calculator.calculate(date: date, latitude: latitude, longitude: longitude, timeZone: timeZone)
        return PrayerScheduleResult(times: fallback, zone: zone, source: "Anggaran (kiraan)")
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

    private func isCacheFresh(for key: String, date: Date, timeZone: TimeZone) -> Bool {
        guard let stamp = defaults.string(forKey: key + "_stamp") else { return false }
        return stamp == cacheStamp(for: date, timeZone: timeZone)
    }

    private func cacheStamp(for date: Date, timeZone: TimeZone) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let comps = calendar.dateComponents([.year, .month], from: date)
        return "\(comps.year ?? 0)-\(comps.month ?? 0)"
    }
}
