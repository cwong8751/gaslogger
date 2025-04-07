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
    
    var body: some View {
        NavigationStack{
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
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray6))
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        )
                        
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
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray6))
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        )
                        
                        
                        // fuel use graph card
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Mileage in the last 3 fill-ups")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            // display a chart only when there is a chart to be displayed
                            if($milesPrevDays.count > 0) {
                                Chart {
                                    BarMark(x: .value("Type", "Day 1"),
                                            y: .value("mi", milesPrevDays[0]))
                                    .foregroundStyle(.pink)
                                    
                                    BarMark(x: .value("Type", "Day 2"),
                                            y: .value("mi", milesPrevDays[1]))
                                    .foregroundStyle(.green)
                                    
                                    BarMark(x: .value("Type", "Day 3"),
                                            y: .value("mi", milesPrevDays[2]))
                                    .foregroundStyle(.blue)
                                }
                                .aspectRatio(3, contentMode: .fit)
                                .padding()
                            }
                            else{
                                Text("We don't have enough information to generate a graph")
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray6))
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        )
                        
                        // cost use graph
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Cost in the past 3 days")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            if(costPrevDays.count > 0){
                                Chart {
                                    BarMark(x: .value("Type", "Day 1"),
                                            y: .value("$", costPrevDays[0]))
                                    .foregroundStyle(.yellow)
                                    
                                    BarMark(x: .value("Type", "Day 2"),
                                            y: .value("$", costPrevDays[1]))
                                    .foregroundStyle(.orange)
                                    
                                    BarMark(x: .value("Type", "Day 3"),
                                            y: .value("$", costPrevDays[2]))
                                    .foregroundStyle(.red)
                                }
                                .aspectRatio(3, contentMode: .fit)
                                .padding()
                            }
                            else{
                                Text("We don't have enough information to generate a graph")
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray6))
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        )
                        
                        // maintenance card
                        //                    VStack(alignment: .leading, spacing: 8) {
                        //                        Text("Next Maintenance Item:")
                        //                            .font(.title2)
                        //                            .fontWeight(.bold)
                        //                        Text("Belt")
                        //                            .font(.largeTitle)
                        //                            .foregroundColor(.secondary)
                        //                    }
                        //                    .padding()
                        //                    .frame(maxWidth: .infinity, alignment: .leading)
                        //                    .background(
                        //                        RoundedRectangle(cornerRadius: 12)
                        //                            .fill(Color(.systemGray6))
                        //                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        //                    )
                        
                        Spacer(minLength: 100) // Add spacing at the bottom so content doesn't clash with button
                    }
                    .padding()
                }
                
                VStack {
                    // maintenance button fixed button
                    //                Button(action: {
                    //                    print("Button tapped!")
                    //                }) {
                    //                    HStack {
                    //                        Text("Add maintenance")
                    //                            .fontWeight(.light)
                    //                            .font(.largeTitle)
                    //                            .foregroundColor(.primary)
                    //
                    //                        Spacer()
                    //
                    //                        Image(systemName: "wrench.and.screwdriver.fill")
                    //                            .font(.title)
                    //                            .foregroundColor(.primary)
                    //                    }
                    //                    .padding()
                    //                    .background(
                    //                        RoundedRectangle(cornerRadius: 12)
                    //                            .fill(Color.yellow)
                    //                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    //                    )
                    //                    .padding([.horizontal, .bottom])
                    //                }
                    //                .buttonStyle(PlainButtonStyle())
                    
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
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.green)
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        )
                        .padding([.horizontal, .bottom])
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // hidden navigation link to go to new page
                    NavigationLink(destination: AddFillUpView(), isActive: $launchAddFillUpPage) {
                        EmptyView()
                    }
                }
            }
            .ignoresSafeArea(.keyboard) // so keyboard won't push layout weirdly
            .onAppear {
                Task{
                    // get fill up information to populate the two graphs and main screen info
                    await viewModel.fetchFillUps()
                    
                    fuelLogText = "You logged " + String(viewModel.fillUps.count) + " fill-ups so far."
                    
                    // fill out the graph information, we need at least 3 fill-ups to generate the graph
                    if(viewModel.fillUps.count >= 3){
                        let curLen = viewModel.fillUps.count - 1
                        
                        milesPrevDays = [viewModel.fillUps[curLen].fillUpMileage, viewModel.fillUps[curLen - 1].fillUpMileage, viewModel.fillUps[curLen - 2].fillUpMileage]
                        
                        costPrevDays = [viewModel.fillUps[curLen].fillUpTotalPrice, viewModel.fillUps[curLen - 1].fillUpTotalPrice, viewModel.fillUps[curLen - 2].fillUpTotalPrice]
                    }
                    
                    if(viewModel.fillUps.count > 1){
                        viewModel.calcMpg()
                        efficiencyText = String(format: "%.2f mpg", viewModel.avgMpg)
                    }
                    else{
                        efficiencyText = String(format: "%.2f mpg", 0.0)
                    }
                    
                    
                }
            }
        }
    }
}

#Preview {
    HomeView()
}
