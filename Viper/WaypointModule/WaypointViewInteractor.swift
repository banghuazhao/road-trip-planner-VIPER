

import Combine
import CoreLocation
import Foundation

class WaypointViewInteractor {
    private let waypoint: Waypoint
    private let mapInfoProvider: MapDataProvider

    init(waypoint: Waypoint, mapInfoProvider: MapDataProvider) {
        self.waypoint = waypoint
        self.mapInfoProvider = mapInfoProvider
    }

    func getLocation(for address: String) async throws -> CLPlacemark {
        try await mapInfoProvider.getLocation(for: address)
    }

    func apply(name: String, location: CLLocationCoordinate2D) {
        waypoint.name = name
        waypoint.location = location
    }
}
