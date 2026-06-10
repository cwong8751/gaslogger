import SwiftData
import SwiftUI
import AlertToast

struct ActivityShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct ProfileView: View {
    @Environment(\.modelContext) private var context
    @Query private var vehicles: [Vehicle]

    @State private var vehicle: Vehicle? = nil

    // vehicle fields
    @State private var vehicleName = ""
    @State private var make = ""
    @State private var model = ""
    @State private var year = ""
    @State private var vin = ""
    @State private var licensePlate = ""
    @State private var color = ""
    @State private var displacement = ""

    // toast
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // sheetsdb
    @State private var sheetsDBApi: String = UserDefaults.standard.string(forKey: "SheetsDBUrl") ?? ""
    @State private var sheetsDBConnected: Bool = !(UserDefaults.standard.string(forKey: "SheetsDBUrl") ?? "").isEmpty
    @State private var showSheetsDBInstructions: Bool = false

    // cloud backup
    @State private var googleDriveEnabled: Bool = false

    // export / import / clear
    @StateObject private var viewModel = FillUpViewModel()
    @State private var showExportSheet  = false
    @State private var exportURL: URL?  = nil
    @State private var showImportView   = false
    @State private var showClearConfirm = false

    // privacy & about
    @State private var showPrivacyPolicy = false
    @State private var showTermsOfService = false
    @State private var showAbout = false

    @FocusState private var isAnyFieldFocused: Bool

    var body: some View {
        NavigationStack {
            Form {

                // MARK: SheetsDB
                Section(header: Text("SheetsDB")) {
                    Button {
                        showSheetsDBInstructions = true
                    } label: {
                        Label("Learn more about SheetsDB", systemImage: "info.circle")
                            .foregroundColor(.accentColor)
                    }
                    .sheet(isPresented: $showSheetsDBInstructions) {
                        SheetDbInstructionView()
                    }
                    if sheetsDBConnected {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Connected")
                                .foregroundColor(.green)
                            Spacer()
                            Button("Disconnect") {
                                UserDefaults.standard.removeObject(forKey: "SheetsDBUrl")
                                sheetsDBApi = ""
                                sheetsDBConnected = false
                                alertMessage = "SheetsDB disconnected"
                                showAlert = true
                            }
                            .foregroundColor(.red)
                        }
                    } else {
                        TextField("SheetsDB API URL", text: $sheetsDBApi)
                            .autocapitalization(.none)
                            .keyboardType(.URL)

                        Button("Connect") {
                            guard !sheetsDBApi.isEmpty else {
                                alertMessage = "Please enter the API URL"
                                showAlert = true
                                return
                            }
                            guard URL(string: sheetsDBApi) != nil else {
                                alertMessage = "Invalid URL format"
                                showAlert = true
                                return
                            }
                            Task { await connectToSheetsDB() }
                        }
                    }
                }

                // MARK: Cloud Backup
                Section(header: Text("Cloud Backup")) {
                    Toggle("Google Drive", isOn: $googleDriveEnabled)
                        // TODO: implement Google Drive backup
                }

                // MARK: Vehicle Info
                Section(header: Text("Vehicle Info")) {
                    TextField("Vehicle Name", text: $vehicleName)
                        .focused($isAnyFieldFocused)
                    TextField("Make", text: $make)
                        .focused($isAnyFieldFocused)
                    TextField("Model", text: $model)
                        .focused($isAnyFieldFocused)
                    TextField("Year", text: $year)
                        .keyboardType(.numberPad)
                        .focused($isAnyFieldFocused)
                    TextField("VIN (optional)", text: $vin)
                        .focused($isAnyFieldFocused)
                    TextField("License Plate (optional)", text: $licensePlate)
                        .focused($isAnyFieldFocused)
                    TextField("Color (optional)", text: $color)
                        .focused($isAnyFieldFocused)
                    TextField("Displacement (optional)", text: $displacement)
                        .keyboardType(.decimalPad)
                        .focused($isAnyFieldFocused)
                }

                // MARK: Save
                Section {
                    Button("Save") {
                        let yearInt = Int(year) ?? 2000
                        let displacementDouble = Double(displacement) ?? 0.0

                        if vehicleName.isEmpty || make.isEmpty || model.isEmpty || year.isEmpty {
                            alertMessage = "Please fill in Vehicle Name, Make, Model, and Year"
                            showAlert = true
                            return
                        }

                        if let existing = vehicle {
                            existing.vehicleName = vehicleName
                            existing.vehicleMake = make
                            existing.vehicleModel = model
                            existing.vehicleYear = yearInt
                            existing.vehicleVin = vin
                            existing.licensePlate = licensePlate
                            existing.vehicleColor = color
                            existing.vehicleDisplacement = displacementDouble
                        } else {
                            let newVehicle = Vehicle(
                                vehicleName: vehicleName,
                                vehicleMake: make,
                                vehicleModel: model,
                                vehicleYear: yearInt,
                                vehicleVin: vin,
                                licensePlate: licensePlate,
                                vehicleColor: color,
                                vehicleDisplacement: displacementDouble
                            )
                            context.insert(newVehicle)
                            vehicle = newVehicle
                        }

                        alertMessage = "Changes saved"
                        showAlert = true
                    }
                    .foregroundColor(.blue)
                }

                // MARK: Data actions
                Section {
                    Button("Import Data") {
                        showImportView = true
                    }

                    Button("Export Data") {
                        Task {
                            await viewModel.fetchFillUps()
                            if let url = viewModel.exportCSV() {
                                exportURL = url
                                showExportSheet = true
                            }
                        }
                    }

                    Button("Clear All Data") {
                        showClearConfirm = true
                    }
                    .foregroundColor(.red)
                }

                // MARK: Privacy & About
                Section(header: Text("Privacy & About")) {
                    Button("Privacy Policy") { showPrivacyPolicy = true }
                    Button("Terms of Service") { showTermsOfService = true }
                    Button("About") { showAbout = true }
                        .foregroundColor(.primary)
                }
            }
            .navigationTitle("My Profile")
            .scrollDismissesKeyboard(.immediately)
            .onAppear {
                if let v = vehicles.first {
                    vehicle = v
                    vehicleName = v.vehicleName
                    make = v.vehicleMake
                    model = v.vehicleModel
                    year = String(v.vehicleYear)
                    vin = v.vehicleVin
                    licensePlate = v.licensePlate
                    color = v.vehicleColor
                    displacement = String(v.vehicleDisplacement)
                }
            }
            .toast(isPresenting: $showAlert, duration: 2, tapToDismiss: true) {
                AlertToast(type: .regular, title: alertMessage)
            }
            .sheet(isPresented: $showExportSheet) {
                if let url = exportURL { ActivityShareSheet(url: url) }
            }
            .sheet(isPresented: $showImportView) { ImportView() }
            .confirmationDialog(
                "Clear All Data?",
                isPresented: $showClearConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear All Data", role: .destructive) {
                    viewModel.clearLocalData()
                    alertMessage = "All local data has been cleared"
                    showAlert = true
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This action is irreversible and all data will be removed. If you have SheetsDB connected, that data will NOT be removed.")
            }
            .sheet(isPresented: $showPrivacyPolicy) { PrivacyPolicyView() }
            .sheet(isPresented: $showTermsOfService) { TermsOfServiceView() }
            .alert("Gaslogger 2026", isPresented: $showAbout) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    private func connectToSheetsDB() async {
        let requiredKeys = ["id", "total_price", "time", "gallon_per_price",
                            "gallons", "location", "fuel_grade", "swift_uuid", "mileage"]

        let base = sheetsDBApi.hasSuffix("/") ? String(sheetsDBApi.dropLast()) : sheetsDBApi
        guard let keysURL = URL(string: "\(base)/keys") else {
            await MainActor.run {
                alertMessage = "Connection error"
                showAlert = true
            }
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: keysURL)

            guard let http = response as? HTTPURLResponse,
                  (200...299).contains(http.statusCode) else {
                await MainActor.run {
                    alertMessage = "Connection error"
                    showAlert = true
                }
                return
            }

            let returnedKeys = try JSONDecoder().decode([String].self, from: data)

            // Verify every required key is present (order-independent)
            let hasAllKeys = requiredKeys.allSatisfy { returnedKeys.contains($0) }

            await MainActor.run {
                if hasAllKeys {
                    UserDefaults.standard.set(sheetsDBApi, forKey: "SheetsDBUrl")
                    sheetsDBConnected = true
                    alertMessage = "Connected"
                } else {
                    alertMessage = "Connection error"
                }
                showAlert = true
            }
        } catch {
            print("SheetsDB keys check error: \(error)")
            await MainActor.run {
                alertMessage = "Connection error"
                showAlert = true
            }
        }
    }
}

#Preview {
    ProfileView()
}
