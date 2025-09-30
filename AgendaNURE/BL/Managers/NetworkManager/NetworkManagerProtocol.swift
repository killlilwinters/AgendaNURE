//
//  NetworkManagerProtocol.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
}

protocol NetworkManager: Sendable {
    func makeRequest<T: Decodable>(with url: URL, method: HTTPMethod) async throws -> T
}
