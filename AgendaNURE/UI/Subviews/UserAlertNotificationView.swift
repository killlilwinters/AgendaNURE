//
//  UserAlertNotificationView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 10.10.2025.
//

import SwiftUI

struct UserAlertNotificationView: View {
    var title: String
    var subtitle: String
    var color: Color

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.title2.bold())
            Text(subtitle)
                .multilineTextAlignment(.center)
                .font(.subheadline)
                .padding(.horizontal, 5)
        }
        .containerRelativeFrame([.horizontal])
        .padding(.vertical)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(color.opacity(0.2))
        )
        .foregroundStyle(color)
    }
}

#Preview {
    UserAlertNotificationView(
        title: "Notifications Disabled",
        subtitle: "The notifications for this app are currently disabled so these settings will not take effect. Go to system settings to enable them again.",
        color: .orange
    )
}
