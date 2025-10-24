import Foundation

final class DataModel {
    private let persistence: Persistence = Persistence()

    @Published var trips: [Trip] = []

    @MainActor
    func load() async {
        await trips = persistence.load()
    }

    func save() {
        persistence.save(trips: trips)
    }

    func loadDefault() async {
        trips = await persistence.loadDefault()
    }
    
    func loadDefaultSync() {
        trips = persistence.loadDefaultSync()
    }

    func pushNewTrip() {
        let new = Trip()
        new.name = "New Trip"
        trips.insert(new, at: 0)
    }

    func removeTrip(trip: Trip) {
        trips.removeAll { $0.id == trip.id }
    }
}

extension DataModel: ObservableObject {}

/// Extension for SwiftUI previews
#if DEBUG
    extension DataModel {
        static var sample: DataModel {
            let model = DataModel()
            model.loadDefaultSync()
            return model
        }
    }
#endif
