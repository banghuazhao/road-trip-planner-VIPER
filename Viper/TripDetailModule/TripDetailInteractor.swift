import Combine
import MapKit

class TripDetailInteractor {
    private let trip: Trip
    private let model: DataModel
    let mapInfoProvider: MapDataProvider

    var tripName: String { trip.name }
    var tripNamePublisher: Published<String>.Publisher { trip.$name }

    @Published var totalDistance: Measurement<UnitLength> =
        Measurement(value: 0, unit: .meters)
    @Published var waypoints: [Waypoint] = []
    @Published var directions: [MKRoute] = []
    
    private var observerWaypointsTask: Task<Void, Never>?

    private var cancellables = Set<AnyCancellable>()

    init(trip: Trip, model: DataModel, mapInfoProvider: MapDataProvider) {
        self.trip = trip
        self.mapInfoProvider = mapInfoProvider
        self.model = model
        
        observeWaypoints()
    }
    
    deinit {
        observerWaypointsTask?.cancel()
    }
    
    private func observeWaypoints() {
        observerWaypointsTask?.cancel()
        observerWaypointsTask = Task { @MainActor [weak self, trip, mapInfoProvider] in
            for await waypoints in trip.$waypoints.values {
                guard !Task.isCancelled else { return }
                self?.waypoints = waypoints
                let distanceValue = await mapInfoProvider.totalDistance(for: waypoints)
                self?.totalDistance = Measurement(value: distanceValue, unit: UnitLength.meters)
                do {
                    self?.directions = try await mapInfoProvider.directions(for: waypoints)
                } catch {
                    self?.directions = []
                }
            }
        }
    }

    func setTripName(_ name: String) {
        trip.name = name
    }

    func save() {
        model.save()
    }

    func addWaypoint() {
        trip.addWaypoint()
    }

    func moveWaypoint(fromOffsets: IndexSet, toOffset: Int) {
        trip.waypoints.move(fromOffsets: fromOffsets, toOffset: toOffset)
    }

    func deleteWaypoint(atOffsets: IndexSet) {
        trip.waypoints.remove(atOffsets: atOffsets)
    }

    func updateWaypoints() {
        trip.waypoints = trip.waypoints
    }
}
