import SwiftUI

struct HomeView: View {
    
    // state vars
    @State private var launchAddFillUpPage = false
    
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
                            Text("You logged 3 fuel-ups this week.")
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
                            Text("72.5 mpg")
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
                            Text("Fuel use graph")
                                .font(.title2)
                                .fontWeight(.bold)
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
                            Text("Fuel cost graph")
                                .font(.title2)
                                .fontWeight(.bold)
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
        }
        }
}

#Preview {
    HomeView()
}
