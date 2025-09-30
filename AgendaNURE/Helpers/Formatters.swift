//
//  Formatters.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import Foundation

enum Formatters {

    static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    static let verticalDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, dd MMMM"
        return formatter
    }()

    static let horizontalDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM, EE"
        return formatter
    }()

    static let detailFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy, HH:mm"
        return formatter
    }()
}
