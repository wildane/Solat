import Combine
import CoreLocation
import SwiftUI
import UserNotifications

struct ContentView: View {
    @StateObject private var locationManager = LocationManager()
    @State private var now = Date()
    @State private var lastScheduleDay = 0
    @State private var useDefaultLocation = false
    @State private var schedule: PrayerScheduleResult?
    @State private var isLoadingSchedule = false
    @State private var showZonePicker = false
    @AppStorage("solat_selected_zone_code") private var selectedZoneCode: String = ""
    @AppStorage("solat_notifications_enabled") private var notificationsEnabled: Bool = false
    @State private var notificationStatus: UNAuthorizationStatus = .notDetermined

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let service = JakimPrayerService()
    private let calculator = PrayerTimeCalculator(method: .jakim)

    private let defaultLatitude = 3.1390
    private let defaultLongitude = 101.6869

    private var latitude: Double {
        if let zone = selectedZone { return zone.latitude }
        if useDefaultLocation { return defaultLatitude }
        return locationManager.location?.coordinate.latitude ?? defaultLatitude
    }

    private var longitude: Double {
        if let zone = selectedZone { return zone.longitude }
        if useDefaultLocation { return defaultLongitude }
        return locationManager.location?.coordinate.longitude ?? defaultLongitude
    }

    private var timeZone: TimeZone {
        TimeZone(identifier: "Asia/Kuala_Lumpur") ?? .current
    }

    private var selectedZone: JakimZone? {
        JakimZoneResolver.zones.first { $0.code == selectedZoneCode }
    }

    private var activeZone: JakimZone {
        if let zone = selectedZone { return zone }
        if useDefaultLocation {
            return JakimZoneResolver.defaultZone
        }
        return service.resolveZone(
            state: locationManager.administrativeArea,
            locality: locationManager.locality,
            latitude: locationManager.location?.coordinate.latitude,
            longitude: locationManager.location?.coordinate.longitude
        )
    }

    private var times: PrayerTimes {
        if let schedule {
            return schedule.times
        }
        return calculator.calculate(date: now, latitude: latitude, longitude: longitude, timeZone: timeZone)
    }

    private var next: (PrayerName, Date) {
        calculator.nextPrayer(from: now, times: times, latitude: latitude, longitude: longitude, timeZone: timeZone)
    }

    private var locationText: String {
        if let zone = selectedZone {
            return "\(zone.code) \(zone.name)"
        }
        if useDefaultLocation {
            return "Kuala Lumpur (default)"
        }
        return locationManager.placeName ?? "Finding your location..."
    }

    private var sourceText: String {
        if let schedule {
            return schedule.source
        }
        return isLoadingSchedule ? "Memuat jadual JAKIM..." : "Anggaran (kiraan)"
    }

    private var prayerRows: [PrayerRow] {
        [
            PrayerRow(name: .fajr, time: times.fajr),
            PrayerRow(name: .dhuhr, time: times.dhuhr),
            PrayerRow(name: .asr, time: times.asr),
            PrayerRow(name: .maghrib, time: times.maghrib),
            PrayerRow(name: .isha, time: times.isha)
        ]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    header
                    if let message = locationManager.errorMessage, !useDefaultLocation {
                        errorCard(message: message)
                    }
                    prayerList
                    NavigationLink {
                        NearbyPlacesView(locationManager: locationManager, initialCategory: .mosque)
                    } label: {
                        Text("Masjid & Surau")
                    }
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    NavigationLink {
                        NearbyPlacesView(locationManager: locationManager, initialCategory: .petrol)
                    } label: {
                        Text("Stesen Minyak")
                    }
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    notificationRow
                    countdownCard
                }
                .padding()
            }
            .navigationTitle("Solat")
            .onAppear {
                if !useDefaultLocation {
                    locationManager.request()
                }
                Task {
                    await loadSchedule()
                    await prepareNotificationsOnLaunch()
                    SolatApp.scheduleAppRefresh()
                }
            }
            .onReceive(timer) { value in
                let day = Calendar(identifier: .gregorian).component(.day, from: value)
                if lastScheduleDay == 0 {
                    lastScheduleDay = day
                    now = value
                } else if day != lastScheduleDay {
                    lastScheduleDay = day
                    now = value
                    Task { await loadSchedule() }
                } else {
                    now = value
                }
            }
            .onChange(of: locationManager.location?.coordinate.latitude) { _, _ in
                Task { await loadSchedule() }
            }
            .onChange(of: locationManager.location?.coordinate.longitude) { _, _ in
                Task { await loadSchedule() }
            }
            .onChange(of: useDefaultLocation) { _, _ in
                Task { await loadSchedule() }
            }
            .onChange(of: selectedZoneCode) { _, _ in
                Task { await loadSchedule() }
            }
            .onChange(of: notificationsEnabled) { _, newValue in
                Task {
                    if newValue {
                        let status = await NotificationManager.shared.authorizationStatus()
                        if status == .notDetermined {
                            let granted = await NotificationManager.shared.requestPermission()
                            if !granted {
                                await MainActor.run { notificationsEnabled = false }
                                return
                            }
                        } else if status == .denied {
                            await MainActor.run { notificationsEnabled = false }
                            return
                        }
                    }
                    await updateNotifications()
                }
            }
            .sheet(isPresented: $showZonePicker) {
                ZonePickerView(selectedZoneCode: $selectedZoneCode)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(now, format: .dateTime.day().month(.wide).year())
                .font(.title2.weight(.semibold))
            HStack {
                Text(locationText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Tukar Zon") {
                    showZonePicker = true
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            Text(sourceText)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func errorCard(message: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(message)
                .font(.footnote)
            HStack {
                Button("Try Again") {
                    locationManager.request()
                    Task { await loadSchedule() }
                }
                Button("Use Kuala Lumpur") {
                    useDefaultLocation = true
                }
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
    }

    private var prayerList: some View {
        VStack(spacing: 8) {
            ForEach(prayerRows) { row in
                HStack {
                    Text(row.name.displayName)
                        .font(.body.weight(row.name == next.0 ? .semibold : .regular))
                    Spacer()
                    Text(row.time, style: .time)
                        .monospacedDigit()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(row.name == next.0 ? Color.accentColor.opacity(0.15) : Color.clear, in: RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    private var countdownCard: some View {
        VStack(spacing: 4) {
            Text("Next: \(next.0.displayName)")
                .font(.headline)
            Text(timerInterval: now...next.1, countsDown: true)
                .monospacedDigit()
                .font(.title3)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
    }

    private func loadSchedule() async {
        isLoadingSchedule = true
        let zone = activeZone
        let result = await service.schedule(for: now, zone: zone, timeZone: timeZone, latitude: latitude, longitude: longitude)
        await MainActor.run {
            self.schedule = result
            self.isLoadingSchedule = false
        }
        await updateNotifications()
    }

    private func updateNotifications() async {
        let status = await NotificationManager.shared.authorizationStatus()
        await MainActor.run { notificationStatus = status }
        guard notificationsEnabled else {
            await NotificationManager.shared.cancelAll()
            return
        }
        let zone = activeZone
        let tz = timeZone
        let lat = latitude
        let lon = longitude
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz
        let today = cal.startOfDay(for: now)
        var days: [PrayerNotificationEntry] = []
        for offset in 0..<6 {
            guard let dayDate = cal.date(byAdding: .day, value: offset, to: today) else { continue }
            let result = await service.schedule(for: dayDate, zone: zone, timeZone: tz, latitude: lat, longitude: lon)
            let formatter = DateFormatter()
            formatter.calendar = cal
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = tz
            formatter.dateFormat = "yyyy-MM-dd"
            days.append(PrayerNotificationEntry(dateKey: formatter.string(from: dayDate), times: result.times))
        }
        await NotificationManager.shared.scheduleNotifications(days: days, timeZone: tz, enabled: notificationsEnabled)
        SolatApp.scheduleAppRefresh()
    }

    private func prepareNotificationsOnLaunch() async {
        let status = await NotificationManager.shared.authorizationStatus()
        await MainActor.run { notificationStatus = status }
        if status == .notDetermined {
            let didRequest = UserDefaults.standard.bool(forKey: "solat_did_request_notif")
            if !didRequest {
                UserDefaults.standard.set(true, forKey: "solat_did_request_notif")
                let granted = await NotificationManager.shared.requestPermission()
                let newStatus = await NotificationManager.shared.authorizationStatus()
                await MainActor.run { notificationStatus = newStatus }
                if granted {
                    await MainActor.run { notificationsEnabled = true }
                }
            }
        }
        if notificationsEnabled {
            await updateNotifications()
        }
    }

    private var notificationRow: some View {
        HStack {
            Toggle("Peringatan solat", isOn: $notificationsEnabled)
            if notificationStatus == .denied {
                Text("Off in Settings")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct ZonePickerView: View {
    @Binding var selectedZoneCode: String
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    private var filteredZones: [JakimZone] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return JakimZoneResolver.zones }
        return JakimZoneResolver.zones.filter { zone in
            zone.code.lowercased().contains(query) || zone.name.lowercased().contains(query)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button("Guna lokasi GPS") {
                        selectedZoneCode = ""
                        dismiss()
                    }
                }
                Section("Zon JAKIM") {
                    ForEach(filteredZones, id: \.code) { zone in
                        Button {
                            selectedZoneCode = zone.code
                            dismiss()
                        } label: {
                            HStack {
                                Text(zone.code)
                                    .font(.headline)
                                Text(zone.name)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                if selectedZoneCode == zone.code {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.tint)
                                }
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Cari kod atau nama zon")
            .navigationTitle("Pilih Zon")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Tutup") { dismiss() }
                }
            }
        }
    }
}

private struct PrayerRow: Identifiable {
    let name: PrayerName
    let time: Date

    var id: String { name.rawValue }
}

#Preview {
    ContentView()
}
