import SwiftUI

struct DataView: View {
    @StateObject private var viewModel = FillUpViewModel()
    @State private var launchAddFillUpPage = false

    /// Display newest fill-up first
    private var reversedFillUps: [FillUp] {
        Array(viewModel.fillUps.reversed())
    }

    func deleteFillUp(at offsets: IndexSet) {
        for index in offsets {
            viewModel.deleteFillUp(fillUpId: reversedFillUps[index].id)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                VStack {
                    if viewModel.fillUps.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "fuelpump.exclamationmark.fill")
                                .foregroundColor(.red)
                                .font(.largeTitle)
                            Text("No fill-ups logged yet")
                                .font(.title2)
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        List {
                            ForEach(Array(reversedFillUps.enumerated()), id: \.element.id) { reversedIdx, item in
                                let originalIndex = viewModel.fillUps.count - 1 - reversedIdx
                                FillUpCard(
                                    item: item,
                                    previousItem: originalIndex > 0 ? viewModel.fillUps[originalIndex - 1] : nil
                                )
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            }
                            .onDelete(perform: deleteFillUp)
                        }
                        .listStyle(.plain)
                    }
                }
                .frame(maxHeight: .infinity)
                .onAppear {
                    Task { await viewModel.fetchFillUps() }
                }
                .ignoresSafeArea(.keyboard)

                // Bottom button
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
            }
            .navigationTitle("Mileage Log")

            NavigationLink(destination: AddFillUpView(), isActive: $launchAddFillUpPage) {
                EmptyView()
            }
        }
    }
}

// MARK: - Fill-up card

private struct FillUpCard: View {
    let item: FillUp
    let previousItem: FillUp?

    private var mpg: Double? {
        guard let prev = previousItem else { return nil }
        let miles = item.fillUpMileage - prev.fillUpMileage
        guard miles > 0, item.fillUpGallonAmount > 0 else { return nil }
        return miles / item.fillUpGallonAmount
    }

    private var milesDriven: Double? {
        guard let prev = previousItem else { return nil }
        let m = item.fillUpMileage - prev.fillUpMileage
        return m > 0 ? m : nil
    }

    private func mpgColor(_ val: Double) -> Color {
        val >= 30 ? .green : val >= 20 ? .orange : .red
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            // Row 1: date + fuel grade badge
            HStack {
                Text(item.fillUpTime.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(item.fillUpFuelGrade)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.orange.opacity(0.18)))
                    .foregroundColor(.orange)
            }

            // Row 2: total price (prominent) + gallons @ price
            HStack(alignment: .firstTextBaseline) {
                Text("$\(item.fillUpTotalPrice, specifier: "%.2f")")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                Spacer()
                Text("\(item.fillUpGallonAmount, specifier: "%.3f") gal  ·  $\(item.fillUpPerGallonPrice, specifier: "%.3f")/gal")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Divider()

            // Row 3: MPG (or first fill-up label) + miles driven
            HStack {
                if let mpg = mpg {
                    Label(String(format: "%.1f MPG", mpg), systemImage: "gauge.medium")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(mpgColor(mpg))
                } else {
                    Text("First fill-up")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if let miles = milesDriven {
                    Text(String(format: "%.0f mi driven", miles))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            // Row 4: odometer reading
            Text(String(format: "Odometer: %.0f mi", item.fillUpMileage))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    DataView()
}
