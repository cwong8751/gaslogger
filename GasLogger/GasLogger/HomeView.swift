import SwiftUI
import Charts

private struct ChartPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
}

struct HomeView: View {

    @State private var launchAddFillUpPage = false
    @StateObject private var viewModel = FillUpViewModel()

    @State private var fuelLogText  = "Loading..."
    @State private var efficiencyText = "Loading..."

    @State private var mileagePoints: [ChartPoint] = []
    @State private var costPoints: [ChartPoint] = []

    @State private var launchCongregateCostView    = false
    @State private var launchCongregateMileageView = false
    @State private var launchEfficiencyView        = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(spacing: 16) {

                        // MARK: Fuel log card
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Fuel Log")
                                .font(.title2).fontWeight(.bold)
                            Text(fuelLogText)
                                .font(.headline).foregroundColor(.secondary)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(card)

                        // MARK: Efficiency card (tappable)
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Efficiency")
                                    .font(.title2).fontWeight(.bold)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                            Text(efficiencyText)
                                .font(.largeTitle).foregroundColor(.secondary)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(card)
                        .onTapGesture { launchEfficiencyView = true }

                        // MARK: Mileage graph
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Odometer – last fill-ups")
                                    .font(.title2).fontWeight(.bold)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary).font(.caption)
                            }

                            if mileagePoints.isEmpty {
                                emptyGraphLabel
                            } else {
                                Chart(mileagePoints) { pt in
                                    LineMark(
                                        x: .value("Date", pt.date, unit: .day),
                                        y: .value("Odometer (mi)", pt.value)
                                    )
                                    .foregroundStyle(Color.blue)
                                    .lineStyle(StrokeStyle(lineWidth: 2))

                                    PointMark(
                                        x: .value("Date", pt.date, unit: .day),
                                        y: .value("Odometer (mi)", pt.value)
                                    )
                                    .foregroundStyle(Color.blue)
                                    .annotation(position: .top, alignment: .center) {
                                        Text("\(Int(pt.value)) mi")
                                            .font(.caption2)
                                            .foregroundColor(.blue)
                                    }
                                }
                                .chartXAxis {
                                    AxisMarks(values: .automatic) { val in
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
                                .frame(height: 200)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(card)
                        .onTapGesture { launchCongregateMileageView = true }

                        // MARK: Cost graph
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Cost – last fill-ups")
                                    .font(.title2).fontWeight(.bold)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary).font(.caption)
                            }

                            if costPoints.isEmpty {
                                emptyGraphLabel
                            } else {
                                Chart(costPoints) { pt in
                                    BarMark(
                                        x: .value("Date", pt.date, unit: .day),
                                        y: .value("Cost ($)", pt.value)
                                    )
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.green.opacity(0.7), .green],
                                            startPoint: .bottom,
                                            endPoint: .top
                                        )
                                    )
                                    .annotation(position: .top) {
                                        Text("$\(pt.value, specifier: "%.2f")")
                                            .font(.caption2)
                                            .foregroundColor(.green)
                                    }
                                }
                                .chartXAxis {
                                    AxisMarks(values: .automatic) { _ in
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
                                .frame(height: 200)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(card)
                        .onTapGesture { launchCongregateCostView = true }

                        Spacer(minLength: 100)
                    }
                    .padding()
                }

                // MARK: Add fill-up button
                VStack {
                    Button(action: { launchAddFillUpPage = true }) {
                        HStack {
                            Text("Add a fill up")
                                .fontWeight(.semibold)
                                .font(.title3)
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "fuelpump.fill")
                                .font(.title3)
                                .foregroundColor(.primary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.green)
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        )
                        .padding([.horizontal, .bottom])
                    }
                    .buttonStyle(PlainButtonStyle())

                    NavigationLink(destination: AddFillUpView(), isActive: $launchAddFillUpPage) {
                        EmptyView()
                    }
                }
            }
            .navigationTitle("Home")
            .ignoresSafeArea(.keyboard)
            .onAppear {
                Task {
                    await viewModel.fetchFillUps()
                    fuelLogText = "You logged \(viewModel.fillUps.count) fill ups so far."

                    let recent = Array(viewModel.fillUps.suffix(5))
                    mileagePoints = recent.map { ChartPoint(date: $0.fillUpTime, value: $0.fillUpMileage) }
                    costPoints    = recent.map { ChartPoint(date: $0.fillUpTime, value: $0.fillUpTotalPrice) }

                    if viewModel.fillUps.count > 1 {
                        viewModel.calcMpg()
                        efficiencyText = String(format: "%.2f mpg", viewModel.avgMpg)
                    } else {
                        efficiencyText = "0.00 mpg"
                    }
                }
            }

            NavigationLink(destination: OdometerDataView(),
                           isActive: $launchCongregateMileageView) { EmptyView() }

            NavigationLink(destination: CostDataView(),
                           isActive: $launchCongregateCostView) { EmptyView() }

            NavigationLink(destination: EfficiencyDataView(),
                           isActive: $launchEfficiencyView) { EmptyView() }
        }
        
    }

    private var card: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(.systemGray6))
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }

    private var emptyGraphLabel: some View {
        Text("Not enough data to generate a graph")
            .foregroundColor(.secondary)
            .font(.subheadline)
    }
}

#Preview {
    HomeView()
}
