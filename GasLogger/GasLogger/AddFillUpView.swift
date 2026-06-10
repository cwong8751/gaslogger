import SwiftUI
import AlertToast
import Vision

// MARK: - Camera picker wrapper

struct CameraPicker: UIViewControllerRepresentable {
    @Binding var capturedImage: UIImage?
    @Binding var isPresented: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker

        init(_ parent: CameraPicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.capturedImage = image
                // TODO: image for further processing
            }
            parent.isPresented = false
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.isPresented = false
        }
    }
}

struct AddFillUpView: View {
    // input vars (use String for text fields)
    @State private var fillUpTotalPrice: Double?
    @State private var fillUpTime: Date = Date()
    @State private var fillUpPerGallonPriceText: String = ""
    @State private var fillUpGallonAmountText: String = ""
    @State private var fillUpMileageText: String = ""
    @State private var fillUpLocation: String = ""
    @State private var fillUpFuelGrade: Int = 0

    // interact vars
    let fuelGradeOptions = ["87", "91", "93", "Diesel"]
    @State private var missedPreviousFillUp: Bool = false

    // camera vars
    @State private var showCameraPrompt: Bool = false
    @State private var showCamera: Bool = false
    @State private var capturedImage: UIImage? = nil

    // processing state
    @State private var isProcessing: Bool = false
    @State private var processingStatus: String = ""
    
    // toast vars
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    @State private var alertType: AlertToast.AlertType = .regular
    
    // sheet db integration
    @StateObject private var viewModel = FillUpViewModel()
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
            VStack(spacing: 0) {
                Form {
                    Section(header: Text("Fill-Up Details")) {
                        LabeledContent("Price per Gallon") {
                            TextField("$0.000", text: $fillUpPerGallonPriceText)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .onChange(of: fillUpPerGallonPriceText) { newValue in
                                    fillUpPerGallonPriceText = filterNumericInput(newValue)
                                    calculateFuelPrice()
                                }
                        }

                        LabeledContent("Gallons Filled") {
                            TextField("0.000 gal", text: $fillUpGallonAmountText)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .onChange(of: fillUpGallonAmountText) { newValue in
                                    fillUpGallonAmountText = filterNumericInput(newValue)
                                    calculateFuelPrice()
                                }
                        }

                        LabeledContent("Odometer") {
                            TextField("0 mi", text: $fillUpMileageText)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .onChange(of: fillUpMileageText) { newValue in
                                    fillUpMileageText = filterNumericInput(newValue)
                                }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Fuel Grade")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Picker("Fuel Grade", selection: $fillUpFuelGrade) {
                                ForEach(0..<fuelGradeOptions.count, id: \.self) { index in
                                    Text(fuelGradeOptions[index]).tag(index)
                                }
                            }
                            .pickerStyle(SegmentedPickerStyle())
                        }
                        .padding(.vertical, 4)

                        DatePicker(
                            "Date & Time",
                            selection: $fillUpTime,
                            displayedComponents: [.date, .hourAndMinute]
                        )

                        Toggle("Missed previous fill-up", isOn: $missedPreviousFillUp)
                    }
                    
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Your current fill-up:")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            if let total = fillUpTotalPrice {
                                Text(String(format: "%.2f$", total))
                                    .font(.largeTitle)
                                    .foregroundColor(.secondary)
                            } else {
                                Text("0.00$")
                                    .font(.largeTitle)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
                .toast(isPresenting: $showAlert, duration: 2, tapToDismiss: true) {
                    AlertToast(type: alertType, title: alertMessage)
                }
                
                VStack {
                    Button(action: {
                        showCameraPrompt = true
                    }) {
                        HStack {
                            Text("Read from camera")
                                .fontWeight(.semibold)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "camera.fill")
                                .font(.subheadline)
                                .foregroundColor(.primary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.blue)
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        )
                        .padding([.horizontal, .bottom])
                    }
                    .buttonStyle(PlainButtonStyle())

                    Button(action: {
                        validateAndSave()
                    }) {
                        HStack {
                            Text("Add fill up")
                                .fontWeight(.semibold)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "fuelpump.fill")
                                .font(.subheadline)
                                .foregroundColor(.primary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(isFormValid ? Color.green : Color.gray)
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        )
                        .padding([.horizontal, .bottom])
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(!isFormValid)
                }
            }
            .disabled(isProcessing)

            // Processing overlay
            if isProcessing {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                    Text(processingStatus)
                        .foregroundColor(.white)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(28)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color(.systemGray2).opacity(0.85)))
            }

            } // ZStack
        }
        .navigationTitle("Add a fill up")
        .confirmationDialog(
            "Point the camera at the gas pump or the receipt and take a photo.",
            isPresented: $showCameraPrompt,
            titleVisibility: .visible
        ) {
            Button("Open Camera") { showCamera = true }
            Button("Cancel", role: .cancel) {}
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker(capturedImage: $capturedImage, isPresented: $showCamera)
                .ignoresSafeArea()
        }
        .onChange(of: capturedImage) { image in
            guard let image else { return }

            Task {
                await uploadToBlobThenAnalyze(image)
            }
        }
    }
    
    // MARK: - Backend image analysis

    struct AnalyzeResponse: Decodable {
        let type: String?           // "pump" | "receipt" | null
        let gallons: Double?
        let pricePerGallon: Double?
        let totalSale: Double?
        let time: String?           // raw time string from the image, if present

        enum CodingKeys: String, CodingKey {
            case type
            case gallons
            case pricePerGallon = "price_per_gallon"
            case totalSale      = "total_sale"
            case time
        }
    }

    // MARK: - Blob upload token response

    private struct UploadTokenResponse: Decodable {
        let token: String
    }

    // MARK: - Blob upload result

    private struct BlobPutResponse: Decodable {
        let url: String
    }

    // MARK: - Step 0: orchestrator called from .onChange

    /// Fetches a write token from the backend, PUTs the image directly to Vercel Blob,
    /// then triggers analysis with the resulting public URL.
    private func uploadToBlobThenAnalyze(_ image: UIImage) async {
        await MainActor.run {
            isProcessing = true
            processingStatus = "Uploading image…"
        }

        do {
            let blobURL = try await uploadDirectlyToBlob(image)
            print("Image live at: \(blobURL)")

            await MainActor.run { processingStatus = "Analysing image…" }
            await analyzeImageWithBackend(imageURL: blobURL)
        } catch {
            print("Upload pipeline error: \(error)")
            await MainActor.run {
                alertMessage = "Failed to upload image"
                alertType = .error(Color.red)
                showAlert = true
            }
        }

        await MainActor.run {
            isProcessing = false
            processingStatus = ""
        }
    }

    // MARK: - Step 1: get token → PUT directly to Vercel Blob

    /// POSTs to /api/upload to obtain a write token, then PUTs the JPEG
    /// directly to https://blob.vercel-storage.com. Returns the public URL.
    private func uploadDirectlyToBlob(_ image: UIImage) async throws -> String {
        // 1a. Fetch the write token from the backend
        guard let tokenEndpoint = URL(string: "https://gaslogger-backend.vercel.app/api/upload") else {
            throw URLError(.badURL)
        }
        var tokenRequest = URLRequest(url: tokenEndpoint)
        tokenRequest.httpMethod = "POST"
        tokenRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        tokenRequest.httpBody = try JSONSerialization.data(withJSONObject: [:])

        let (tokenData, tokenResp) = try await URLSession.shared.data(for: tokenRequest)
        guard let tokenHttp = tokenResp as? HTTPURLResponse,
              (200...299).contains(tokenHttp.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        print("upload token status: ", tokenHttp.statusCode)
        print(String(data: tokenData, encoding: .utf8) ?? "no body")
        
        let writeToken = try JSONDecoder().decode(UploadTokenResponse.self, from: tokenData).token

        // 1b. PUT the JPEG directly to Vercel Blob
        guard let imageData = image.jpegData(compressionQuality: 0.85) else {
            throw URLError(.cannotCreateFile)
        }
        let filename = "fillup_\(UUID().uuidString).jpg"
        guard let blobEndpoint = URL(string: "https://blob.vercel-storage.com/\(filename)") else {
            throw URLError(.badURL)
        }

        var putRequest = URLRequest(url: blobEndpoint)
        putRequest.httpMethod = "PUT"
        putRequest.setValue("Bearer \(writeToken)", forHTTPHeaderField: "Authorization")
        putRequest.setValue("image/jpeg", forHTTPHeaderField: "Content-Type")
        putRequest.setValue("ivvqgbdsypko4o0i", forHTTPHeaderField: "x-vercel-blob-store-id")
        putRequest.httpBody = imageData

        let (putData, putResp) = try await URLSession.shared.data(for: putRequest)
        guard let putHttp = putResp as? HTTPURLResponse,
              (200...299).contains(putHttp.statusCode) else {
            let body = String(data: putData, encoding: .utf8) ?? "<unreadable>"
            print("Blob PUT error: \(body)")
            throw URLError(.badServerResponse)
        }

        let blobResult = try JSONDecoder().decode(BlobPutResponse.self, from: putData)
        return blobResult.url
    }

    // MARK: - Step 2: send blob URL to /api/analyze

    private func analyzeImageWithBackend(imageURL: String) async {
        guard let analyzeURL = URL(string: "https://gaslogger-backend.vercel.app/api/analyze") else {
            print("Invalid analyze URL")
            return
        }

        do {
            var request = URLRequest(url: analyzeURL)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: ["image_url": imageURL])

            let (data, urlResponse) = try await URLSession.shared.data(for: request)

            guard let httpResponse = urlResponse as? HTTPURLResponse else {
                throw URLError(.badServerResponse)
            }
            
            print("upload token status: ", httpResponse.statusCode)
            print(String(data: data, encoding: .utf8) ?? "no body")
            
            print("Analyze status: \(httpResponse.statusCode)")

            guard (200...299).contains(httpResponse.statusCode) else {
                let body = String(data: data, encoding: .utf8) ?? "<unreadable>"
                print("Analyze error body: \(body)")
                await MainActor.run {
                    alertMessage = "Server error (\(httpResponse.statusCode))"
                    alertType = .error(Color.red)
                    showAlert = true
                }
                return
            }

            // The top-level response wraps the JSON schema output in "result"
            struct BackendWrapper: Decodable { let result: String }
            let wrapper = try JSONDecoder().decode(BackendWrapper.self, from: data)
            guard let resultData = wrapper.result.data(using: .utf8) else { throw URLError(.cannotParseResponse) }
            let response = try JSONDecoder().decode(AnalyzeResponse.self, from: resultData)
            print("Analyze response: \(response)")

            let hasUsableData = response.gallons != nil
                             || response.pricePerGallon != nil
                             || response.totalSale != nil

            guard hasUsableData else {
                await MainActor.run {
                    alertMessage = "Not able to identify"
                    alertType = .error(Color.red)
                    showAlert = true
                }
                return
            }

            await MainActor.run {
                if let gallons = response.gallons {
                    fillUpGallonAmountText = String(gallons)
                }
                if let ppg = response.pricePerGallon {
                    fillUpPerGallonPriceText = String(ppg)
                }
                if let total = response.totalSale {
                    fillUpTotalPrice = total
                }
                calculateFuelPrice()

                let sourceLabel = response.type ?? "image"
                alertMessage = "Filled from \(sourceLabel) – please verify"
                alertType = .complete(Color.green)
                showAlert = true
            }

        } catch {
            print("Analyze error: \(error)")
            await MainActor.run {
                alertMessage = "Failed to analyse image"
                alertType = .error(Color.red)
                showAlert = true
            }
        }
    }

    // MARK: - Validation Helpers
    
    private var isFormValid: Bool {
        guard let perGallon = Double(fillUpPerGallonPriceText), perGallon > 0 else { return false }
        guard let gallons = Double(fillUpGallonAmountText), gallons > 0 else { return false }
        guard let mileage = Double(fillUpMileageText), mileage > 0 else { return false }
        return true
    }
    
    private func calculateFuelPrice() {
        let perGallon = Double(fillUpPerGallonPriceText) ?? 0
        let gallons = Double(fillUpGallonAmountText) ?? 0
        fillUpTotalPrice = perGallon * gallons
    }
    
    private func filterNumericInput(_ input: String) -> String {
        let filtered = input.filter { "0123456789.".contains($0) }
        let parts = filtered.split(separator: ".")
        if parts.count > 2 {
            return parts[0] + "." + parts[1]
        }
        return filtered
    }
    
    private func validateAndSave() {
        guard isFormValid else {
            showValidationError("Please fill all fields with valid numbers.")
            return
        }
        
        let perGallon = Double(fillUpPerGallonPriceText) ?? 0
        let gallons = Double(fillUpGallonAmountText) ?? 0
        let mileage = Double(fillUpMileageText) ?? 0
        
        let fu = FillUp(
            fillUpTotalPrice: fillUpTotalPrice!,
            fillUpTime: fillUpTime,
            fillUpPerGallonPrice: perGallon,
            fillUpGallonAmount: gallons,
            fillUpLocation: fillUpLocation,
            fillUpFuelGrade: fillUpFuelGrade,
            fillUpMileage: mileage
        )
        
        if viewModel.addFillUp(fu: fu) {
            alertMessage = "Fill-up added successfully"
            showAlert = true
            alertType = .complete(Color.green)
            resetFields()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    dismiss()
                }
        } else {
            showValidationError("Something went wrong. Fill-up not added.")
            alertType = .error(Color.red)
            alertMessage = "Something went wrong. Fill-up not added."
            showAlert = true
        }
    }
    
    private func showValidationError(_ message: String) {
        alertMessage = message
        showAlert = true
    }
    
    private func resetFields() {
        fillUpPerGallonPriceText = ""
        fillUpGallonAmountText = ""
        fillUpMileageText = ""
        fillUpFuelGrade = 0
        fillUpTotalPrice = nil
    }
}

#Preview {
    AddFillUpView()
}
