import XCTest
@testable import SolatCore

final class PrayerTimeCalculatorTests: XCTestCase {
    private let calculator = PrayerTimeCalculator(method: .jakim)
    private let klLatitude = 3.1390
    private let klLongitude = 101.6869
    private let malaysiaTimeZone = TimeZone(identifier: "Asia/Kuala_Lumpur")!

    func testKualaLumpur2025Jan1MatchesJakimWithinTolerance() throws {
        let date = try makeDate(year: 2025, month: 1, day: 1)
        let times = calculator.calculate(date: date, latitude: klLatitude, longitude: klLongitude, timeZone: malaysiaTimeZone)

        // Reference values from AlAdhan method 17 (JAKIM: Fajr 20 deg, Isha 18 deg) for Kuala Lumpur, 2025-01-01.
        assertTime(times.fajr, expectedHour: 5, expectedMinute: 55, toleranceMinutes: 2, name: "Subuh")
        assertTime(times.dhuhr, expectedHour: 13, expectedMinute: 17, toleranceMinutes: 2, name: "Zohor")
        assertTime(times.asr, expectedHour: 16, expectedMinute: 41, toleranceMinutes: 2, name: "Asar")
        assertTime(times.maghrib, expectedHour: 19, expectedMinute: 15, toleranceMinutes: 2, name: "Maghrib")
        assertTime(times.isha, expectedHour: 20, expectedMinute: 30, toleranceMinutes: 2, name: "Isyak")
    }

    func testPrayerOrderAndDate() throws {
        let date = try makeDate(year: 2025, month: 3, day: 1)
        let times = calculator.calculate(date: date, latitude: klLatitude, longitude: klLongitude, timeZone: malaysiaTimeZone)

        XCTAssertLessThan(times.fajr, times.sunrise)
        XCTAssertLessThan(times.sunrise, times.dhuhr)
        XCTAssertLessThan(times.dhuhr, times.asr)
        XCTAssertLessThan(times.asr, times.maghrib)
        XCTAssertLessThan(times.maghrib, times.isha)

        let calendar = Calendar(identifier: .gregorian)
        XCTAssertEqual(calendar.component(.year, from: times.fajr), 2025)
        XCTAssertEqual(calendar.component(.month, from: times.fajr), 3)
        XCTAssertEqual(calendar.component(.day, from: times.fajr), 1)
    }

    func testNextPrayerReturnsTomorrowFajrAfterIsha() throws {
        let date = try makeDate(year: 2025, month: 1, day: 1)
        let times = calculator.calculate(date: date, latitude: klLatitude, longitude: klLongitude, timeZone: malaysiaTimeZone)
        let afterIsha = times.isha.addingTimeInterval(60 * 10)

        let next = calculator.nextPrayer(from: afterIsha, times: times, latitude: klLatitude, longitude: klLongitude, timeZone: malaysiaTimeZone)
        XCTAssertEqual(next.name, .fajr)

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = malaysiaTimeZone
        XCTAssertEqual(calendar.component(.day, from: next.date), 2)
    }

    func testNextPrayerDuringDay() throws {
        let date = try makeDate(year: 2025, month: 1, day: 1)
        let times = calculator.calculate(date: date, latitude: klLatitude, longitude: klLongitude, timeZone: malaysiaTimeZone)
        let afterFajr = times.fajr.addingTimeInterval(60 * 30)

        let next = calculator.nextPrayer(from: afterFajr, times: times, latitude: klLatitude, longitude: klLongitude, timeZone: malaysiaTimeZone)
        XCTAssertEqual(next.name, .dhuhr)
    }

    private func makeDate(year: Int, month: Int, day: Int) throws -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = 12
        components.minute = 0
        components.timeZone = malaysiaTimeZone
        let date = Calendar(identifier: .gregorian).date(from: components)
        return try XCTUnwrap(date)
    }

    private func assertTime(_ date: Date, expectedHour: Int, expectedMinute: Int, toleranceMinutes: Int, name: String, file: StaticString = #filePath, line: UInt = #line) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = malaysiaTimeZone
        let hour = calendar.component(.hour, from: date)
        let minute = calendar.component(.minute, from: date)
        let actual = hour * 60 + minute
        let expected = expectedHour * 60 + expectedMinute
        let diff = abs(actual - expected)
        XCTAssertLessThanOrEqual(diff, toleranceMinutes, "\(name): expected around \(expectedHour):\(String(format: "%02d", expectedMinute)), got \(hour):\(String(format: "%02d", minute))", file: file, line: line)
    }
}
