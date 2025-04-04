//
//  AddFillUpView.swift
//  GasLogger
//
//  Created by Carl on 4/2/25.
//
import SwiftUI
import AlertToast

struct AddFillUpView: View {
    // input vars
    @State private var fillUpTotalPrice: Double = 0.0
    @State private var fillUpTime: Date = Date()
    @State private var fillUpPerGallonPrice: Double = 0.0
    @State private var fillUpGallonAmount: Double = 0.0
    @State private var fillUpLocation: String = ""
    @State private var fillUpFuelGrade: Int = 0
    @State private var fillUpMileage: Double = 0.0
    
    // interact vars
    let fuelGradeOptions = ["87", "91", "93", "Diesel"]
    
    // toast vars
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    
    // sheet db integration
    @StateObject private var viewModel = FillUpViewModel()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Form {
                    Section(header: Text("Fill-Up Details")) {
                        TextField("Price per Gallon ($)", text: Binding(
                            get: { String(fillUpPerGallonPrice) },
                            set: { fillUpPerGallonPrice = Double($0) ?? 0.0 }
                        ))
                        .keyboardType(.decimalPad)
                        
                        TextField("Gallons Filled", text: Binding(
                            get: { String(fillUpGallonAmount) },
                            set: { fillUpGallonAmount = Double($0) ?? 0.0 }
                        ))
                        .keyboardType(.decimalPad)
                        
                        //                        TextField("Location", text: $fillUpLocation)
                        TextField("Mileage (mi)", text: Binding(get: {String(fillUpMileage)}, set: {fillUpMileage = Double($0) ?? 0.0 }))
                        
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
                            Text(String(format: "%.2f$", fillUpTotalPrice))
                                .font(.largeTitle)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 8)
                    }
                }
                .onChange(of: fillUpGallonAmount) {
                    calculateFuelPrice()
                }
                .onChange(of: fillUpPerGallonPrice) {
                    calculateFuelPrice()
                }
                .toast(isPresenting: $showAlert, duration: 2, tapToDismiss: true) {
                    AlertToast(type: .regular, title: alertMessage)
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
                        // build a fill up object to put into sheets db
                        // if fillupid = -1, it means we delegate the id to be auto generated later
                        //TODO: fillUpLocation is empty right now because i need to think about what type of location i want to give it
                        let fu = FillUp(fillUpTotalPrice: fillUpTotalPrice, fillUpTime: fillUpTime, fillUpPerGallonPrice: fillUpPerGallonPrice, fillUpGallonAmount: fillUpGallonAmount, fillUpLocation: "", fillUpFuelGrade: fillUpFuelGrade, fillUpMileage: fillUpMileage)
                        
                        if(viewModel.addFillUp(fu: fu)) {
                            alertMessage = "Fill-up added successfully"
                            showAlert = true
                        }
                        else{
                            alertMessage = "Something went wrong. Fill-up not added"
                            showAlert = true
                        }
                        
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
                                .fill(Color.green)
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        )
                        .padding([.horizontal, .bottom])
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .navigationTitle("Add a fill up")
    }
    
    private func calculateFuelPrice() {
        let totalPrice = fillUpPerGallonPrice * fillUpGallonAmount
        fillUpTotalPrice = totalPrice
    }
}

#Preview {
    AddFillUpView()
}
