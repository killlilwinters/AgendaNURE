//
//  AppHeaderView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 12.02.2026.
//

import SwiftUI

struct AppHeaderView: View {
    let icon: String
    let title: LocalizedStringKey
    let versionText: LocalizedStringKey?
    let gradientColors: [Color] = [
        Color(red: 0.53, green: 0.80, blue: 1.0),
        Color(red: 0.54, green: 0.52, blue: 0.97)
    ]

    var body: some View {
        VStack(spacing: 14) {
            // App icon representation
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: gradientColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 88, height: 88)
                    .shadow(
                        color: gradientColors.last?.opacity(0.35) ?? .black.opacity(0.2),
                        radius: 16,
                        y: 6
                    )

                Image(systemName: icon)
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(.top, 16)

            VStack(spacing: 4) {
                Text(title)
                    .font(.title2.weight(.bold))

                if let versionText {
                    Text(versionText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
