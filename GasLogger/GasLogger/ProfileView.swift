//
//  ProfileView.swift
//  GasLogger
//
//  Created by Carl on 4/2/25.
//import SwiftUI
import SwiftData
import SwiftUI
import AlertToast

struct ProfileView: View {
    @Environment(\.modelContext) private var context
    @Query private var vehicles: [Vehicle]  // Expecting 0 or 1
    
    @State private var vehicle: Vehicle? = nil
    
    // define state vars
    @State private var vehicleName = ""
    @State private var make = ""
    @State private var model = ""
    @State private var year = ""
    @State private var vin = ""
    @State private var licensePlate = ""
    @State private var color = ""
    @State private var displacement = ""
    
    // define toast vars
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    
    // define api vars
    @State private var sheetsDBApi: String = UserDefaults.standard.string(forKey: "SheetsDBUrl") ?? ""
    @State private var sheetsDBStatus: Bool = false
    
    var body: some View {
        NavigationStack {
            Form {
                
                Section (header: Text("Cloud Storage")){
                    //                    Text("Connected: \(sheetsDBStatus)")
                    //                        .foregroundColor(sheetsDBStatus ? Color.green : Color.yellow)
                    //                        .fontWeight(.bold)
                    
                    TextField("SheetsDB API: ", text: $sheetsDBApi)
                    
                    Button("Connect") {
                        // stupid check first
                        if(sheetsDBApi.isEmpty) {
                            alertMessage = "Please fill in all fields"
                            showAlert = true
                        }
                        
                        guard let url = URL(string: sheetsDBApi), UIApplication.shared.canOpenURL(url) else {
                            alertMessage = "Invalid URL format"
                            showAlert = true
                            return
                        }
                        
                        validateSheetsDbUrl(sheetsDBApi) { isValid in
                                DispatchQueue.main.async {
                                    if isValid {
                                        UserDefaults.standard.set(sheetsDBApi, forKey: "SheetsDBUrl")
                                        alertMessage = "SheetsDB URL is valid and saved"
                                    } else {
                                        alertMessage = "SheetsDB URL is invalid or unreachable"
                                    }
                                    showAlert = true
                                }
                            }
                    }
                }
                
                Section(header: Text("Vehicle Info")) {
                    TextField("Vehicle Name", text: $vehicleName)
                    TextField("Make", text: $make)
                    TextField("Model", text: $model)
                    TextField("Year", text: $year)
                        .keyboardType(.numberPad)
                    TextField("VIN", text: $vin)
                    TextField("License Plate", text: $licensePlate)
                    TextField("Color", text: $color)
                    TextField("Displacement", text: $displacement)
                        .keyboardType(.decimalPad)
                }
                
                Section {
                    Button("Save") {
                        let yearInt = Int(year) ?? 2000
                        let displacementDouble = Double(displacement) ?? 0.0
                        
                        // stupid check
                        if(vehicleName.isEmpty || make.isEmpty || model.isEmpty || year.isEmpty || vin.isEmpty || licensePlate.isEmpty || color.isEmpty || displacement.isEmpty){
                            alertMessage = "Please fill in all fields"
                            showAlert = true
                            print("passed stupidity check")
                            return
                        }
                        
                        // check if there is a existing vehicle or not
                        if let existing = vehicle {
                            // Update existing vehicle
                            existing.vehicleName = vehicleName
                            existing.vehicleMake = make
                            existing.vehicleModel = model
                            existing.vehicleYear = yearInt
                            existing.vehicleVin = vin
                            existing.licensePlate = licensePlate
                            existing.vehicleColor = color
                            existing.vehicleDisplacement = displacementDouble
                            showAlert = true
                            print("vehicle chnages saved")
                            alertMessage = "Changes saved"
                        } else {
                            // we create a new vehicle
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
                            showAlert = true
                            print("new vehicle is added")
                            alertMessage = "Changes saved"
                        }
                        
                        print("Saved vehicle profile")
                    }
                    .foregroundColor(.blue)
                }
                
                Section {
                    Button("Export Data") {
                        //TODO: handle functionality
                    }
                    
                    Button("Clear All Data") {
                        //TODO: handle functionality
                    }
                    .foregroundColor(.red)
                    
                    Button("Start Over") {
                        //TODO: handle functionality
                    }
                    .foregroundColor(.orange)
                }
            }
            .onAppear {
                print("vehicles: ", vehicle)
                
                // load an existing vehicle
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
        }
    }
    
    func validateSheetsDbUrl(_ urlString: String, completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(false)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "HEAD" // HEAD is lighter than GET
        
        URLSession.shared.dataTask(with: request) { _, response, error in
            if let httpResponse = response as? HTTPURLResponse,
               (200...299).contains(httpResponse.statusCode) {
                completion(true)
            } else {
                completion(false)
            }
        }.resume()
    }

}

#Preview {
    ProfileView()
}
