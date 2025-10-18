//
//  MetricCard.swift
//  GlanceApp
//
//  Created by Roy Dimapilis on 10/17/25.
//

import SwiftUI

struct MetricCard: View {
    let title: String
    let value: String
    let unit: String?
    let accessibilityHint: String
    
    @Environment(\.colorScheme) private var scheme
    
    var body: some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(.caption2, design: .rounded))
                .opacity(0.7)
                .foregroundStyle(textColor)
            
            Text(value)
                .font(.system(.title2, design: .rounded).weight(.semibold))
                .minimumScaleFactor(0.7)
                .contentTransition(.numericText())
                .foregroundStyle(textColor)
            
            if let unit {
                Text(unit)
                    .font(.system(.footnote, design: .rounded))
                    .opacity(0.7)
                    .foregroundStyle(textColor)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title) \(value) \(unit ?? "")")
        .accessibilityHint(accessibilityHint)
    }
    
    // MARK: - High Contrast Colors
    
    // Ensures sufficien contrast in both modes
    private var textColor: Color {
        scheme == .dark ? .white : .primary
    }
    
    // Material background with better contrast
    private var cardBackground: some ShapeStyle {
        scheme == .dark
            ? AnyShapeStyle(.thickMaterial)
            : AnyShapeStyle(.thinMaterial)
    }
}
