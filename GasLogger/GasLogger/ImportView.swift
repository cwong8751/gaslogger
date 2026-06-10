import SwiftUI
import UniformTypeIdentifiers
import AlertToast

// MARK: - Document picker wrapper

struct CSVDocumentPicker: UIViewControllerRepresentable {
    let onPick: (URL) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(
            forOpeningContentTypes: [.commaSeparatedText, .plainText],
            asCopy: true
        )
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: CSVDocumentPicker
        init(_ parent: CSVDocumentPicker) { self.parent = parent }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            parent.onPick(url)
        }
    }
}

// MARK: - Import errors

private enum ImportError: LocalizedError {
    case emptyFile
    case missingColumn(String)
    case missingValue(field: String, row: Int)
    case invalidNumber(field: String, row: Int)
    case invalidDate(row: Int)

    var errorDescription: String? {
        switch self {
        case .emptyFile:
            return "The file is empty."
        case .missingColumn(let f):
            return "Missing required column: \"\(f)\"."
        case .missingValue(let f, let r):
            return "Row \(r): empty value for required field \"\(f)\"."
        case .invalidNumber(let f, let r):
            return "Row \(r): could not read a number from field \"\(f)\"."
        case .invalidDate(let r):
            return "Row \(r): could not parse the \"time\" field as an ISO 8601 date."
        }
    }
}

// MARK: - Main view

struct ImportView: View {
    @StateObject private var viewModel = FillUpViewModel()
    @Environment(\.dismiss) private var dismiss

    @State private var showFilePicker  = false
    @State private var showAlert       = false
    @State private var alertMessage    = ""
    @State private var alertType: AlertToast.AlertType = .regular
    @State private var isImporting     = false
    @State private var importedCount   = 0

    private let requiredFields = [
        "total_price", "time", "gallon_per_price",
        "gallons", "fuel_grade", "mileage"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {

                        // Instructions card
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Accepted format", systemImage: "doc.text")
                                .font(.headline)

                            Text("GasLogger accepts **CSV** files. Your file must contain the following columns:")
                                .fixedSize(horizontal: false, vertical: true)

                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(requiredFields, id: \.self) { field in
                                    HStack(spacing: 8) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                            .font(.caption)
                                        Text(field)
                                            .font(.system(.subheadline, design: .monospaced))
                                    }
                                }
                            }

                            Text("Every row must have a non-empty value for each column. If any value is missing, the import will be aborted.")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)

                            Divider()

                            Label("Warning", systemImage: "exclamationmark.triangle.fill")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.orange)

                            Text("Once imported, **all your current data will be overwritten** and cannot be recovered.")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray6))
                                .shadow(color: .black.opacity(0.07), radius: 4, x: 0, y: 2)
                        )

                        // Select file button
                        Button(action: { showFilePicker = true }) {
                            HStack {
                                Text("Select file")
                                    .fontWeight(.semibold)
                                    .font(.subheadline)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "folder.badge.plus")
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
                        }
                        .buttonStyle(PlainButtonStyle())
                        .disabled(isImporting)
                    }
                    .padding()
                }

                // Processing overlay
                if isImporting {
                    Color.black.opacity(0.35).ignoresSafeArea()
                    VStack(spacing: 16) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.5)
                        Text("Importing…")
                            .foregroundColor(.white)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .padding(28)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color(.systemGray2).opacity(0.85)))
                }
            }
            .navigationTitle("Import Data")
            .navigationBarTitleDisplayMode(.inline)
            .toast(isPresenting: $showAlert, duration: 3, tapToDismiss: true) {
                AlertToast(type: alertType, title: alertMessage)
            }
            .sheet(isPresented: $showFilePicker) {
                CSVDocumentPicker { url in
                    Task { await handlePickedFile(url) }
                }
            }
        }
    }

    // MARK: - File handling

    private func handlePickedFile(_ url: URL) async {
        await MainActor.run { isImporting = true }

        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            let items   = try parseCSV(content)

            viewModel.importFillUps(items)

            await MainActor.run {
                isImporting   = false
                importedCount = items.count
                alertMessage  = "Successfully imported \(items.count) fill-up\(items.count == 1 ? "" : "s")"
                alertType     = .complete(Color.green)
                showAlert     = true
            }
        } catch let err as ImportError {
            await MainActor.run {
                isImporting  = false
                alertMessage = err.errorDescription ?? "Import failed"
                alertType    = .error(Color.red)
                showAlert    = true
            }
        } catch {
            await MainActor.run {
                isImporting  = false
                alertMessage = "Could not read file: \(error.localizedDescription)"
                alertType    = .error(Color.red)
                showAlert    = true
            }
        }
    }

    // MARK: - CSV parser

    private func parseCSV(_ raw: String) throws -> [FillUp] {
        // Normalise line endings, drop blank lines
        let lines = raw
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        guard !lines.isEmpty else { throw ImportError.emptyFile }

        // Parse headers (case-insensitive)
        let rawHeaders = splitCSVLine(lines[0]).map { $0.lowercased() }
        // Accept "per_gallon_price" as an alias for "gallon_per_price"
        let headers = rawHeaders.map { $0 == "per_gallon_price" ? "gallon_per_price" : $0 }

        // Validate required columns exist
        for field in requiredFields {
            guard headers.contains(field) else { throw ImportError.missingColumn(field) }
        }

        // Build column index map
        var idx: [String: Int] = [:]
        for (i, h) in headers.enumerated() { idx[h] = i }

        let dateParser = ISO8601DateFormatter()
        var result: [FillUp] = []

        for (offset, line) in lines.dropFirst().enumerated() {
            let row    = offset + 2   // human-readable row number (1-indexed, +1 for header)
            let fields = splitCSVLine(line)

            // Validate all required fields have non-empty values
            for field in requiredFields {
                let colIdx = idx[field]!
                let value  = colIdx < fields.count ? fields[colIdx] : ""
                guard !value.isEmpty else { throw ImportError.missingValue(field: field, row: row) }
            }

            // Parse numeric fields
            let totalPriceStr = fields[idx["total_price"]!]
            let ppgStr        = fields[idx["gallon_per_price"]!]
            let gallonsStr    = fields[idx["gallons"]!]
            let mileageStr    = fields[idx["mileage"]!]
            let timeStr       = fields[idx["time"]!]
            let gradeStr      = fields[idx["fuel_grade"]!]

            guard let totalPrice = Double(totalPriceStr) else {
                throw ImportError.invalidNumber(field: "total_price", row: row)
            }
            guard let ppg = Double(ppgStr) else {
                throw ImportError.invalidNumber(field: "gallon_per_price", row: row)
            }
            guard let gallons = Double(gallonsStr) else {
                throw ImportError.invalidNumber(field: "gallons", row: row)
            }
            guard let mileage = Double(mileageStr) else {
                throw ImportError.invalidNumber(field: "mileage", row: row)
            }
            guard let date = dateParser.date(from: timeStr) else {
                throw ImportError.invalidDate(row: row)
            }

            let location = idx["location"].flatMap {
                $0 < fields.count ? fields[$0] : nil
            } ?? ""

            let gradeInt: Int
            switch gradeStr {
            case "91":     gradeInt = 1
            case "93":     gradeInt = 2
            case "Diesel": gradeInt = 3
            default:       gradeInt = 0
            }

            var fu = FillUp(
                fillUpTotalPrice:     totalPrice,
                fillUpTime:           date,
                fillUpPerGallonPrice: ppg,
                fillUpGallonAmount:   gallons,
                fillUpLocation:       location,
                fillUpFuelGrade:      gradeInt,
                fillUpMileage:        mileage
            )

            // Preserve original UUID if the CSV contains one
            if let uuidIdx = idx["swift_uuid"],
               uuidIdx < fields.count,
               let uuid = UUID(uuidString: fields[uuidIdx]) {
                fu.id = uuid
            }

            result.append(fu)
        }

        return result
    }

    // MARK: - CSV line splitter (handles quoted fields)

    private func splitCSVLine(_ line: String) -> [String] {
        var result:   [String] = []
        var current:  String   = ""
        var inQuotes: Bool     = false

        for ch in line {
            switch ch {
            case "\"":
                inQuotes.toggle()
            case "," where !inQuotes:
                result.append(current.trimmingCharacters(in: .whitespaces))
                current = ""
            default:
                current.append(ch)
            }
        }
        result.append(current.trimmingCharacters(in: .whitespaces))
        return result
    }
}

#Preview { ImportView() }
