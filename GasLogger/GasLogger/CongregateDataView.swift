//
//  CongregateDataView.swift
//  GasLogger
//
//  Created by Carl on 8/25/25.
//

import SwiftUI
import Charts

struct CongregateDataView: View {
    @StateObject private var viewModel = FillUpViewModel()
    let displayParameter: String // "cost" or "mileage"
    
    var avgCostToFillUp: Double
    var avgCostToRun: Double
    var totalCost: Double
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // Summary Section
                    SectionCard(title: "Summary") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Total spent: **\(totalCost, specifier: "%.2f")**")
                            Text("Average fill-up cost: **\(avgCostToFillUp, specifier: "%.2f")**")
                            Text("Average cost per mile: **\(avgCostToRun, specifier: "%.2f")**")
                        }
                    }
                    
                    // Graph Section
                    SectionCard(title: "\(displayParameter.capitalized) Graph") {
                        if viewModel.fillUps.isEmpty {
                            Text("Not enough data to generate a graph.")
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, minHeight: 120, alignment: .center)
                        } else {
                            Chart {
                                ForEach(Array(viewModel.fillUps.enumerated()), id: \.element.id) { idx, fillUp in
                                    LineMark(
                                        x: .value("Fill-up", idx + 1),
                                        y: .value(
                                            displayParameter.capitalized,
                                            displayParameter == "cost" ? fillUp.fillUpTotalPrice : fillUp.fillUpMileage
                                        )
                                    )
                                    PointMark(
                                        x: .value("Fill-up", idx + 1),
                                        y: .value(
                                            displayParameter.capitalized,
                                            displayParameter == "cost" ? fillUp.fillUpTotalPrice : fillUp.fillUpMileage
                                        )
                                    )
                                }
                            }
                            .frame(height: 250)
                            .padding(.vertical)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Fuel \(displayParameter.capitalized)")
        }
        .task {
            await viewModel.fetchFillUps()
        }
    }
}

private struct SectionCard<Content: View>: View {
    let title: String
    let content: () -> Content
    
    init(title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
        )
    }
}

#Preview {
    CongregateDataView(
        displayParameter: "cost",
        avgCostToFillUp: 46.0,
        avgCostToRun: 0.12,
        totalCost: 230.0
    )
}
