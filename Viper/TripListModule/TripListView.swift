

import SwiftUI

struct TripListView: View {
    @ObservedObject var presenter: TripListPresenter

    var body: some View {
        List {
            ForEach(presenter.trips) { item in
                presenter.linkBuilder(for: item) {
                    TripListCell(trip: item)
                        .frame(height: 240)
                }
            }
            .onDelete(perform: presenter.deleteTrip)
        }
        .animation(.default, value: presenter.trips)
        .navigationBarTitle("Roadtrips", displayMode: .inline)
        .navigationBarItems(trailing: presenter.makeAddNewButton())
    }
}

#Preview {
    let model = DataModel.sample
    let interactor = TripListInteractor(model: model)
    let presenter = TripListPresenter(interactor: interactor)
    return NavigationView {
        TripListView(presenter: presenter)
    }
}
