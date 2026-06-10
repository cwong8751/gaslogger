//
//  FillUp.swift
//  GasLogger
//
//  Created by Carl on 4/2/25.
//

import Foundation
import SwiftData

// there is no need for fillup models because it is related to sheetdb

struct FillUp: Codable, Identifiable{
    var id: UUID
    var fillUpTotalPrice: Double
    var fillUpTime: Date
    var fillUpPerGallonPrice: Double
    var fillUpGallonAmount: Double
    var fillUpLocation: String
    var fillUpFuelGrade: String
    var fillUpMileage: Double
    
    init(fillUpTotalPrice: Double, fillUpTime: Date, fillUpPerGallonPrice: Double, fillUpGallonAmount: Double, fillUpLocation: String, fillUpFuelGrade: Int, fillUpMileage: Double) {
        self.id = UUID()
        self.fillUpTotalPrice = fillUpTotalPrice
        self.fillUpTime = fillUpTime
        self.fillUpPerGallonPrice = fillUpPerGallonPrice
        self.fillUpGallonAmount = fillUpGallonAmount
        self.fillUpLocation = fillUpLocation
        self.fillUpMileage = fillUpMileage
        
        if(fillUpFuelGrade == 0) {
            self.fillUpFuelGrade = "87"
        }
        else if(fillUpFuelGrade == 1) {
            self.fillUpFuelGrade = "91"
        }
        else if(fillUpFuelGrade == 2) {
            self.fillUpFuelGrade = "93"
        }
        else if(fillUpFuelGrade == 3){
            self.fillUpFuelGrade = "Diesel"
        }
        else{
            self.fillUpFuelGrade = "87" // just as a error pickup
        }
    }
    
    enum CodingKeys: String, CodingKey {
        case id = "swift_uuid"
        case fillUpTotalPrice = "total_price"
        case fillUpTime = "time"
        case fillUpPerGallonPrice = "gallon_per_price"
        case fillUpGallonAmount = "gallons"
        case fillUpLocation = "location"
        case fillUpFuelGrade = "fuel_grade"
        case fillUpMileage = "mileage" //MARK: default units in imperial
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id.uuidString, forKey: .id)
        try container.encode(String(fillUpTotalPrice), forKey: .fillUpTotalPrice)
        try container.encode(ISO8601DateFormatter().string(from: fillUpTime), forKey: .fillUpTime)
        try container.encode(String(fillUpPerGallonPrice), forKey: .fillUpPerGallonPrice)
        try container.encode(String(fillUpGallonAmount), forKey: .fillUpGallonAmount)
        try container.encode(fillUpLocation, forKey: .fillUpLocation)
        try container.encode(fillUpFuelGrade, forKey: .fillUpFuelGrade)
        try container.encode(String(fillUpMileage), forKey: .fillUpMileage)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Decode UUID from 'swift_uuid'
        let uuidString = try container.decode(String.self, forKey: .id)
        guard let uuid = UUID(uuidString: uuidString) else {
            throw DecodingError.dataCorruptedError(forKey: .id,
                                                   in: container,
                                                   debugDescription: "Invalid UUID string: \(uuidString)")
        }
        self.id = uuid
        
        // Decode the rest, with Double parsing from strings
        self.fillUpTotalPrice = Double(try container.decode(String.self, forKey: .fillUpTotalPrice)) ?? 0.0
        self.fillUpTime = try container.decode(Date.self, forKey: .fillUpTime)
        self.fillUpPerGallonPrice = Double(try container.decode(String.self, forKey: .fillUpPerGallonPrice)) ?? 0.0
        self.fillUpGallonAmount = Double(try container.decode(String.self, forKey: .fillUpGallonAmount)) ?? 0.0
        self.fillUpLocation = try container.decodeIfPresent(String.self, forKey: .fillUpLocation) ?? ""
        self.fillUpFuelGrade = try container.decode(String.self, forKey: .fillUpFuelGrade)
        self.fillUpMileage = Double(try container.decode(String.self, forKey: .fillUpMileage)) ?? 0.0
    }
}
