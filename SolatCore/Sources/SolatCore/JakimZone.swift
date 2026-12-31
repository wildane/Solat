import Foundation

public struct JakimZone: Equatable, Sendable {
    public let code: String
    public let name: String
    public let latitude: Double
    public let longitude: Double

    public init(code: String, name: String, latitude: Double, longitude: Double) {
        self.code = code
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
    }
}

public enum JakimZoneResolver {
    public static let defaultZone = JakimZone(code: "WLY01", name: "Kuala Lumpur, Putrajaya", latitude: 3.1390, longitude: 101.6869)

    // Representative points for common Malaysian zones.
    public static let zones: [JakimZone] = [
        JakimZone(code: "WLY01", name: "Kuala Lumpur, Putrajaya", latitude: 3.1390, longitude: 101.6869),
        JakimZone(code: "WLY02", name: "Labuan", latitude: 5.2831, longitude: 115.2308),
        JakimZone(code: "SGR01", name: "Gombak, Petaling, Sepang, Hulu Langat, Hulu Selangor, Shah Alam", latitude: 3.0738, longitude: 101.5183),
        JakimZone(code: "SGR02", name: "Kuala Selangor, Sabak Bernam", latitude: 3.3417, longitude: 101.2460),
        JakimZone(code: "SGR03", name: "Klang, Kuala Langat", latitude: 2.9936, longitude: 101.4440),
        JakimZone(code: "JHR01", name: "Pulau Aur, Pulau Pemanggil", latitude: 2.4500, longitude: 104.5167),
        JakimZone(code: "JHR02", name: "Johor Bahru, Kota Tinggi, Mersing, Kulai", latitude: 1.4927, longitude: 103.7414),
        JakimZone(code: "JHR03", name: "Kluang, Pontian", latitude: 2.0305, longitude: 103.3169),
        JakimZone(code: "JHR04", name: "Batu Pahat, Muar, Segamat, Gemas Johor, Tangkak", latitude: 2.0440, longitude: 102.5689),
        JakimZone(code: "KDH01", name: "Kota Setar, Kubang Pasu, Pokok Sena", latitude: 6.1184, longitude: 100.3685),
        JakimZone(code: "KDH02", name: "Kuala Muda, Yan, Pendang", latitude: 5.6439, longitude: 100.4890),
        JakimZone(code: "KDH03", name: "Padang Terap, Sik", latitude: 6.2570, longitude: 100.7270),
        JakimZone(code: "KDH04", name: "Baling", latitude: 5.6770, longitude: 100.9170),
        JakimZone(code: "KDH05", name: "Bandar Baharu, Kulim", latitude: 5.3650, longitude: 100.5610),
        JakimZone(code: "KDH06", name: "Langkawi", latitude: 6.3500, longitude: 99.8000),
        JakimZone(code: "KDH07", name: "Gunung Jerai", latitude: 5.7830, longitude: 100.4330),
        JakimZone(code: "KTN01", name: "Bachok, Kota Bharu, Machang, Pasir Mas, Pasir Puteh, Tanah Merah, Tumpat, Kuala Krai, Mukim Chiku", latitude: 6.1254, longitude: 102.2381),
        JakimZone(code: "KTN03", name: "Gua Musang (Daerah Galas Dan Bertam), Jeli, Jajahan Kecil Lojing", latitude: 4.8843, longitude: 101.9682),
        JakimZone(code: "MLK01", name: "Seluruh Negeri Melaka", latitude: 2.1896, longitude: 102.2501),
        JakimZone(code: "NGS01", name: "Tampin, Jempol", latitude: 2.4700, longitude: 102.2300),
        JakimZone(code: "NGS02", name: "Jelebu, Kuala Pilah, Rembau", latitude: 2.7389, longitude: 102.2482),
        JakimZone(code: "NGS03", name: "Port Dickson, Seremban", latitude: 2.7258, longitude: 101.9424),
        JakimZone(code: "PHG01", name: "Pulau Tioman", latitude: 2.7900, longitude: 104.1600),
        JakimZone(code: "PHG02", name: "Kuantan, Pekan, Rompin, Muadzam Shah", latitude: 3.8077, longitude: 103.3260),
        JakimZone(code: "PHG03", name: "Jerantut, Temerloh, Maran, Bera, Chenor, Jengka", latitude: 3.9360, longitude: 102.3620),
        JakimZone(code: "PHG04", name: "Bentong, Lipis, Raub", latitude: 3.5210, longitude: 101.9060),
        JakimZone(code: "PHG05", name: "Genting Sempah, Janda Baik, Bukit Tinggi", latitude: 3.3950, longitude: 101.7800),
        JakimZone(code: "PHG06", name: "Cameron Highlands, Genting Highlands, Bukit Fraser", latitude: 4.4713, longitude: 101.3762),
        JakimZone(code: "PLS01", name: "Kangar, Padang Besar, Arau", latitude: 6.4414, longitude: 100.1986),
        JakimZone(code: "PNG01", name: "Seluruh Negeri Pulau Pinang", latitude: 5.4164, longitude: 100.3327),
        JakimZone(code: "PRK01", name: "Tapah, Slim River, Tanjung Malim", latitude: 3.6930, longitude: 101.5240),
        JakimZone(code: "PRK02", name: "Kuala Kangsar, Sg. Siput, Ipoh, Batu Gajah, Kampar", latitude: 4.5975, longitude: 101.0901),
        JakimZone(code: "PRK03", name: "Lenggong, Pengkalan Hulu, Grik", latitude: 5.4167, longitude: 101.1333),
        JakimZone(code: "PRK04", name: "Temengor, Belum", latitude: 5.5500, longitude: 101.3500),
        JakimZone(code: "PRK05", name: "Kg Gajah, Teluk Intan, Bagan Datuk, Seri Iskandar, Beruas, Parit, Lumut, Sitiawan, Pulau Pangkor", latitude: 4.0224, longitude: 101.0206),
        JakimZone(code: "PRK06", name: "Selama, Taiping, Bagan Serai, Parit Buntar", latitude: 4.8500, longitude: 100.7410),
        JakimZone(code: "PRK07", name: "Bukit Larut", latitude: 4.8620, longitude: 100.7920),
        JakimZone(code: "SBH01", name: "Bahagian Sandakan (Timur), Bukit Garam, Semawang, Temanggong, Tambisan, Bandar Sandakan, Sukau", latitude: 5.8380, longitude: 118.1179),
        JakimZone(code: "SBH02", name: "Beluran, Telupid, Pinangah, Terusan, Kuamut, Bahagian Sandakan (Barat)", latitude: 5.8950, longitude: 117.5550),
        JakimZone(code: "SBH03", name: "Lahad Datu, Silabukan, Kunak, Sahabat, Semporna, Tungku, Bahagian Tawau (Timur)", latitude: 5.0242, longitude: 118.3307),
        JakimZone(code: "SBH04", name: "Bandar Tawau, Balong, Merotai, Kalabakan, Bahagian Tawau (Barat)", latitude: 4.2446, longitude: 117.8912),
        JakimZone(code: "SBH05", name: "Kudat, Kota Marudu, Pitas, Pulau Banggi, Bahagian Kudat", latitude: 6.8831, longitude: 116.8477),
        JakimZone(code: "SBH06", name: "Gunung Kinabalu", latitude: 6.0750, longitude: 116.5580),
        JakimZone(code: "SBH07", name: "Kota Kinabalu, Ranau, Kota Belud, Tuaran, Penampang, Papar, Putatan, Bahagian Pantai Barat", latitude: 5.9804, longitude: 116.0735),
        JakimZone(code: "SBH08", name: "Pensiangan, Keningau, Tambunan, Nabawan, Bahagian Pendalaman (Atas)", latitude: 5.3374, longitude: 116.1605),
        JakimZone(code: "SBH09", name: "Beaufort, Kuala Penyu, Sipitang, Tenom, Long Pasia, Membakut, Weston, Bahagian Pendalaman (Bawah)", latitude: 5.3473, longitude: 115.7455),
        JakimZone(code: "SWK01", name: "Limbang, Lawas, Sundar, Trusan", latitude: 4.7500, longitude: 115.0000),
        JakimZone(code: "SWK02", name: "Miri, Niah, Bekenu, Sibuti, Marudi", latitude: 4.3995, longitude: 113.9914),
        JakimZone(code: "SWK03", name: "Pandan, Belaga, Suai, Tatau, Sebauh, Bintulu", latitude: 3.1710, longitude: 113.0419),
        JakimZone(code: "SWK04", name: "Sibu, Mukah, Dalat, Song, Igan, Oya, Balingian, Kanowit, Kapit", latitude: 2.3000, longitude: 111.8167),
        JakimZone(code: "SWK05", name: "Sarikei, Matu, Julau, Rajang, Daro, Bintangor, Belawai", latitude: 2.1167, longitude: 111.5167),
        JakimZone(code: "SWK06", name: "Lubok Antu, Sri Aman, Roban, Debak, Kabong, Lingga, Engkelili, Betong, Spaoh, Pusa, Saratok", latitude: 1.2400, longitude: 111.4600),
        JakimZone(code: "SWK07", name: "Serian, Simunjan, Samarahan, Sebuyau, Meludam", latitude: 1.1667, longitude: 110.5667),
        JakimZone(code: "SWK08", name: "Kuching, Bau, Lundu, Sematan", latitude: 1.5533, longitude: 110.3592),
        JakimZone(code: "SWK09", name: "Zon Khas (Kampung Patarikan)", latitude: 1.1000, longitude: 110.3000),
        JakimZone(code: "TRG01", name: "Kuala Terengganu, Marang, Kuala Nerus", latitude: 5.3302, longitude: 103.1408),
        JakimZone(code: "TRG02", name: "Besut, Setiu", latitude: 5.7333, longitude: 102.5500),
        JakimZone(code: "TRG03", name: "Hulu Terengganu", latitude: 5.0500, longitude: 103.0000),
        JakimZone(code: "TRG04", name: "Dungun, Kemaman", latitude: 4.7561, longitude: 103.4246)
    ]

    public static func resolve(state: String?, locality: String?, latitude: Double?, longitude: Double?) -> JakimZone {
        let stateText = normalize(state)
        let localityText = normalize(locality)

        if let byName = resolveByName(state: stateText, locality: localityText) {
            return byName
        }
        if let lat = latitude, let lon = longitude {
            return nearest(latitude: lat, longitude: lon)
        }
        return defaultZone
    }

    private static func resolveByName(state: String, locality: String) -> JakimZone? {
        if state.contains("kuala lumpur") || state.contains("putrajaya") || locality.contains("kuala lumpur") || locality.contains("putrajaya") {
            return zone(code: "WLY01")
        }
        if state.contains("labuan") || locality.contains("labuan") {
            return zone(code: "WLY02")
        }
        if state.contains("melaka") || state.contains("malacca") {
            return zone(code: "MLK01")
        }
        if state.contains("pulau pinang") || state.contains("penang") {
            return zone(code: "PNG01")
        }
        if state.contains("perlis") {
            return zone(code: "PLS01")
        }
        if state.contains("selangor") {
            return resolveSelangor(locality: locality)
        }
        if state.contains("negeri sembilan") {
            if locality.contains("tampin") || locality.contains("jempol") { return zone(code: "NGS01") }
            if locality.contains("jelebu") || locality.contains("kuala pilah") || locality.contains("rembau") { return zone(code: "NGS02") }
            return zone(code: "NGS03")
        }
        if state.contains("johor") {
            if locality.contains("johor bahru") || locality.contains("kulai") || locality.contains("kotatinggi") || locality.contains("mersing") { return zone(code: "JHR02") }
            if locality.contains("kluang") || locality.contains("pontian") { return zone(code: "JHR03") }
            if locality.contains("batu pahat") || locality.contains("muar") || locality.contains("segamat") || locality.contains("tangkak") { return zone(code: "JHR04") }
            return zone(code: "JHR02")
        }
        if state.contains("kedah") {
            if locality.contains("langkawi") { return zone(code: "KDH06") }
            if locality.contains("kuala muda") || locality.contains("sungai petani") || locality.contains("yan") || locality.contains("pendang") { return zone(code: "KDH02") }
            if locality.contains("kulim") || locality.contains("bandar baharu") { return zone(code: "KDH05") }
            if locality.contains("baling") { return zone(code: "KDH04") }
            return zone(code: "KDH01")
        }
        if state.contains("kelantan") {
            if locality.contains("gua musang") || locality.contains("jeli") { return zone(code: "KTN03") }
            return zone(code: "KTN01")
        }
        if state.contains("pahang") {
            if locality.contains("kuantan") || locality.contains("pekan") || locality.contains("rompin") { return zone(code: "PHG02") }
            if locality.contains("cameron") || locality.contains("genting highlands") { return zone(code: "PHG06") }
            if locality.contains("temerloh") || locality.contains("jerantut") || locality.contains("maran") || locality.contains("bera") { return zone(code: "PHG03") }
            if locality.contains("bentong") || locality.contains("raub") || locality.contains("lipis") { return zone(code: "PHG04") }
            return zone(code: "PHG02")
        }
        if state.contains("perak") {
            if locality.contains("ipoh") || locality.contains("kuala kangsar") || locality.contains("batu gajah") || locality.contains("kampar") { return zone(code: "PRK02") }
            if locality.contains("taiping") || locality.contains("selama") || locality.contains("parit buntar") { return zone(code: "PRK06") }
            if locality.contains("teluk intan") || locality.contains("lumut") || locality.contains("sitiawan") { return zone(code: "PRK05") }
            if locality.contains("tanjung malim") || locality.contains("tapah") || locality.contains("slim") { return zone(code: "PRK01") }
            return zone(code: "PRK02")
        }
        if state.contains("terengganu") {
            if locality.contains("besut") || locality.contains("setiu") { return zone(code: "TRG02") }
            if locality.contains("kemaman") || locality.contains("dungun") { return zone(code: "TRG04") }
            if locality.contains("hulu terengganu") { return zone(code: "TRG03") }
            return zone(code: "TRG01")
        }
        if state.contains("sabah") {
            if locality.contains("kota kinabalu") || locality.contains("penampang") || locality.contains("putatan") || locality.contains("tuaran") { return zone(code: "SBH07") }
            if locality.contains("sandakan") { return zone(code: "SBH01") }
            if locality.contains("tawau") { return zone(code: "SBH04") }
            return zone(code: "SBH07")
        }
        if state.contains("sarawak") {
            if locality.contains("kuching") { return zone(code: "SWK08") }
            if locality.contains("miri") { return zone(code: "SWK02") }
            if locality.contains("sibu") { return zone(code: "SWK04") }
            if locality.contains("bintulu") { return zone(code: "SWK03") }
            return zone(code: "SWK08")
        }
        return nil
    }

    private static func resolveSelangor(locality: String) -> JakimZone? {
        if locality.contains("klang") || locality.contains("kuala langat") || locality.contains("banting") {
            return zone(code: "SGR03")
        }
        if locality.contains("kuala selangor") || locality.contains("sabak") {
            return zone(code: "SGR02")
        }
        return zone(code: "SGR01")
    }

    private static func nearest(latitude: Double, longitude: Double) -> JakimZone {
        // For outside Malaysia, keep default. The app still works with fallback calculation.
        guard latitude >= 0.5, latitude <= 7.5, longitude >= 99.0, longitude <= 119.5 else {
            return defaultZone
        }
        var best = defaultZone
        var bestDistance = Double.greatestFiniteMagnitude
        for zone in zones {
            let dLat = latitude - zone.latitude
            let dLon = longitude - zone.longitude
            let distance = dLat * dLat + dLon * dLon
            if distance < bestDistance {
                bestDistance = distance
                best = zone
            }
        }
        return best
    }

    private static func zone(code: String) -> JakimZone? {
        zones.first(where: { $0.code == code })
    }

    private static func normalize(_ value: String?) -> String {
        (value ?? "")
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
    }
}
