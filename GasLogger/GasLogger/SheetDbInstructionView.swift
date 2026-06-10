import SwiftUI

struct SheetDbInstructionView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    Text("SheetsDB allows GasLogger to write fill-up data to a Google Spreadsheet. To set up, navigate to ")
                        + Text("https://sheetdb.io/")
                            .foregroundColor(.blue)
                            .underline()

                    Divider()

                    VStack(alignment: .leading, spacing: 16) {
                        StepView(number: 1, text: "Log in via your Google account, then click on **\"Create a new API\"**.")

                        StepView(number: 2, text: "In a new tab, open Google Sheets and create a new spreadsheet. Add the following columns in row 1:\n**id, total_price, time, gallon_per_price, gallons, location, fuel_grade, swift_uuid, mileage**")

                        StepView(number: 3, text: "Click **Share** on the top-right corner of the spreadsheet and copy the link.")

                        StepView(number: 4, text: "Go back to SheetsDB, paste the link you just copied, and click **\"Create API\"**.")

                        StepView(number: 5, text: "The page will give you a URL that starts with **\"https://sheetdb.io\"**. Copy it and return to GasLogger.")

                        StepView(number: 6, text: "Paste the SheetsDB URL into the **\"SheetsDB API URL\"** field in the SheetsDB section and tap **Connect**.")
                    }
                }
                .padding()
            }
            .navigationTitle("How to use SheetsDB")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct StepView: View {
    let number: Int
    let text: LocalizedStringKey

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.headline)
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(Circle().fill(Color.accentColor))

            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#Preview {
    SheetDbInstructionView()
}
