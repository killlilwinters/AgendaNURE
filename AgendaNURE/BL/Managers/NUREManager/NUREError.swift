//
//  NUREError.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 02.10.2025.
//

import Foundation

enum NUREError: Error, LocalizedError {
    case networkError(Error)
    case noDataFound
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .networkError(let error):
            "A network error occurred: \(error.localizedDescription)"
        case .noDataFound:
            "The requested data could not be found."
        case .unknown(let error):
            "An unknown error occurred: \(error.localizedDescription)"
        }
    }
}
