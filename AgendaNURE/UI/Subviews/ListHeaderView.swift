//
//  ListHeaderView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 10.10.2025.
//

import SwiftUI

struct ListHeaderView<S: ShapeStyle>: View {
    // MARK: Modified bits
    var badgeText: String? = nil
    
    // MARK: - Configurable bits
    var icon: String
    var iconColor: Color
    var iconBackground: S

    var title: String
    var description: String?

    var showsToggle: Bool
    var toggleLabel: String
    @Binding var isToggleOn: Bool

    // MARK: - Init with defaults
    init(
        icon: String = "square.and.arrow.up",
        iconColor: Color = .white,
        iconBackground: S,
        title: String,
        description: String? = nil,
        showsToggle: Bool = false,
        toggleLabel: String = "",
        isToggleOn: Binding<Bool> = .constant(false)
    ) {
        self.icon = icon
        self.iconColor = iconColor
        self.iconBackground = iconBackground
        self.title = title
        self.description = description
        self.showsToggle = showsToggle
        self.toggleLabel = toggleLabel
        self._isToggleOn = isToggleOn
    }

    // MARK: - Body
    var body: some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 25)
                .fill(iconBackground)
                .overlay {
                    Image(systemName: icon)
                        .font(.title)
                        .foregroundStyle(iconColor)
                }
                .aspectRatio(1, contentMode: .fit)
                .containerRelativeFrame(.horizontal) { size, _ in
                    size / 6
                }
                .overlay(alignment: .topTrailing) {
                    if let badgeText {
                        Text(badgeText)
                            .font(.caption.bold())
                            .foregroundColor(.white)
                            .padding(6)
                            .background(.red.gradient)
                            .clipShape(Capsule())
                            .offset(x: 20, y: -10)
                    }
                }

            Text(title)
                .font(.title2.bold())

            if let description {
                Text(description)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            if showsToggle {
                VStack(spacing: 15) {
                    Divider()
                    Toggle(toggleLabel, isOn: $isToggleOn)
                }
                .padding([.horizontal, .top])
            }
        }
        .containerRelativeFrame([.horizontal])
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 30)
                .fill(.background)
        )
    }
    
    func badge(_ text: String) -> some View {
        var copy = self
        copy.badgeText = text
        return copy
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 30) {
        ListHeaderView(
            iconBackground: LinearGradient(
                colors: [.blue, .purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing),
            title: "Share Report",
            description: "Send your progress data to others.",
            showsToggle: true,
            toggleLabel: "Include extra info",
            isToggleOn: .constant(true)
        )
        .badge("BETA")
        .border(.blue)

        ListHeaderView(
            icon: "flame.fill",
            iconBackground: .orange.gradient,
            title: "Daily Streak",
            isToggleOn: .constant(false)
        )
        .badge("Flaming!")
        .border(.orange)
    }
    .padding()
}
