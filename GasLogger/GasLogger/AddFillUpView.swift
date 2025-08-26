import SwiftUI
import AlertToast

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
    
    // toast vars
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    @State private var alertType: AlertToast.AlertType = .regular
    
    // sheet db integration
    @StateObject private var viewModel = FillUpViewModel()
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Form {
                    Section(header: Text("Fill-Up Details")) {
                        TextField("Price per Gallon ($)", text: $fillUpPerGallonPriceText)
                            .keyboardType(.decimalPad)
                            .onChange(of: fillUpPerGallonPriceText) { newValue in
                                fillUpPerGallonPriceText = filterNumericInput(newValue)
                                calculateFuelPrice()
                            }
                        
                        TextField("Gallons Filled", text: $fillUpGallonAmountText)
                            .keyboardType(.decimalPad)
                            .onChange(of: fillUpGallonAmountText) { newValue in
                                fillUpGallonAmountText = filterNumericInput(newValue)
                                calculateFuelPrice()
                            }
                        
                        TextField("Mileage (mi)", text: $fillUpMileageText)
                            .keyboardType(.decimalPad)
                            .onChange(of: fillUpMileageText) { newValue in
                                fillUpMileageText = filterNumericInput(newValue)
                            }
                        
                        Picker("Fuel Grade", selection: $fillUpFuelGrade) {
                            ForEach(0..<fuelGradeOptions.count, id: \.self) { index in
                                Text(fuelGradeOptions[index]).tag(index)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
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
                        print("Read from camera tapped")
                    }) {
                        HStack {
                            Text("Read from camera")
                                .fontWeight(.light)
                                .font(.largeTitle)
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "camera.fill")
                                .font(.title)
                                .foregroundColor(.primary)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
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
                                .fontWeight(.light)
                                .font(.largeTitle)
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "fuelpump.fill")
                                .font(.title)
                                .foregroundColor(.primary)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(isFormValid ? Color.green : Color.gray)
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        )
                        .padding([.horizontal, .bottom])
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(!isFormValid) // <-- disable until valid
                }
            }
        }
        .navigationTitle("Add a fill up")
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
