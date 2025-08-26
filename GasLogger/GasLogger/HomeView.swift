import SwiftUI
import Charts

struct HomeView: View {
    
    // state vars
    @State private var launchAddFillUpPage = false
    @StateObject private var viewModel = FillUpViewModel()
    
    @State private var fuelLogText = "Loading..."
    @State private var efficiencyText = "Loading..."
    
    // graph vars
    @State private var costPrevDays: [Double] = []
    @State private var milesPrevDays: [Double] = []
    
    // go to other screens
    @State private var launchCongregateCostView = false
    @State private var launchCongregateMileageView = false
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(spacing: 16) {
                        
                        // fuel log card
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Fuel Log")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text(fuelLogText)
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2))
                        
                        // efficiency card
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Efficiency")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text(efficiencyText)
                                .font(.largeTitle)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2))
                        
                        // mileage graph
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Mileage in the last 3 fill-ups")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            if milesPrevDays.count > 0 {
                                Chart {
                                    ForEach(Array(milesPrevDays.enumerated()), id: \.offset) { idx, val in
                                        LineMark(
                                            x: .value("Fill-up", idx + 1),
                                            y: .value("Mileage", val)
                                        )
                                        PointMark(
                                            x: .value("Fill-up", idx + 1),
                                            y: .value("Mileage", val)
                                        )
                                    }
                                }
                                .aspectRatio(3, contentMode: .fit)
                                .padding()
                            } else {
                                Text("We don't have enough information to generate a graph")
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2))
                        .onTapGesture {
                            launchCongregateMileageView = true
                        }
                        
                        
                        // cost graph
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Cost in the past 3 fill-ups")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            if costPrevDays.count > 0 {
                                Chart {
                                    ForEach(Array(costPrevDays.enumerated()), id: \.offset) { idx, val in
                                        LineMark(
                                            x: .value("Fill-up", idx + 1),
                                            y: .value("Cost", val)
                                        )
                                        PointMark(
                                            x: .value("Fill-up", idx + 1),
                                            y: .value("Cost", val)
                                        )
                                    }
                                }
                                .aspectRatio(3, contentMode: .fit)
                                .padding()
                            } else {
                                Text("We don't have enough information to generate a graph")
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2))
                        .onTapGesture {
                            launchCongregateCostView = true
                        }
                        
                        Spacer(minLength: 100)
                    }
                    .padding()
                }
                
                VStack {
                    Button(action: {
                        launchAddFillUpPage = true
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
                        .background(RoundedRectangle(cornerRadius: 12)
                            .fill(Color.green)
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2))
                        .padding([.horizontal, .bottom])
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    NavigationLink(destination: AddFillUpView(), isActive: $launchAddFillUpPage) {
                        EmptyView()
                    }
                }
            }
            .ignoresSafeArea(.keyboard)
            .onAppear {
                Task {
                    await viewModel.fetchFillUps()
                    
                    fuelLogText = "You logged \(viewModel.fillUps.count) fill-ups so far."
                    
                    if viewModel.fillUps.count >= 3 {
                        let curLen = viewModel.fillUps.count - 1
                        milesPrevDays = [
                            viewModel.fillUps[curLen].fillUpMileage,
                            viewModel.fillUps[curLen - 1].fillUpMileage,
                            viewModel.fillUps[curLen - 2].fillUpMileage
                        ]
                        costPrevDays = [
                            viewModel.fillUps[curLen].fillUpTotalPrice,
                            viewModel.fillUps[curLen - 1].fillUpTotalPrice,
                            viewModel.fillUps[curLen - 2].fillUpTotalPrice
                        ]
                    }
                    
                    if viewModel.fillUps.count > 1 {
                        viewModel.calcMpg()
                        efficiencyText = String(format: "%.2f mpg", viewModel.avgMpg)
                    } else {
                        efficiencyText = "0.00 mpg"
                    }
                }
            }
            
            NavigationLink(destination: CongregateDataView(displayParameter: "mileage"),
                           isActive: $launchCongregateMileageView) {
                EmptyView()
            }
            
            NavigationLink(destination: CongregateDataView(displayParameter: "cost"), isActive: $launchCongregateCostView) {
                EmptyView()
            }
        }
    }

}

#Preview {
    HomeView()
}
