//
//  LiveNetworkManager.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import Foundation

final class LiveNetworkManager: NetworkManager {
    func makeRequest<T>(with url: URL, method: HTTPMethod) async throws -> T where T : Decodable {
        let request = URLRequest(url: url)
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(T.self, from: data)
    }
}
