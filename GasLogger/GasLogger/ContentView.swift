import SwiftUICore
import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            DataView()
                .tabItem{
                    Image(systemName: "books.vertical")
                    Text("Data")
                }

            ProfileView()
                .tabItem {
                    Image(systemName: "person")
                    Text("Me")
                }
        }
    }
}

#Preview {
    ContentView()
}

