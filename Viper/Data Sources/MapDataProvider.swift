import CoreLocation
import Foundation
import MapKit

protocol MapDataProvider {
    func getLocation(for address: String) async throws -> CLPlacemark
    func directions(for waypoints: [Waypoint]) async throws -> [MKRoute]
    func totalDistance(for trip: [Waypoint]) async -> Double
}

enum CustomErrors: String, Error {
    case unknown
    case noData
}

class RealMapDataProvider: MapDataProvider {
    let geocoder = CLGeocoder()

    func getLocation(for address: String) async throws -> CLPlacemark {
        let placemarks = try await geocoder.geocodeAddressString(address)
        guard let placemark = placemarks.first else {
            throw CustomErrors.unknown
        }
        return placemark
    }

    @MainActor
    func directions(for waypoints: [Waypoint]) async throws -> [MKRoute] {
        guard waypoints.count > 1 else {
            return []
        }

        return try await withThrowingTaskGroup(of: MKRoute?.self) { group in
            for index in 0 ..< waypoints.count - 1 {
                let start = waypoints[index]
                let end = waypoints[index + 1]

                let request = MKDirections.Request()
                request.transportType = .automobile
                request.source = start.mapItem
                request.destination = end.mapItem

                let directions = MKDirections(request: request)

                group.addTask {
                    try await directions.calculate().routes.first
                }
            }
            var routes = [MKRoute]()

            for try await route in group {
                if let route = route {
                    routes.append(route)
                }
            }

            return routes
        }
    }

    func totalDistance(for trip: [Waypoint]) async -> Double {
        do {
            return try await directions(for: trip)
                .map(\.distance)
                .reduce(0, +)
        } catch {
            return 0.0
        }
    }
}

extension CLLocationCoordinate2D {
    static var timesSquare: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: 40.757, longitude: -73.986) }
}
