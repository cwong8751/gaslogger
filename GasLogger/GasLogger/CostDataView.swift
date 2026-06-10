import SwiftUI
import Charts

private struct CostPoint: Identifiable {
    let id = UUID()
    let date: Date
    let cost: Double
}

struct CostDataView: View {
    @StateObject private var viewModel = FillUpViewModel()

    @State private var points: [CostPoint] = []
    @State private var totalSpent: Double = 0
    @State private var avgCostPerFillUp: Double = 0
    @State private var avgCostPerMile: Double = 0
    @State private var mostExpensive: (cost: Double, date: Date)? = nil
    @State private var leastExpensive: (cost: Double, date: Date)? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {

                // MARK: Summary stats
                HStack(spacing: 12) {
                    StatCard(
                        icon: "dollarsign.circle.fill",
                        iconColor: .green,
                        title: "Total Spent",
                        value: String(format: "$%.2f", totalSpent),
                        subtitle: "on fuel"
                    )
                    StatCard(
                        icon: "fuelpump.fill",
                        iconColor: .blue,
                        title: "Avg Fill-up",
                        value: String(format: "$%.2f", avgCostPerFillUp),
                        subtitle: "per visit"
                    )
                }

                HStack(spacing: 12) {
                    if let most = mostExpensive {
                        StatCard(
                            icon: "arrow.up.circle.fill",
                            iconColor: .red,
                            title: "Most Expensive",
                            value: String(format: "$%.2f", most.cost),
                            subtitle: most.date.formatted(date: .abbreviated, time: .omitted)
                        )
                    }
                    if let least = leastExpensive {
                        StatCard(
                            icon: "arrow.down.circle.fill",
                            iconColor: .green,
                            title: "Least Expensive",
                            value: String(format: "$%.2f", least.cost),
                            subtitle: least.date.formatted(date: .abbreviated, time: .omitted)
                        )
                    }
                }

                if avgCostPerMile > 0 {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Cost per Mile", systemImage: "road.lanes")
                            .font(.caption).fontWeight(.semibold)
                            .foregroundColor(.orange)
                        Text(String(format: "$%.4f / mi", avgCostPerMile))
                            .font(.title3).fontWeight(.bold)
                        Text("based on total spend ÷ odometer")
                            .font(.caption2).foregroundColor(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                            .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
                    )
                }

                // MARK: Chart
                VStack(alignment: .leading, spacing: 10) {
                    Text("Cost per fill-up")
                        .font(.title2).fontWeight(.bold)

                    if points.isEmpty {
                        Text("Not enough data to generate a graph")
                            .foregroundColor(.secondary)
                            .font(.subheadline)
                            .frame(maxWidth: .infinity, minHeight: 180, alignment: .center)
                    } else {
                        Chart(points) { pt in
                            BarMark(
                                x: .value("Date", pt.date, unit: .day),
                                y: .value("Cost ($)", pt.cost)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.green.opacity(0.6), .green],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .annotation(position: .top) {
                                Text("$\(pt.cost, specifier: "%.2f")")
                                    .font(.caption2)
                                    .foregroundColor(.green)
                            }
                        }
                        .chartXAxis {
                            AxisMarks { _ in
                                AxisGridLine()
                                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                            }
                        }
                        .chartYAxis {
                            AxisMarks { val in
                                AxisGridLine()
                                AxisValueLabel {
                                    if let v = val.as(Double.self) {
                                        Text("$\(Int(v))")
                                            .font(.caption2)
                                    }
                                }
                            }
                        }
                        .frame(height: 220)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(card)

                Spacer(minLength: 20)
            }
            .padding()
        }
        .navigationTitle("Fuel Cost")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.fetchFillUps()
            computeStats()
        }
    }

    // MARK: - Stat computation

    private func computeStats() {
        let fillUps = viewModel.fillUps
        guard !fillUps.isEmpty else { return }

        points           = fillUps.map { CostPoint(date: $0.fillUpTime, cost: $0.fillUpTotalPrice) }
        totalSpent       = fillUps.reduce(0) { $0 + $1.fillUpTotalPrice }
        avgCostPerFillUp = totalSpent / Double(fillUps.count)
        mostExpensive    = fillUps.max(by: { $0.fillUpTotalPrice < $1.fillUpTotalPrice })
                                  .map { ($0.fillUpTotalPrice, $0.fillUpTime) }
        leastExpensive   = fillUps.min(by: { $0.fillUpTotalPrice < $1.fillUpTotalPrice })
                                  .map { ($0.fillUpTotalPrice, $0.fillUpTime) }

        if let lastMileage = fillUps.last?.fillUpMileage, lastMileage > 0 {
            avgCostPerMile = totalSpent / lastMileage
        }
    }

    private var card: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(.systemGray6))
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Shared stat card (private to this file)

private struct StatCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.caption).fontWeight(.semibold)
                .foregroundColor(iconColor)
            Text(value)
                .font(.title3).fontWeight(.bold)
            Text(subtitle)
                .font(.caption2).foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
                .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
        )
    }
}

#Preview {
    NavigationStack { CostDataView() }
}
