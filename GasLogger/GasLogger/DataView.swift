//
//  DataView.swift
//  GasLogger
//
//  Created by Carl on 4/2/25.
//
import SwiftUI

struct DataView: View {
    @StateObject private var viewModel = FillUpViewModel()
    @State private var launchAddFillUpPage = false
    
    
    // delete fill up responder
    func deleteFillUp(at offsets: IndexSet) {
        for index in offsets {
            let fillUpToDelete = viewModel.fillUps[index]
            print("deleting: \(fillUpToDelete)")
            viewModel.deleteFillUp(fillUpId: fillUpToDelete.id)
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
                            Text("You have no fillups")
                                .font(.title2)
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        List {
                            ForEach(Array(viewModel.fillUps.enumerated()), id: \.element.id) { index, item in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("\(item.fillUpGallonAmount, specifier: "%.2f") gal @ $\(item.fillUpPerGallonPrice, specifier: "%.2f")/gal")
                                        .font(.title3)
                                        .fontWeight(.semibold)

                                    Text("\(item.fillUpTotalPrice, specifier: "%.2f")$")
                                        .font(.title)
                                        .foregroundColor(.secondary)

                                    Text("\(item.fillUpMileage, specifier: "%.2f") miles")

                                    if index > 0 {
                                        let previous = viewModel.fillUps[index - 1]
                                        let milesDriven = item.fillUpMileage - previous.fillUpMileage
                                        let mpg = milesDriven / item.fillUpGallonAmount
                                        Text("\(mpg, specifier: "%.2f") MPG")
                                            .font(.largeTitle)
                                    } else {
                                        Text("First fill up")
                                    }

                                    Text("\(item.fillUpTime.formatted(date: .abbreviated, time: .shortened))")
                                        .font(.caption)
                                }
                                .padding(.vertical, 6)
                            }
                            .onDelete(perform: deleteFillUp)
                        }
                    }
                }
                .frame(maxHeight: .infinity)
                .onAppear {
                    Task{
                        await viewModel.fetchFillUps()
                    }
                }
                .ignoresSafeArea(.keyboard)
                
                // Bottom Button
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
            }
            
            // hidden navigation link to go to new page
            NavigationLink(destination: AddFillUpView(), isActive: $launchAddFillUpPage) {
                EmptyView()
            }
        }
    }
}

#Preview {
    DataView()
}
