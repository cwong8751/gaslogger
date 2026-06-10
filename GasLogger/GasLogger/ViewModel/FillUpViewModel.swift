import Foundation

class FillUpViewModel: ObservableObject {
    @Published var fillUps: [FillUp] = []
    @Published var avgMpg: Double = 0.0

    // MARK: - SheetsDB (optional mirror)

    /// Returns the saved SheetsDB URL, or nil if not configured.
    private var sheetsDBUrl: String? {
        let val = UserDefaults.standard.string(forKey: "SheetsDBUrl") ?? ""
        return val.isEmpty ? nil : val
    }

    // MARK: - Local storage (primary)

    private var localStorageURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("fillups.json")
    }

    private func loadLocalFillUps() -> [FillUp] {
        guard let data = try? Data(contentsOf: localStorageURL) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([FillUp].self, from: data)) ?? []
    }

    private func saveLocalFillUps(_ items: [FillUp]) {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(items) {
            try? data.write(to: localStorageURL, options: .atomic)
        }
    }

    // MARK: - SheetsDB mirror helpers

    /// Mirrors a single fill-up POST to SheetsDB if a URL is configured.
    private func mirrorAddToSheetsDB(_ fu: FillUp) {
        guard let baseUrl = sheetsDBUrl, let url = URL(string: baseUrl) else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = ["data": [
            "id": "INCREMENT",
            "total_price": String(fu.fillUpTotalPrice),
            "time": ISO8601DateFormatter().string(from: fu.fillUpTime),
            "gallon_per_price": String(fu.fillUpPerGallonPrice),
            "gallons": String(fu.fillUpGallonAmount),
            "location": fu.fillUpLocation,
            "fuel_grade": fu.fillUpFuelGrade,
            "swift_uuid": fu.id.uuidString,
            "mileage": String(fu.fillUpMileage)
        ]]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { _, _, error in
            if let error = error {
                print("SheetsDB mirror POST error: \(error)")
            } else {
                print("SheetsDB mirror: fill-up added")
            }
        }.resume()
    }

    /// Mirrors a DELETE to SheetsDB if a URL is configured.
    private func mirrorDeleteFromSheetsDB(fillUpId: UUID) {
        guard let baseUrl = sheetsDBUrl,
              let url = URL(string: "\(baseUrl)/swift_uuid/\(fillUpId.uuidString)") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"

        URLSession.shared.dataTask(with: request) { _, _, error in
            if let error = error {
                print("SheetsDB mirror DELETE error: \(error)")
            } else {
                print("SheetsDB mirror: fill-up deleted")
            }
        }.resume()
    }

    // MARK: - Fetch

    func fetchFillUps() async {
        let items = loadLocalFillUps()
        await MainActor.run { self.fillUps = items }
    }

    // MARK: - Add

    func addFillUp(fu: FillUp) -> Bool {
        // Always write to local storage first
        var items = loadLocalFillUps()
        items.append(fu)
        saveLocalFillUps(items)
        DispatchQueue.main.async { self.fillUps = items }

        // Mirror to SheetsDB if connected
        mirrorAddToSheetsDB(fu)

        return true
    }

    // MARK: - Update

    func updateFillUp(updated: FillUp) -> Bool {
        var items = loadLocalFillUps()
        guard let idx = items.firstIndex(where: { $0.id == updated.id }) else { return false }
        items[idx] = updated
        saveLocalFillUps(items)
        DispatchQueue.main.async { self.fillUps = items }

        // Mirror PATCH to SheetsDB if connected
        mirrorUpdateToSheetsDB(updated)
        return true
    }

    private func mirrorUpdateToSheetsDB(_ fu: FillUp) {
        guard let baseUrl = sheetsDBUrl,
              let url = URL(string: "\(baseUrl)/swift_uuid/\(fu.id.uuidString)") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = ["data": [
            "total_price":     String(fu.fillUpTotalPrice),
            "time":            ISO8601DateFormatter().string(from: fu.fillUpTime),
            "gallon_per_price": String(fu.fillUpPerGallonPrice),
            "gallons":         String(fu.fillUpGallonAmount),
            "location":        fu.fillUpLocation,
            "fuel_grade":      fu.fillUpFuelGrade,
            "mileage":         String(fu.fillUpMileage)
        ]]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { _, _, error in
            if let error = error {
                print("SheetsDB mirror PATCH error: \(error)")
            } else {
                print("SheetsDB mirror: fill-up updated")
            }
        }.resume()
    }

    // MARK: - Delete

    func deleteFillUp(fillUpId: UUID) {
        // Always remove from local storage first
        var items = loadLocalFillUps()
        items.removeAll { $0.id == fillUpId }
        saveLocalFillUps(items)
        DispatchQueue.main.async { self.fillUps = items }

        // Mirror to SheetsDB if connected
        mirrorDeleteFromSheetsDB(fillUpId: fillUpId)
    }

    // MARK: - Import (overwrites all local data)

    func importFillUps(_ items: [FillUp]) {
        saveLocalFillUps(items)
        DispatchQueue.main.async { self.fillUps = items }
    }

    // MARK: - MPG

    func calcMpg() {
        var tempAvg: Double = 0.0
        var validCount: Int = 0

        for index in 1..<fillUps.count {
            let cur = fillUps[index]
            let prev = fillUps[index - 1]
            let miles = cur.fillUpMileage - prev.fillUpMileage
            let gallons = cur.fillUpGallonAmount
            if gallons > 0 && miles > 0 {
                tempAvg += miles / gallons
                validCount += 1
            }
        }

        avgMpg = validCount > 0 ? tempAvg / Double(validCount) : 0.0
    }

    // MARK: - Clear local data (does NOT touch SheetsDB)

    func clearLocalData() {
        saveLocalFillUps([])
        DispatchQueue.main.async { self.fillUps = [] }
        print("Local data cleared (SheetsDB untouched)")
    }

    // MARK: - Export CSV

    /// Writes all fill-ups to a temp CSV and returns the URL.
    /// Filename format: gaslogger_export_ddmmyy.csv
    func exportCSV() -> URL? {
        let dateTag = {
            let f = DateFormatter()
            f.dateFormat = "ddMMyy"
            return f.string(from: Date())
        }()
        let filename = "gaslogger_export_\(dateTag).csv"

        var lines = ["swift_uuid,total_price,time,gallon_per_price,gallons,location,fuel_grade,mileage"]
        let isoFormatter = ISO8601DateFormatter()
        for fu in fillUps {
            lines.append([
                fu.id.uuidString,
                String(fu.fillUpTotalPrice),
                isoFormatter.string(from: fu.fillUpTime),
                String(fu.fillUpPerGallonPrice),
                String(fu.fillUpGallonAmount),
                "\"\(fu.fillUpLocation)\"",
                fu.fillUpFuelGrade,
                String(fu.fillUpMileage)
            ].joined(separator: ","))
        }

        let csv = lines.joined(separator: "\n")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try? csv.write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}
