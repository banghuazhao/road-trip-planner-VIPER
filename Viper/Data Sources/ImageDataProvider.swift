
import Combine
import UIKit

protocol ImageDataProvider {
    func getEndImages(for trip: Trip) async -> [UIImage]
}

private struct PixabayResponse: Codable {
    struct Image: Codable {
        let largeImageURL: String
        let user: String
    }

    let hits: [Image]
}

// Get an API Key here: https://pixabay.com/accounts/register/
class PixabayImageDataProvider: ImageDataProvider {
    let apiKey = "Your_Pixabay_API_Key_Here"

    private func searchURL(query: String) -> URL {
        var components = URLComponents(string: "https://pixabay.com/api")!
        components.queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "image_type", value: "photo"),
        ]
        return components.url!
    }

    private func imageForQuery(query: String) async throws -> UIImage {
        let url = searchURL(query: query)
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(PixabayResponse.self, from: data)
        guard
            let urlString = response.hits.first?.largeImageURL,
            let largeImageURL = URL(string: urlString)
        else {
            throw CustomErrors.noData
        }
        let (imageData, _) = try await URLSession.shared.data(from: largeImageURL)
        guard let image = UIImage(data: imageData) else { throw CustomErrors.noData }
        return image
    }

    @MainActor
    func getEndImages(for trip: Trip) async -> [UIImage] {
        if trip.waypoints.count == 0 {
            return []
        }
        if trip.waypoints.count == 1 {
            do {
                let image = try await imageForQuery(query: trip.waypoints[0].name)
                return [image]
            } catch {
                return []
            }
        }

        do {
            async let start = imageForQuery(query: trip.waypoints[0].name)
            async let end = imageForQuery(query: trip.waypoints.last!.name)

            return await [try start, try end]
        } catch {
            return []
        }
    }
}
