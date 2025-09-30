//
//  Response.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

struct Response<T: Codable>: Codable {
    let success: Bool
    let data: [T]
    let message: String?
    let error: String?
}
