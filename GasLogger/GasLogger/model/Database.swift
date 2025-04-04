//
//  Database.swift
//  GasLogger
//
//  Created by Carl on 4/4/25.
//

import Foundation
import SwiftData

@Model
class Database {
    var dbUrl: String
    
    init(dbUrl: String) {
        self.dbUrl = dbUrl
    }
}
