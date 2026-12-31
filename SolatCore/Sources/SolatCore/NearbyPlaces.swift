import Foundation

public struct NearbyPlaceCandidate: Equatable, Sendable {
    public let name: String
    public let address: String
    public let latitude: Double
    public let longitude: Double

    public init(name: String, address: String = "", latitude: Double, longitude: Double) {
        self.name = name
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
    }
}

public struct NearbyPlaceResult: Equatable, Sendable {
    public let name: String
    public let address: String
    public let latitude: Double
    public let longitude: Double
    public let distanceMeters: Double

    public init(name: String, address: String = "", latitude: Double, longitude: Double, distanceMeters: Double) {
        self.name = name
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.distanceMeters = distanceMeters
    }
}

public enum NearbyPlaceFilter {
    public static let defaultMaximumDistanceMeters: Double = 20_000
    public static let defaultLimit = 20

    public static func filteredPlaces(
        candidates: [NearbyPlaceCandidate],
        userLatitude: Double,
        userLongitude: Double,
        maximumDistanceMeters: Double = defaultMaximumDistanceMeters,
        limit: Int = defaultLimit
    ) -> [NearbyPlaceResult] {
        let withDistance = candidates.map { candidate in
            NearbyPlaceResult(
                name: candidate.name,
                address: candidate.address,
                latitude: candidate.latitude,
                longitude: candidate.longitude,
                distanceMeters: distanceMeters(
                    fromLatitude: userLatitude,
                    fromLongitude: userLongitude,
                    toLatitude: candidate.latitude,
                    toLongitude: candidate.longitude
                )
            )
        }

        let sorted = withDistance.sorted { $0.distanceMeters < $1.distanceMeters }

        var seen: Set<String> = []
        var unique: [NearbyPlaceResult] = []
        for item in sorted {
            let key = dedupeKey(name: item.name, latitude: item.latitude, longitude: item.longitude)
            if seen.contains(key) { continue }
            seen.insert(key)
            unique.append(item)
        }

        let withinLimit = unique.filter { $0.distanceMeters <= maximumDistanceMeters }
        let selected = withinLimit.isEmpty ? unique : withinLimit
        return Array(selected.prefix(limit))
    }

    public static func dedupeKey(name: String, latitude: Double, longitude: Double) -> String {
        let normalizedName = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let roundedLatitude = Int((latitude * 10_000).rounded())
        let roundedLongitude = Int((longitude * 10_000).rounded())
        return "\(normalizedName)|\(roundedLatitude)|\(roundedLongitude)"
    }

    public static func distanceMeters(
        fromLatitude: Double,
        fromLongitude: Double,
        toLatitude: Double,
        toLongitude: Double
    ) -> Double {
        let earthRadius = 6_371_000.0
        let latitudeRadians1 = fromLatitude * .pi / 180
        let latitudeRadians2 = toLatitude * .pi / 180
        let latitudeDelta = (toLatitude - fromLatitude) * .pi / 180
        let longitudeDelta = (toLongitude - fromLongitude) * .pi / 180

        let a = sin(latitudeDelta / 2) * sin(latitudeDelta / 2)
            + cos(latitudeRadians1) * cos(latitudeRadians2)
            * sin(longitudeDelta / 2) * sin(longitudeDelta / 2)
        let c = 2 * atan2(sqrt(a), sqrt(1 - a))
        return earthRadius * c
    }
}
