//
//  String+Ext.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 11.02.2026.
//

import Foundation

extension String {
    var filterByLetterAndNumber: Self {
        filter { $0.isLetter || $0.isNumber }
    }
}
