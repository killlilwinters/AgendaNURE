//
//  LinkRow.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 12.02.2026.
//

import SwiftUI

struct LinkRow: View {
    let icon: String
    let label: LocalizedStringKey
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            _LinkRowContent(icon: icon, label: label, tint: tint)
        }
        .buttonStyle(.plain)
        .foregroundStyle(tint)
    }
}

struct NavigationLinkRow<V>: View where V : View {
    let icon: String
    let label: LocalizedStringKey
    let tint: Color
    let destination: () -> V

    var body: some View {
        NavigationLink(destination: destination) {
            _LinkRowContent(icon: icon, label: label, tint: tint)
        }
    }
}

private struct _LinkRowContent: View {
    let icon: String
    let label: LocalizedStringKey
    let tint: Color
    
    var body: some View {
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
        }
    }
}

#Preview {
    LinkRow(
        icon: "gear",
        label: "Settings",
        tint: .blue
    ) {
        print("Tapped")
    }
}
