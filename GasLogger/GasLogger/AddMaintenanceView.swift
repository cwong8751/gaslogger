//
//  AddMaintenanceView.swift
//  GasLogger
//
//  Created by Carl on 4/2/25.
//

import SwiftUI

struct AddMaintenanceView: View {
    // Input vars for Maintenance
    @State private var maintenanceDuration: String = ""
    @State private var maintenanceItem: String = ""
    @State private var maintenancePrice: String = ""
    @State private var maintenanceId: String = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Form {
                    Section(header: Text("Maintenance Details")) {
                        TextField("Maintenance Item", text: $maintenanceItem)

                        TextField("Duration (e.g. 2 hours, 1 day)", text: $maintenanceDuration)

                        TextField("Price ($)", text: $maintenancePrice)
                            .keyboardType(.decimalPad)
                    }

                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Entered Details:")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)
                            Text(maintenanceItem)
                                .font(.largeTitle)
                            Text(maintenanceDuration)
                                .font(.largeTitle)
                            Text(maintenancePrice + "$")
                                .font(.largeTitle)
                        }
                        .font(.body)
                        .foregroundColor(.secondary)
                        .padding(.vertical, 8)
                    }
                }

                VStack {
                    Button(action: {
                        print("Button tapped!")
                    }) {
                        HStack {
                            Text("Add Maintenance")
                                .fontWeight(.light)
                                .font(.largeTitle)
                                .foregroundColor(.primary)

                            Spacer()

                            Image(systemName: "wrench.and.screwdriver.fill")
                                .font(.title)
                                .foregroundColor(.primary)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.yellow)
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        )
                        .padding([.horizontal, .bottom])
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
}

#Preview {
    AddMaintenanceView()
}
