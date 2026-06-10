import SwiftUI

struct EfficiencyDataView: View {

    @StateObject private var viewModel = FillUpViewModel()

    // Computed on appear — never stored
    @State private var avgMpg: Double = 0
    @State private var bestMpgValue: Double = 0
    @State private var bestMpgTime: Date? = nil
    @State private var worstMpgValue: Double = 0
    @State private var worstMpgTime: Date? = nil
    @State private var totalGallons: Double = 0
    @State private var totalSpent: Double = 0
    @State private var hasData: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {

                if !hasData {
                    VStack(spacing: 12) {
                        Image(systemName: "chart.xyaxis.line")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text("Not enough data yet.")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Add at least two fill-ups to see efficiency stats.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 60)
                } else {

                    // MARK: Average MPG card
                    VStack(spacing: 14) {
                        Text("Average Fuel Economy")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Text(String(format: "%.1f", avgMpg))
                            .font(.system(size: 72, weight: .bold, design: .rounded))
                            .foregroundColor(mpgColor(avgMpg))

                        Text("MPG")
                            .font(.title3)
                            .foregroundColor(.secondary)

                        MpgBar(mpg: avgMpg)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(card)

                    // MARK: Best & Worst
                    HStack(spacing: 12) {
                        StatCard(
                            icon: "arrow.up.circle.fill",
                            iconColor: .green,
                            title: "Best",
                            value: String(format: "%.1f MPG", bestMpgValue),
                            subtitle: bestMpgTime.map { $0.formatted(date: .abbreviated, time: .omitted) } ?? ""
                        )
                        StatCard(
                            icon: "arrow.down.circle.fill",
                            iconColor: .red,
                            title: "Worst",
                            value: String(format: "%.1f MPG", worstMpgValue),
                            subtitle: worstMpgTime.map { $0.formatted(date: .abbreviated, time: .omitted) } ?? ""
                        )
                    }

                    // MARK: Totals
                    HStack(spacing: 12) {
                        StatCard(
                            icon: "fuelpump.fill",
                            iconColor: .blue,
                            title: "Total Fuel",
                            value: String(format: "%.2f gal", totalGallons),
                            subtitle: "across all fill-ups"
                        )
                        StatCard(
                            icon: "dollarsign.circle.fill",
                            iconColor: .orange,
                            title: "Total Spent",
                            value: String(format: "$%.2f", totalSpent),
                            subtitle: "on fuel"
                        )
                    }
                }

                Spacer(minLength: 20)
            }
            .padding()
        }
        .navigationTitle("Efficiency")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            Task {
                await viewModel.fetchFillUps()
                computeStats()
            }
        }
    }

    // MARK: - Stat computation

    private func computeStats() {
        let fillUps = viewModel.fillUps
        guard fillUps.count >= 2 else { return }

        totalGallons = fillUps.reduce(0) { $0 + $1.fillUpGallonAmount }
        totalSpent   = fillUps.reduce(0) { $0 + $1.fillUpTotalPrice }

        var mpgRecords: [(value: Double, time: Date)] = []
        for i in 1..<fillUps.count {
            let cur  = fillUps[i]
            let prev = fillUps[i - 1]
            let miles   = cur.fillUpMileage - prev.fillUpMileage
            let gallons = cur.fillUpGallonAmount
            guard miles > 0, gallons > 0 else { continue }
            mpgRecords.append((miles / gallons, cur.fillUpTime))
        }

        guard !mpgRecords.isEmpty else { return }

        avgMpg = mpgRecords.map { $0.value }.reduce(0, +) / Double(mpgRecords.count)

        if let best  = mpgRecords.max(by: { $0.value < $1.value }) {
            bestMpgValue = best.value; bestMpgTime = best.time
        }
        if let worst = mpgRecords.min(by: { $0.value < $1.value }) {
            worstMpgValue = worst.value; worstMpgTime = worst.time
        }

        hasData = true
    }

    // MARK: - Helpers

    private func mpgColor(_ mpg: Double) -> Color {
        mpg >= 30 ? .green : mpg >= 20 ? .orange : .red
    }

    private var card: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(.systemGray6))
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - MPG gradient bar

private struct MpgBar: View {
    let mpg: Double
    private let maxMpg: Double = 50

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    LinearGradient(
                        colors: [.red, .orange, .green],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(height: 10)
                    .cornerRadius(5)

                    let position = min(CGFloat(mpg / maxMpg), 1.0) * (geo.size.width - 18)
                    Circle()
                        .fill(Color.white)
                        .frame(width: 18, height: 18)
                        .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                        .offset(x: position)
                }
                .frame(height: 18)
            }
            .frame(height: 18)

            HStack {
                Text("Poor").font(.caption2).foregroundColor(.red)
                Spacer()
                Text("Average").font(.caption2).foregroundColor(.orange)
                Spacer()
                Text("Good").font(.caption2).foregroundColor(.green)
            }
        }
    }
}

// MARK: - Reusable stat card

private struct StatCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundColor(iconColor)
                .fontWeight(.semibold)

            Text(value)
                .font(.title3)
                .fontWeight(.bold)

            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.secondary)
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
    NavigationStack { EfficiencyDataView() }
}
