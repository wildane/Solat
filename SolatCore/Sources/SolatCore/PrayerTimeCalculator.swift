import Foundation

public enum CalculationMethod: Sendable {
    case jakim

    public var fajrAngle: Double {
        switch self {
        case .jakim: return 20.0
        }
    }

    public var ishaAngle: Double {
        switch self {
        case .jakim: return 18.0
        }
    }
}

public struct PrayerTimes: Equatable, Sendable {
    public let date: Date
    public let fajr: Date
    public let sunrise: Date
    public let dhuhr: Date
    public let asr: Date
    public let maghrib: Date
    public let isha: Date

    public init(date: Date, fajr: Date, sunrise: Date, dhuhr: Date, asr: Date, maghrib: Date, isha: Date) {
        self.date = date
        self.fajr = fajr
        self.sunrise = sunrise
        self.dhuhr = dhuhr
        self.asr = asr
        self.maghrib = maghrib
        self.isha = isha
    }
}

public enum PrayerName: String, CaseIterable, Sendable {
    case fajr = "Subuh"
    case dhuhr = "Zohor"
    case asr = "Asar"
    case maghrib = "Maghrib"
    case isha = "Isyak"

    public var displayName: String { rawValue }
}

public struct PrayerTimeCalculator: Sendable {
    public let method: CalculationMethod

    public init(method: CalculationMethod = .jakim) {
        self.method = method
    }

    /// Calculates prayer times for the given calendar date at a location.
    /// - Parameters:
    ///   - date: A date within the target day.
    ///   - latitude: Latitude in degrees.
    ///   - longitude: Longitude in degrees.
    ///   - timeZone: The time zone used for the result and for the day boundary.
    /// - Returns: Prayer times as Date values.
    public func calculate(date: Date, latitude: Double, longitude: Double, timeZone: TimeZone) -> PrayerTimes {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        let year = components.year ?? 2000
        let month = components.month ?? 1
        let day = components.day ?? 1

        let julian = julianDay(year: year, month: month, day: day)
        let dayFraction = julian + 0.5 - 2451545.0
        let g = normalizeDegrees(357.529 + 0.98560028 * dayFraction)
        let q = normalizeDegrees(280.459 + 0.98564736 * dayFraction)
        let l = normalizeDegrees(q + 1.915 * sin(deg2rad(g)) + 0.020 * sin(deg2rad(2 * g)))
        let e = 23.439 - 0.00000036 * dayFraction
        let ra = normalizeDegrees(rad2deg(atan2(cos(deg2rad(e)) * sin(deg2rad(l)), cos(deg2rad(l))))) / 15.0
        let declination = rad2deg(asin(sin(deg2rad(e)) * sin(deg2rad(l))))
        let eqTime = q / 15.0 - normalizeHours(ra)

        let tzHours = Double(timeZone.secondsFromGMT(for: date)) / 3600.0
        let dhuhrHours = 12.0 + tzHours - (longitude / 15.0) - eqTime
        let sunriseHours = dhuhrHours - hourAngle(latitude: latitude, declination: declination, angle: 0.833) / 15.0
        let fajrHours = dhuhrHours - hourAngle(latitude: latitude, declination: declination, angle: method.fajrAngle) / 15.0
        let asrHours = dhuhrHours + asrHourAngle(latitude: latitude, declination: declination) / 15.0
        let maghribHours = dhuhrHours + hourAngle(latitude: latitude, declination: declination, angle: 0.833) / 15.0
        let ishaHours = dhuhrHours + hourAngle(latitude: latitude, declination: declination, angle: method.ishaAngle) / 15.0

        func makeDate(_ hours: Double) -> Date {
            let normalized = normalizeHours(hours)
            let wholeMinutes = Int((normalized * 60.0).rounded())
            let h = wholeMinutes / 60
            let m = wholeMinutes % 60
            let s = 0
            var comps = DateComponents()
            comps.year = year
            comps.month = month
            comps.day = day
            comps.hour = h
            comps.minute = m
            comps.second = s
            comps.timeZone = timeZone
            return calendar.date(from: comps) ?? date
        }

        return PrayerTimes(
            date: makeDate(12.0), // anchor to same day
            fajr: makeDate(fajrHours),
            sunrise: makeDate(sunriseHours),
            dhuhr: makeDate(dhuhrHours),
            asr: makeDate(asrHours),
            maghrib: makeDate(maghribHours),
            isha: makeDate(ishaHours)
        )
    }

    public func nextPrayer(from now: Date, times: PrayerTimes, latitude: Double, longitude: Double, timeZone: TimeZone) -> (name: PrayerName, date: Date) {
        let ordered: [(PrayerName, Date)] = [
            (.fajr, times.fajr),
            (.dhuhr, times.dhuhr),
            (.asr, times.asr),
            (.maghrib, times.maghrib),
            (.isha, times.isha)
        ]
        for item in ordered {
            if item.1 > now {
                return item
            }
        }
        let tomorrow = Calendar(identifier: .gregorian).date(byAdding: .day, value: 1, to: now) ?? now
        let nextDayTimes = calculate(date: tomorrow, latitude: latitude, longitude: longitude, timeZone: timeZone)
        return (.fajr, nextDayTimes.fajr)
    }

    private func julianDay(year: Int, month: Int, day: Int) -> Double {
        var y = year
        var m = month
        if m <= 2 {
            y -= 1
            m += 12
        }
        let a = floor(Double(y) / 100.0)
        let b = 2 - a + floor(a / 4.0)
        return floor(365.25 * Double(y + 4716)) + floor(30.6001 * Double(m + 1)) + Double(day) + b - 1524.5
    }

    private func hourAngle(latitude: Double, declination: Double, angle: Double) -> Double {
        let lat = deg2rad(latitude)
        let dec = deg2rad(declination)
        let term = (-sin(deg2rad(angle)) - sin(lat) * sin(dec)) / (cos(lat) * cos(dec))
        let clamped = min(1.0, max(-1.0, term))
        return rad2deg(acos(clamped))
    }

    private func asrHourAngle(latitude: Double, declination: Double) -> Double {
        let lat = deg2rad(latitude)
        let dec = deg2rad(declination)
        let shadowFactor = 1.0 + tan(abs(lat - dec)) // Shafi
        let angle = rad2deg(atan(1.0 / shadowFactor))
        let term = (sin(deg2rad(angle)) - sin(lat) * sin(dec)) / (cos(lat) * cos(dec))
        let clamped = min(1.0, max(-1.0, term))
        return rad2deg(acos(clamped))
    }

    private func deg2rad(_ value: Double) -> Double { value * .pi / 180.0 }
    private func rad2deg(_ value: Double) -> Double { value * 180.0 / .pi }

    private func normalizeDegrees(_ value: Double) -> Double {
        var result = value.truncatingRemainder(dividingBy: 360.0)
        if result < 0 { result += 360.0 }
        return result
    }

    private func normalizeHours(_ value: Double) -> Double {
        var result = value.truncatingRemainder(dividingBy: 24.0)
        if result < 0 { result += 24.0 }
        return result
    }
}
