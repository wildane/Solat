import XCTest
@testable import SolatCore

final class NearbyPlacesTests: XCTestCase {
    private let userLatitude = 2.9660
    private let userLongitude = 101.7480

    func testSortsByDistance() {
        let candidates = [
            NearbyPlaceCandidate(name: "Far", latitude: 3.10, longitude: 101.70),
            NearbyPlaceCandidate(name: "Near", latitude: 2.97, longitude: 101.75),
            NearbyPlaceCandidate(name: "Mid", latitude: 3.00, longitude: 101.72)
        ]

        let result = NearbyPlaceFilter.filteredPlaces(
            candidates: candidates,
            userLatitude: userLatitude,
            userLongitude: userLongitude,
            maximumDistanceMeters: 100_000
        )

        XCTAssertEqual(result.map(\.name), ["Near", "Mid", "Far"])
    }

    func testRemovesDuplicatesByNameAndCoordinate() {
        let candidates = [
            NearbyPlaceCandidate(name: "Masjid A", latitude: 2.97, longitude: 101.75),
            NearbyPlaceCandidate(name: " masjid a ", latitude: 2.97001, longitude: 101.75001),
            NearbyPlaceCandidate(name: "Masjid B", latitude: 2.98, longitude: 101.76)
        ]

        let result = NearbyPlaceFilter.filteredPlaces(
            candidates: candidates,
            userLatitude: userLatitude,
            userLongitude: userLongitude,
            maximumDistanceMeters: 100_000
        )

        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result.map(\.name), ["Masjid A", "Masjid B"])
    }

    func testFiltersToMaximumDistanceWhenPossible() {
        let candidates = [
            NearbyPlaceCandidate(name: "Near", latitude: 2.97, longitude: 101.75),
            NearbyPlaceCandidate(name: "Far", latitude: 3.50, longitude: 101.70)
        ]

        let result = NearbyPlaceFilter.filteredPlaces(
            candidates: candidates,
            userLatitude: userLatitude,
            userLongitude: userLongitude,
            maximumDistanceMeters: 5_000
        )

        XCTAssertEqual(result.map(\.name), ["Near"])
    }

    func testFallsBackToNearestWhenNothingWithinLimit() {
        let candidates = [
            NearbyPlaceCandidate(name: "Far A", latitude: 3.50, longitude: 101.70),
            NearbyPlaceCandidate(name: "Far B", latitude: 3.60, longitude: 101.70)
        ]

        let result = NearbyPlaceFilter.filteredPlaces(
            candidates: candidates,
            userLatitude: userLatitude,
            userLongitude: userLongitude,
            maximumDistanceMeters: 1_000
        )

        XCTAssertEqual(result.map(\.name), ["Far A", "Far B"])
    }

    func testLimitsResultCount() {
        let candidates = (0..<30).map { index in
            NearbyPlaceCandidate(name: "Place \(index)", latitude: 2.97 + Double(index) * 0.001, longitude: 101.75)
        }

        let result = NearbyPlaceFilter.filteredPlaces(
            candidates: candidates,
            userLatitude: userLatitude,
            userLongitude: userLongitude,
            maximumDistanceMeters: 100_000,
            limit: 5
        )

        XCTAssertEqual(result.count, 5)
    }
}
