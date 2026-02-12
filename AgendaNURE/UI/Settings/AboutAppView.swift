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
    
    var body: some View {
        List {
            // MARK: - App Icon + Name
            appHeader
                .listRowBackground(Color.clear)
                .frame(maxWidth: .infinity, alignment: .center)
            
            // MARK: - Developers
            developersCard
            
            // MARK: - Acknowledgements
            acknowledgementsCard
            
            // MARK: - Links
            linksSection
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - App Header
    private var appHeader: some View {
        AppHeaderView(
            icon: "building.columns.fill",
            title: "AgendaNURE",
            versionText: "Version \(Bundle.main.appVersion)"
        )
    }
    
    // MARK: - Developers Card
    @ViewBuilder
    private var developersCard: some View {
        Section(
            header: Label("Team", systemImage: "person.2.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
        ) {
            developerRow(
                name: "Maksym Horobets",
                role: "Developer"
            )
            
            developerRow(
                name: "Heorhii Kyrylenko",
                role: "Publisher"
            )
        }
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
        Section(
            header: Label("About", systemImage: "info.circle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
        ) {
            
            Text("This app is brought to you with love by enthusiasts and is not related to the university itself or any of its processes.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            HStack(spacing: 8) {
                Image(systemName: "server.rack")
                    .font(.subheadline)
                    .foregroundStyle(.blue)
                
                VStack(alignment: .leading) {
                    Text("Powered by Mindenit's API")
                        .font(.subheadline.weight(.medium))
                    Text("Thank you for providing such an amazing service.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    // MARK: - Links
    private var linksSection: some View {
        HStack {
            LinkRow(
                icon: "apps.iphone",
                label: "More by us",
                tint: .blue
            ) {
                if let url = URL(string: "https://apps.apple.com/ua/developer/george-kyrylenko/id1559597037") {
                    openURL(url)
                }
            }
            
            Image(systemName: "arrow.up.right")
                .foregroundStyle(.blue.opacity(0.5))
        }
    }
}

#Preview {
    NavigationStack {
        AboutAppView()
    }
}
