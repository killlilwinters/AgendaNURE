//
//  AboutAppView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 12.02.2026.
//

import SwiftUI

struct AboutAppView: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.cachesManager) var cachesManager
    
    private let appVersion: String = {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "–"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "–"
        return "\(version) (\(build))"
    }()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // MARK: - App Icon + Name
                appHeader
                
                // MARK: - Developers
                developersCard
                
                // MARK: - Acknowledgements
                acknowledgementsCard
                
                // MARK: - Links
                linksSection
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - App Header
    private var appHeader: some View {
        VStack(spacing: 14) {
            // App icon representation
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.53, green: 0.80, blue: 1.0),
                                Color(red: 0.54, green: 0.52, blue: 0.97)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 88, height: 88)
                    .shadow(color: Color(red: 0.54, green: 0.52, blue: 0.97).opacity(0.35), radius: 16, y: 6)
                
                Image(systemName: "building.columns.fill")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(.top, 16)
            
            VStack(spacing: 4) {
                Text("AgendaNURE")
                    .font(.title2.weight(.bold))
                
                Text("Version \(appVersion)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: - Developers Card
    private var developersCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Team", systemImage: "person.2.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            
            VStack(spacing: 10) {
                developerRow(
                    name: "Maksym Horobets",
                    role: "Developer"
                )
                
                Divider()
                
                developerRow(
                    name: "Heorhii Kyrylenko",
                    role: "Publisher"
                )
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
    
    private func developerRow(name: String, role: String) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.53, green: 0.80, blue: 1.0),
                            Color(red: 0.54, green: 0.52, blue: 0.97)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 36, height: 36)
                .overlay {
                    Text(String(name.prefix(1)))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                }
            
            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(.subheadline.weight(.medium))
                Text(role)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
    }
    
    // MARK: - Acknowledgements Card
    private var acknowledgementsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("About", systemImage: "info.circle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            
            Text("This app is brought to you with love by enthusiasts and is not related to the university itself or any of its processes.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Divider()
            
            HStack(spacing: 8) {
                Image(systemName: "server.rack")
                    .font(.subheadline)
                    .foregroundStyle(.blue)
                
                Text("Powered by Mindenit's API")
                    .font(.subheadline.weight(.medium))
            }
            
            Text("Thank you for providing such an amazing service.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
    
    // MARK: - Links
    private var linksSection: some View {
        VStack(spacing: 0) {
            linkRow(
                icon: "apps.iphone",
                label: "More by us",
                tint: .blue
            ) {
                if let url = URL(string: "https://apps.apple.com/ua/developer/george-kyrylenko/id1559597037") {
                    openURL(url)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
    
    private func linkRow(
        icon: String,
        label: LocalizedStringKey,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(tint.opacity(0.12))
                        .frame(width: 30, height: 30)
                    
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(tint)
                }
                
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }
}

#Preview {
    NavigationStack {
        AboutAppView()
    }
}
