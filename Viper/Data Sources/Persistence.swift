import Foundation

fileprivate struct Envelope: Codable {
    let trips: [Trip]
}

/// This class can be refactored to save/load over a network instead of a local file
class Persistence {
    var localFile: URL {
        let fileURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("trips.json")
        print("In case you need to delete the database: \(fileURL)")
        return fileURL
    }

    var defaultFile: URL {
        return Bundle.main.url(forResource: "default", withExtension: "json")!
    }

    private func clear() {
        try? FileManager.default.removeItem(at: localFile)
    }

    func load() async -> [Trip] {
        if FileManager.default.fileExists(atPath: localFile.standardizedFileURL.path) {
            return await load(localFile)
        } else {
            return await loadDefault()
        }
    }

    func save(trips: [Trip]) {
        let envelope = Envelope(trips: trips)
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let data = try! encoder.encode(envelope)
        try! data.write(to: localFile)
    }

    private func loadSynchronously(_ file: URL) -> [Trip] {
        do {
            let data = try Data(contentsOf: file)
            let envelope = try JSONDecoder().decode(Envelope.self, from: data)
            return envelope.trips
        } catch {
            clear()
            return loadSynchronously(defaultFile)
        }
    }

    private func load(_ file: URL) async -> [Trip] {
        loadSynchronously(file)
    }

    func loadDefault() async -> [Trip] {
        await load(defaultFile)
    }

    func loadDefaultSync() -> [Trip] {
        loadSynchronously(defaultFile)
    }
}
