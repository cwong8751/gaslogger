import SwiftUI
import AlertToast

struct EditFillUpView: View {
    let fillUp: FillUp

    // form fields — pre-populated on appear
    @State private var fillUpPerGallonPriceText: String = ""
    @State private var fillUpGallonAmountText: String = ""
    @State private var fillUpMileageText: String = ""
    @State private var fillUpFuelGrade: Int = 0
    @State private var fillUpTime: Date = Date()
    @State private var fillUpTotalPrice: Double? = nil
    @State private var missedPreviousFillUp: Bool = false

    let fuelGradeOptions = ["87", "91", "93", "Diesel"]

    // toast
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    @State private var alertType: AlertToast.AlertType = .regular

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
                                Text("Updated total:")
                                    .font(.title2)
                                    .fontWeight(.semibold)

                                if let total = fillUpTotalPrice {
                                    Text(String(format: "$%.2f", total))
                                        .font(.largeTitle)
                                        .foregroundColor(.secondary)
                                } else {
                                    Text("$0.00")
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

                    // Save button
                    VStack {
                        Button(action: { validateAndSave() }) {
                            HStack {
                                Text("Save changes")
                                    .fontWeight(.semibold)
                                    .font(.subheadline)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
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
            }
            .navigationTitle("Edit Fill-Up")
            .onAppear { populateFields() }
        }
    }

    // MARK: - Populate from existing fill-up

    private func populateFields() {
        fillUpPerGallonPriceText = String(fillUp.fillUpPerGallonPrice)
        fillUpGallonAmountText   = String(fillUp.fillUpGallonAmount)
        fillUpMileageText        = String(fillUp.fillUpMileage)
        fillUpTime               = fillUp.fillUpTime
        fillUpTotalPrice         = fillUp.fillUpTotalPrice

        // Map fuel grade string back to picker index
        switch fillUp.fillUpFuelGrade {
        case "91":     fillUpFuelGrade = 1
        case "93":     fillUpFuelGrade = 2
        case "Diesel": fillUpFuelGrade = 3
        default:       fillUpFuelGrade = 0   // "87" or unknown
        }
    }

    // MARK: - Validation & save

    private var isFormValid: Bool {
        guard let ppg = Double(fillUpPerGallonPriceText), ppg > 0 else { return false }
        guard let gal = Double(fillUpGallonAmountText), gal > 0 else { return false }
        guard let mi  = Double(fillUpMileageText), mi > 0 else { return false }
        return true
    }

    private func validateAndSave() {
        guard isFormValid else { return }

        let ppg     = Double(fillUpPerGallonPriceText) ?? 0
        let gallons = Double(fillUpGallonAmountText) ?? 0
        let mileage = Double(fillUpMileageText) ?? 0
        let total   = fillUpTotalPrice ?? (ppg * gallons)

        // Build updated FillUp, then restore the original UUID so the
        // record is updated in place rather than duplicated.
        var updated = FillUp(
            fillUpTotalPrice:     total,
            fillUpTime:           fillUpTime,
            fillUpPerGallonPrice: ppg,
            fillUpGallonAmount:   gallons,
            fillUpLocation:       fillUp.fillUpLocation,
            fillUpFuelGrade:      fillUpFuelGrade,
            fillUpMileage:        mileage
        )
        updated.id = fillUp.id   // preserve original UUID

        let success = viewModel.updateFillUp(updated: updated)

        if success {
            alertMessage = "Fill-up updated"
            alertType = .complete(Color.green)
            showAlert = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { dismiss() }
        } else {
            alertMessage = "Failed to save changes"
            alertType = .error(Color.red)
            showAlert = true
        }
    }

    // MARK: - Helpers

    private func calculateFuelPrice() {
        let ppg     = Double(fillUpPerGallonPriceText) ?? 0
        let gallons = Double(fillUpGallonAmountText) ?? 0
        fillUpTotalPrice = ppg * gallons
    }

    private func filterNumericInput(_ input: String) -> String {
        let filtered = input.filter { "0123456789.".contains($0) }
        let parts = filtered.split(separator: ".")
        if parts.count > 2 { return parts[0] + "." + parts[1] }
        return filtered
    }
}

#Preview {
    EditFillUpView(fillUp: FillUp(
        fillUpTotalPrice: 45.23,
        fillUpTime: Date(),
        fillUpPerGallonPrice: 3.459,
        fillUpGallonAmount: 13.08,
        fillUpLocation: "",
        fillUpFuelGrade: 0,
        fillUpMileage: 45231
    ))
}
