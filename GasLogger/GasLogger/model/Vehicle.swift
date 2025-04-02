//
//  Vehicle.swift
//  GasLogger
//
//  Created by Carl on 4/2/25.
//

import Foundation
import SwiftData

@Model
class Vehicle {
    var vehicleName: String
    var vehicleMake: String
    var vehicleModel: String
    var vehicleYear: Int
    var vehicleVin: String
    var licensePlate: String
    var vehicleColor: String
    var vehicleDisplacement: Double
    
    init(vehicleName: String, vehicleMake: String, vehicleModel: String, vehicleYear: Int, vehicleVin: String, licensePlate: String, vehicleColor: String, vehicleDisplacement: Double) {
        self.vehicleName = vehicleName
        self.vehicleMake = vehicleMake
        self.vehicleModel = vehicleModel
        self.vehicleYear = vehicleYear
        self.vehicleVin = vehicleVin
        self.licensePlate = licensePlate
        self.vehicleColor = vehicleColor
        self.vehicleDisplacement = vehicleDisplacement
    }
}
