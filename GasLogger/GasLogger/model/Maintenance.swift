//
//  Maintenance.swift
//  GasLogger
//
//  Created by Carl on 4/2/25.
//

import Foundation
import SwiftData


class Maintenance: Codable{
    var maintenanceDuration: String
    var maintenanceItem: String
    var maintenancePrice: Double
    var maintenanceId: Int
    
    init(maintenanceDuration: String, maintenanceItem: String, maintenancePrice: Double, maintenanceId: Int) {
        self.maintenanceDuration = maintenanceDuration
        self.maintenanceItem = maintenanceItem
        self.maintenancePrice = maintenancePrice
        self.maintenanceId = maintenanceId
    }
}
