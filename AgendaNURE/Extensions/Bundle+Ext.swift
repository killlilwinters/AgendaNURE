//
//  Bundle+Ext.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 12.02.2026.
//

import SwiftUI
import UIKit

extension Bundle {
    var appVersion: String {
        let version = self.infoDictionary?["CFBundleShortVersionString"] as? String ?? "–"
        let build = self.infoDictionary?["CFBundleVersion"] as? String ?? "–"
        return "\(version) (\(build))"
    }
}
