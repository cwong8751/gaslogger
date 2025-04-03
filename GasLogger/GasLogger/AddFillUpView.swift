//
//  AddFillUpView.swift
//  GasLogger
//
//  Created by Carl on 4/2/25.
//
import SwiftUI

struct AddFillUpView: View {
    // input vars
    @State private var fillUpId: String = ""
    @State private var fillUpTotalPrice: Double = 0.0
    @State private var fillUpTime: Date = Date()
    @State private var fillUpPerGallonPrice: Double = 0.0
    @State private var fillUpGallonAmount: Double = 0.0
    @State private var fillUpLocation: String = ""
    @State private var fillUpFuelGrade: Int = 0

    // interact vars
    let fuelGradeOptions = ["87", "91", "93", "Diesel"]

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

                        TextField("Location", text: $fillUpLocation)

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
                        calculateFuelPrice()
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
    }

    private func calculateFuelPrice() {
        let totalPrice = fillUpPerGallonPrice * fillUpGallonAmount
        fillUpTotalPrice = totalPrice
    }
}

#Preview {
    AddFillUpView()
}
