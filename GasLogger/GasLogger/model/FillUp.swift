//
//  FillUp.swift
//  GasLogger
//
//  Created by Carl on 4/2/25.
//

import Foundation
import SwiftData

@Model
class FillUp{
    var fillUpId: Int
    var fillUpTotalPrice: Double
    var fillUpTime: Date
    var fillUpPerGallonPrice: Double
    var fillUpGallonAmount: Double
    var fillUpLocation: String
    var fillUpFuelGrade: Double
    
    init(fillUpId: Int, fillUpTotalPrice: Double, fillUpTime: Date, fillUpPerGallonPrice: Double, fillUpGallonAmount: Double, fillUpLocation: String, fillUpFuelGrade: Double) {
        self.fillUpId = fillUpId
        self.fillUpTotalPrice = fillUpTotalPrice
        self.fillUpTime = fillUpTime
        self.fillUpPerGallonPrice = fillUpPerGallonPrice
        self.fillUpGallonAmount = fillUpGallonAmount
        self.fillUpLocation = fillUpLocation
        self.fillUpFuelGrade = fillUpFuelGrade
    }
}
