//
//  FillUpViewModel.swift
//  GasLogger
//
//  Created by Carl on 4/3/25.
//
import Foundation

class FillUpViewModel: ObservableObject {
    @Published var fillUps: [FillUp] = []
    private let baseUrl = "https://sheetdb.io/api/v1/7cdz8ckcesiy5" //TODO: replace this with the swift data containing base url
    

    // MARK: - Fetch all fill ups
    func fetchFillUps() {
        guard let url = URL(string: baseUrl) else { return }
        
        print ("fetching fillups")

        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else { return }
            do {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601 // use this to decode the time in sheets db
                
                let fillups = try decoder.decode([FillUp].self, from: data)
                DispatchQueue.main.async {
                    self.fillUps = fillups
                    print("done fetching fillups, fillups length: \(fillups.count)")
                }
            } catch {
                print("Decoding error: \(error)")
            }
        }.resume()
    }

    // MARK: - Add a new fill up
    func addFillUp(fu: FillUp) -> Bool {
        print("adding a fillup")
        guard let url = URL(string: baseUrl) else { return  false }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = ["data": [
            "id": "INCREMENT",
            "total_price": String(fu.fillUpTotalPrice),
            "time": ISO8601DateFormatter().string(from: fu.fillUpTime),
            "gallon_per_price": String(fu.fillUpPerGallonPrice),
            "gallons": String(fu.fillUpGallonAmount),
            "location": fu.fillUpLocation,
            "fuel_grade": String(fu.fillUpFuelGrade),
            "swift_uuid": fu.id.uuidString, // convert to string first
            "mileage": fu.fillUpMileage
        ]]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { _, _, error in
            if let error = error {
                print("POST error: \(error)")
            } else {
                print("fill up successfully added")
                // do nothing for now
//                DispatchQueue.main.async {
//                    self.fetchFillUps()
//                }
            }
        }.resume()
        
        return true
    }

    // MARK: - Delete fill up
    func deleteFillUp(fillUpId: Int) {
        // SheetDB supports deleting by search
        guard let url = URL(string: "\(baseUrl)/fillUpId/\(fillUpId)") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"

        URLSession.shared.dataTask(with: request) { _, _, error in
            if let error = error {
                print("DELETE error: \(error)")
            } else {
                DispatchQueue.main.async {
                    self.fetchFillUps()
                }
            }
        }.resume()
    }
    
    // MARK: stupidity check. if the user has a valid api endpoint or not
    //TODO: stub, finish this
    func urlCheck() -> Bool {
        return true
    }
}
