import XCTest
@testable import SolatCore

final class JakimTimetableTests: XCTestCase {
    private let malaysiaTimeZone = TimeZone(identifier: "Asia/Kuala_Lumpur")!

    func testResolveKualaLumpurByState() {
        let zone = JakimZoneResolver.resolve(state: "Kuala Lumpur", locality: "Kuala Lumpur", latitude: 3.1390, longitude: 101.6869)
        XCTAssertEqual(zone.code, "WLY01")
    }

    func testResolveByCoordinateNearKlang() {
        let zone = JakimZoneResolver.resolve(state: nil, locality: nil, latitude: 3.03, longitude: 101.45)
        XCTAssertEqual(zone.code, "SGR03")
    }

    func testParseJakimDayTimes() throws {
        let json = """
        {"prayerTime":[{"hijri":"1448-07-21","date":"31-Dis-2026","day":"Thursday","imsak":"05:56:00","fajr":"06:06:00","syuruk":"07:17:00","dhuha":"07:42:00","dhuhr":"13:19:00","asr":"16:41:00","maghrib":"19:16:00","isha":"20:31:00"}]}
        """
        let data = Data(json.utf8)
        let date = try makeDate(year: 2026, month: 12, day: 31)
        let times = try JakimTimetableParser.prayerTimes(for: date, zone: "WLY01", data: data, timeZone: malaysiaTimeZone)

        assertTime(times.fajr, expectedHour: 6, expectedMinute: 6, name: "Subuh")
        assertTime(times.dhuhr, expectedHour: 13, expectedMinute: 19, name: "Zohor")
        assertTime(times.asr, expectedHour: 16, expectedMinute: 41, name: "Asar")
        assertTime(times.maghrib, expectedHour: 19, expectedMinute: 16, name: "Maghrib")
        assertTime(times.isha, expectedHour: 20, expectedMinute: 31, name: "Isyak")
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

    private func assertTime(_ date: Date, expectedHour: Int, expectedMinute: Int, name: String, file: StaticString = #filePath, line: UInt = #line) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = malaysiaTimeZone
        let hour = calendar.component(.hour, from: date)
        let minute = calendar.component(.minute, from: date)
        XCTAssertEqual(hour, expectedHour, "\(name) hour", file: file, line: line)
        XCTAssertEqual(minute, expectedMinute, "\(name) minute", file: file, line: line)
    }
}
