import SwiftUI
import Charts

private struct OdometerPoint: Identifiable {
    let id = UUID()
    let date: Date
    let mileage: Double
}

struct OdometerDataView: View {
    @StateObject private var viewModel = FillUpViewModel()

    @State private var points: [OdometerPoint] = []
    @State private var totalMilesDriven: Double = 0
    @State private var avgMilesPerFillUp: Double = 0
    @State private var highestSingleLeg: (miles: Double, date: Date)? = nil
    @State private var lowestSingleLeg: (miles: Double, date: Date)? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {

                // MARK: Summary stats
                HStack(spacing: 12) {
                    StatCard(
                        icon: "road.lanes",
                        iconColor: .blue,
                        title: "Total Driven",
                        value: String(format: "%.0f mi", totalMilesDriven),
                        subtitle: "across all fill-ups"
                    )
                    StatCard(
                        icon: "fuelpump.fill",
                        iconColor: .orange,
                        title: "Avg per Fill-up",
                        value: String(format: "%.0f mi", avgMilesPerFillUp),
                        subtitle: "between fill-ups"
                    )
                }

                if let high = highestSingleLeg, let low = lowestSingleLeg {
                    HStack(spacing: 12) {
                        StatCard(
                            icon: "arrow.up.circle.fill",
                            iconColor: .green,
                            title: "Longest Leg",
                            value: String(format: "%.0f mi", high.miles),
                            subtitle: high.date.formatted(date: .abbreviated, time: .omitted)
                        )
                        StatCard(
                            icon: "arrow.down.circle.fill",
                            iconColor: .red,
                            title: "Shortest Leg",
                            value: String(format: "%.0f mi", low.miles),
                            subtitle: low.date.formatted(date: .abbreviated, time: .omitted)
                        )
                    }
                }

                // MARK: Chart
                VStack(alignment: .leading, spacing: 10) {
                    Text("Odometer over time")
                        .font(.title2).fontWeight(.bold)

                    if points.isEmpty {
                        Text("Not enough data to generate a graph")
                            .foregroundColor(.secondary)
                            .font(.subheadline)
                            .frame(maxWidth: .infinity, minHeight: 180, alignment: .center)
                    } else {
                        Chart(points) { pt in
                            LineMark(
                                x: .value("Date", pt.date, unit: .day),
                                y: .value("Odometer (mi)", pt.mileage)
                            )
                            .foregroundStyle(Color.blue)
                            .lineStyle(StrokeStyle(lineWidth: 2))

                            PointMark(
                                x: .value("Date", pt.date, unit: .day),
                                y: .value("Odometer (mi)", pt.mileage)
                            )
                            .foregroundStyle(Color.blue)
                            .annotation(position: .top) {
                                Text("\(Int(pt.mileage)) mi")
                                    .font(.caption2)
                                    .foregroundColor(.blue)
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
                                        Text("\(Int(v))")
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
        .navigationTitle("Odometer")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.fetchFillUps()
            computeStats()
        }
    }

    // MARK: - Stat computation

    private func computeStats() {
        let fillUps = viewModel.fillUps
        points = fillUps.map { OdometerPoint(date: $0.fillUpTime, mileage: $0.fillUpMileage) }

        guard fillUps.count >= 2 else { return }

        var legs: [(miles: Double, date: Date)] = []
        for i in 1..<fillUps.count {
            let miles = fillUps[i].fillUpMileage - fillUps[i - 1].fillUpMileage
            guard miles > 0 else { continue }
            legs.append((miles, fillUps[i].fillUpTime))
        }

        totalMilesDriven  = legs.reduce(0) { $0 + $1.miles }
        avgMilesPerFillUp = legs.isEmpty ? 0 : totalMilesDriven / Double(legs.count)
        highestSingleLeg  = legs.max(by: { $0.miles < $1.miles })
        lowestSingleLeg   = legs.min(by: { $0.miles < $1.miles })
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
    NavigationStack { OdometerDataView() }
}
