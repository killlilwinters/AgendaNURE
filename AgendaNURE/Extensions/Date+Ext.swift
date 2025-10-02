//
//  Date+Ext.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 02.10.2025.
//

import Foundation

extension Date {
    var dayID: Int {
        let startOfDay = Calendar.current.startOfDay(for: self)
        return Int(startOfDay.timeIntervalSince1970)
    }
}
