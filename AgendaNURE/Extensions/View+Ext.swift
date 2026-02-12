//
//  View+Ext.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 12.02.2026.
//

import SwiftUI

// MARK: - Conditional Liquid Glass Modifier
private struct ConditionalGlassModifier<S: Shape>: ViewModifier {
    let shape: S
    let fallbackBackground: AnyShapeStyle
    let tintColor: Color?
    
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            if let tintColor {
                content
                    .glassEffect(.regular.tint(tintColor.opacity(0.6)), in: shape)
            } else {
                content
                    .glassEffect(.regular, in: shape)
            }
        } else {
            content
                .background(shape.fill(fallbackBackground))
        }
    }
}

extension View {
    func conditionalGlass<S: Shape>(
        shape: S,
        fallbackBackground: some ShapeStyle,
        tintColor: Color? = nil
    ) -> some View {
        modifier(
            ConditionalGlassModifier(
                shape: shape,
                fallbackBackground: AnyShapeStyle(fallbackBackground),
                tintColor: tintColor
            )
        )
    }
}
