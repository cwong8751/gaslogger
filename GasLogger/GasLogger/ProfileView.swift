//
//  ProfileView.swift
//  GasLogger
//
//  Created by Carl on 4/2/25.
//

import SwiftUI
import SwiftData

struct ProfileView: View {
    @State private var vehicleName = ""
    @State private var make = ""
    @State private var model = ""
    @State private var year = ""
    @State private var vin = ""
    @State private var licensePlate = ""
    @State private var color = ""
    @State private var displacement = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Vehicle Info")) {
                    TextField("Vehicle Name", text: $vehicleName)
                    TextField("Make", text: $make)
                    TextField("Model", text: $model)
                    TextField("Year", text: $year)
                    TextField("VIN", text: $vin)
                    TextField("License Plate", text: $licensePlate)
                    TextField("Color", text: $color)
                    TextField("Displacement", text: $displacement)
                }

                Section {
                    Button("Save") {
                        // Handle save logic here
                        print("Saved")
                    }
                    .foregroundColor(.blue)
                }

                Section {
                    Button("Export Data") {
                        // Handle export logic here
                        print("Exporting...")
                    }

                    Button("Clear All Data") {
                        vehicleName = ""
                        make = ""
                        model = ""
                        year = ""
                        vin = ""
                        licensePlate = ""
                        color = ""
                        displacement = ""
                    }
                    .foregroundColor(.red)

                    Button("Start Over") {
                        // Reset the form or reload default values
                        vehicleName = ""
                        make = ""
                        model = ""
                        year = ""
                        vin = ""
                        licensePlate = ""
                        color = ""
                        displacement = ""
                    }
                    .foregroundColor(.orange)
                }
            }
        }
    }
}

#Preview {
    ProfileView()
}
