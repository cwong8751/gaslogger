//
//  FillUpViewModel.swift
//  GasLogger
//
//  Created by Carl on 4/3/25.
//
import Foundation

class FillUpViewModel: ObservableObject {
    @Published var fillUps: [FillUp] = []
    @Published var avgMpg: Double = 0.0
    private let baseUrl = "https://sheetdb.io/api/v1/7cdz8ckcesiy5" //TODO: replace this with the swift data containing base url
    

    // MARK: - Fetch all fill ups
    func fetchFillUps() async {
        guard let url = URL(string: baseUrl) else { return }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601

            let fillups = try decoder.decode([FillUp].self, from: data)

            // Update on the main thread
            await MainActor.run {
                self.fillUps = fillups
                print("done fetching fillups, fillups length: \(fillups.count)")
            }
        } catch {
            print("Error fetching fillups: \(error)")
        }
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
    func deleteFillUp(fillUpId: UUID) {
        guard let url = URL(string: "\(baseUrl)/swift_uuid/\(fillUpId.uuidString)") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"

        URLSession.shared.dataTask(with: request) { _, _, error in
            if let error = error {
                print("DELETE error: \(error)")
            } else {
                print("delete success")
                Task{
                    await self.fetchFillUps()
                }
            }
        }.resume()
    }
    
    // MARK: stupidity check. if the user has a valid api endpoint or not
    //TODO: stub, finish this
    func urlCheck() -> Bool {
        return true
    }
    
    // auto calculate mpg
    func calcMpg() {
        var tempAvg: Double = 0.0
        var validFillUpsCount: Int = 0

        for index in 1..<fillUps.count { // go from second element
            let currentFillUp = fillUps[index]
            let previousFillUp = fillUps[index - 1]

            let milesDriven = currentFillUp.fillUpMileage - previousFillUp.fillUpMileage
            let gallonsFilled = currentFillUp.fillUpGallonAmount

            if gallonsFilled > 0 && milesDriven > 0 {
                tempAvg += milesDriven / gallonsFilled
                validFillUpsCount += 1
            }
        }

        avgMpg = validFillUpsCount > 0 ? tempAvg / Double(validFillUpsCount) : 0.0
    }
}
