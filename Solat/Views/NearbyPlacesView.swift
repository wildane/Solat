import CoreLocation
import MapKit
import SwiftUI
import UIKit

enum PlaceCategory: String, CaseIterable, Identifiable {
    case mosque = "Masjid & Surau"
    case petrol = "Stesen Minyak"

    var id: String { rawValue }

    var queries: [String] {
        switch self {
        case .mosque: return ["surau", "masjid", "musolla"]
        case .petrol: return ["stesen minyak", "petrol station", "petrol", "gas station"]
        }
    }

}

struct NearbyPlace: Identifiable {
    let id = UUID()
    let name: String
    let address: String
    let coordinate: CLLocationCoordinate2D
    let distanceMeters: Double
}

struct NearbyPlacesView: View {
    @ObservedObject var locationManager: LocationManager
    let initialCategory: PlaceCategory

    @State private var selectedCategory: PlaceCategory
    @State private var places: [NearbyPlace] = []
    @State private var isLoading = false
    @State private var searchMessage: String?
    @State private var selectedPlace: NearbyPlace?

    init(locationManager: LocationManager, initialCategory: PlaceCategory = .mosque) {
        self.locationManager = locationManager
        self.initialCategory = initialCategory
        _selectedCategory = State(initialValue: initialCategory)
    }

    private var userLocation: CLLocation? {
        locationManager.location
    }

    private var gpsAccuracyText: String {
        guard let accuracy = locationManager.location?.horizontalAccuracy,
              accuracy > 0,
              accuracy <= 50 else {
            return "GPS belum tepat"
        }
        return "GPS tepat ±\(Int(accuracy.rounded())) m"
    }

    var body: some View {
        List {
            if userLocation == nil {
                Section {
                    Text("Lokasi belum ada. Hidupkan lokasi untuk cari tempat berdekatan.")
                        .font(.footnote)
                    Button("Cuba Lagi") {
                        locationManager.request()
                        Task { await searchNearby() }
                    }
                }
            } else {
                Section {
                    Picker("Kategori", selection: $selectedCategory) {
                        ForEach(PlaceCategory.allCases) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                    .pickerStyle(.segmented)
                    Text(gpsAccuracyText)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if isLoading {
                    Section {
                        HStack {
                            ProgressView()
                            Text("Mencari \(selectedCategory.rawValue.lowercased()) berdekatan...")
                                .font(.footnote)
                        }
                    }
                }

                if let searchMessage {
                    Section {
                        Text(searchMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Terdekat") {
                    if places.isEmpty && !isLoading {
                        Text("Tiada hasil. Cuba lagi.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(places) { place in
                            Button {
                                selectedPlace = place
                            } label: {
                                HStack(alignment: .top, spacing: 12) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(place.name)
                                            .font(.body.weight(.semibold))
                                            .foregroundStyle(.primary)
                                        if !place.address.isEmpty {
                                            Text(place.address)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                                .lineLimit(2)
                                        }
                                    }
                                    Spacer()
                                    Text(distanceText(place.distanceMeters))
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 2)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(selectedCategory.rawValue)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Cari") {
                    Task { await searchNearby() }
                }
                .disabled(isLoading)
            }
        }
        .onAppear {
            if userLocation == nil {
                locationManager.request()
            }
            if places.isEmpty {
                Task { await searchNearby() }
            }
        }
        .onChange(of: locationManager.location?.coordinate.latitude) { _, _ in
            if places.isEmpty {
                Task { await searchNearby() }
            }
        }
        .onChange(of: selectedCategory) { _, _ in
            places = []
            searchMessage = nil
            Task { await searchNearby() }
        }
        .confirmationDialog("Buka navigasi", isPresented: Binding(
            get: { selectedPlace != nil },
            set: { if !$0 { selectedPlace = nil } }
        ), titleVisibility: .visible) {
            if let place = selectedPlace {
                Button("Buka di Waze") {
                    openWaze(place: place)
                }
                Button("Buka di Maps") {
                    openAppleMaps(place: place)
                }
                Button("Batal", role: .cancel) {
                    selectedPlace = nil
                }
            }
        } message: {
            if let place = selectedPlace {
                Text(place.name)
            }
        }
    }

    private func searchNearby() async {
        guard let userLocation else {
            searchMessage = "Lokasi belum ada."
            return
        }
        isLoading = true
        searchMessage = nil
        defer { isLoading = false }

        var candidates: [NearbyPlaceCandidate] = []
        for query in selectedCategory.queries {
            candidates += await search(query: query, near: userLocation, filter: nil)
        }


        let filtered = NearbyPlaceFilter.filteredPlaces(
            candidates: candidates,
            userLatitude: userLocation.coordinate.latitude,
            userLongitude: userLocation.coordinate.longitude,
            maximumDistanceMeters: 20_000
        )

        places = filtered.map { result in
            NearbyPlace(
                name: result.name,
                address: result.address,
                coordinate: CLLocationCoordinate2D(latitude: result.latitude, longitude: result.longitude),
                distanceMeters: result.distanceMeters
            )
        }

        if places.isEmpty {
            searchMessage = "Tiada \(selectedCategory.rawValue.lowercased()) ditemui berdekatan."
        }
    }

    private func search(query: String, near location: CLLocation, filter: MKPointOfInterestFilter?) async -> [NearbyPlaceCandidate] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.resultTypes = .pointOfInterest
        request.region = MKCoordinateRegion(center: location.coordinate, latitudinalMeters: 20_000, longitudinalMeters: 20_000)
        if let filter {
            request.pointOfInterestFilter = filter
        }

        let search = MKLocalSearch(request: request)
        do {
            let response = try await search.start()
            return response.mapItems.compactMap { item in
                let coordinate = item.placemark.coordinate
                let address = shortAddress(from: item.placemark)
                return NearbyPlaceCandidate(
                    name: item.name ?? query.capitalized,
                    address: address,
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude
                )
            }
        } catch {
            return []
        }
    }

    private func shortAddress(from placemark: MKPlacemark) -> String {
        let parts = [placemark.thoroughfare, placemark.locality, placemark.administrativeArea]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        var seen: Set<String> = []
        let unique = parts.filter { seen.insert($0.lowercased()).inserted }
        return unique.joined(separator: ", ")
    }

    private func distanceText(_ meters: Double) -> String {
        if meters < 1000 {
            return "\(Int(meters.rounded())) m"
        }
        let km = meters / 1000
        return String(format: "%.1f km", km)
    }

    private func openAppleMaps(place: NearbyPlace) {
        let lat = place.coordinate.latitude
        let lon = place.coordinate.longitude
        guard let url = URL(string: "http://maps.apple.com/?daddr=\(lat),\(lon)&dirflg=d") else { return }
        UIApplication.shared.open(url)
    }

    private func openWaze(place: NearbyPlace) {
        let lat = place.coordinate.latitude
        let lon = place.coordinate.longitude
        guard let wazeURL = URL(string: "waze://?ll=\(lat),\(lon)&navigate=yes") else { return }
        if UIApplication.shared.canOpenURL(wazeURL) {
            UIApplication.shared.open(wazeURL)
        } else if let appStoreURL = URL(string: "https://apps.apple.com/app/id323229106") {
            UIApplication.shared.open(appStoreURL)
        } else {
            searchMessage = "Waze tidak dipasang."
        }
    }
}
