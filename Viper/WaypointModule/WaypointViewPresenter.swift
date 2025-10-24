
import Combine
import CoreLocation
import SwiftUI

class WaypointViewPresenter: ObservableObject {
    @Published var query: String = ""

    @Published var info: String = "No results"
    @Published var name: String = "unknown"
    @Published var location: CLLocationCoordinate2D
    @Published var isValid: Bool = false

    private var cancellables = Set<AnyCancellable>()

    private let interactor: WaypointViewInteractor

    init(waypoint: Waypoint, interactor: WaypointViewInteractor) {
        self.interactor = interactor
        location = waypoint.location
        query = waypoint.name

        $query
            .debounce(for: 0.5, scheduler: DispatchQueue.main)
            .sink { [weak self] value in
                Task {
                    await self?.onChangeOfQuery(value)
                }
            }
            .store(in: &cancellables)
    }

    func onChangeOfQuery(_ query: String) async {
        guard let suggestion = try? await interactor.getLocation(for: query) else {
            isValid = false
            return
        }
        info = formatInfo(suggestion)
        name = suggestion.name ?? "unknown"
        location = suggestion.location?.coordinate ?? CLLocationCoordinate2D(latitude: 0, longitude: 0)
        isValid = true
    }

    func didTapUseThis() {
        interactor.apply(name: name, location: location)
    }

    private func formatInfo(_ placemark: CLPlacemark) -> String {
        var info = placemark.name ?? "unknown"
        if let city = placemark.locality {
            info += ", \(city)"
        }
        if let state = placemark.administrativeArea {
            info += ", \(state)"
        }
        return info
    }
}
