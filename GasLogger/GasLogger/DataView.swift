//
//  DataView.swift
//  GasLogger
//
//  Created by Carl on 4/2/25.
//
import SwiftUI

struct DataView: View {
    @State private var searchText = ""
    @State private var showMaintenance = false
    
    // TODO: Replace with real data
    let maintenanceItems = ["Oil Change", "Tire Rotation", "Brake Check"]
    let fuelItems = ["Gas Station A", "Gas Station B", "Gas Station C"]
    
    var filteredItems: [String] {
        let items = showMaintenance ? maintenanceItems : fuelItems
        if searchText.isEmpty {
            return items
        } else {
            return items.filter { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                VStack {
                    Picker("Mode", selection: $showMaintenance) {
//                        Text("Maintenance").tag(true)
                        Text("Fuel").tag(false)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    
                    List(filteredItems, id: \.self) { item in
                        Text(item)
                    }
                    .searchable(text: $searchText)
                }
                
                VStack(spacing: 12) {
                    if showMaintenance {
                        Button(action: {
                            print("Add maintenance tapped!")
                        }) {
                            HStack {
                                Text("Add maintenance")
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
                            .padding([.horizontal])
                        }
                        .buttonStyle(PlainButtonStyle())
                    } else {
                        Button(action: {
                            print("Add fuel tapped!")
                        }) {
                            HStack {
                                Text("Add a fill up")
                                    .fontWeight(.light)
                                    .font(.largeTitle)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                Image(systemName: "fuelpump.fill")
                                    .font(.title)
                                    .foregroundColor(.primary)
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.green)
                                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                            )
                            .padding([.horizontal])
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.bottom, 10)
            }
            .ignoresSafeArea(.keyboard)
        }
    }
}

#Preview {
    DataView()
}
