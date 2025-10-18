//
//  GlanceView.swift
//  GlanceApp
//
//  Created by Roy Dimapilis on 10/17/25.
//

import SwiftUI

struct GlanceView: View {
    @ObservedObject var vm: GlanceVM
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        NavigationStack {
            VStack(spacing: adaptiveSpacing) {
                // Time (glance-first)
                Text(vm.snapshot.time, style: .time)
                    .font(.system(adaptiveTitleSize, design: .rounded).weight(.medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .accessibilityLabel("Time")
                    .accessibilityValue(Text(vm.snapshot.time, style: .time))
                    .transition(.opacity)

                HStack(spacing: adaptiveSpacing) {
                    NavigationLink {
                        HeartDetailView(bpm: vm.snapshot.heartBPM)
                    } label: {
                        MetricCard(
                            title: "Heart",
                            value: "\(vm.snapshot.heartBPM)",
                            unit: "bpm",
                            accessibilityHint: "Opens heart rate details"
                        )
                    }
                    .sensoryFeedback(.selection, trigger: vm.snapshot.heartBPM)

                    NavigationLink {
                        StepsDetailView(steps: vm.snapshot.steps)
                    } label: {
                        MetricCard(
                            title: "Steps",
                            value: "\(vm.snapshot.steps)",
                            unit: nil,
                            accessibilityHint: "Opens steps details"
                        )
                    }
                    .sensoryFeedback(.selection, trigger: vm.snapshot.steps)
                }
                .transition(.scale.combined(with: .opacity))

                Button("Refresh") {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        vm.refreshMock()
                    }
                }
                .buttonStyle(.borderedProminent)
                .font(.system(.footnote, design: .rounded))
                .accessibilityHint("Updates sensor data")
                .sensoryFeedback(.success, trigger: vm.snapshot.time)
            }
            .padding(.horizontal, adaptivePadding)
            .animation(.easeInOut(duration: 0.3), value: vm.snapshot)
            .containerBackground(for: .navigation) {
                backgroundGradient
            }
        }
    }
    
    // MARK: - Adaptive Layout
    
    private var adaptiveSpacing: CGFloat {
        dynamicTypeSize >= .accessibility1 ? 6 : 8
    }
    
    private var adaptivePadding: CGFloat {
        dynamicTypeSize >= .accessibility1 ? 6 : 8
    }
    
    private var adaptiveTitleSize: Font.TextStyle {
        dynamicTypeSize >= .accessibility1 ? .body : .title3
    }
    
    // MARK: - Color Modes
    
    @ViewBuilder
    private var backgroundGradient: some View {
        if scheme == .dark {
            // Pure black for OLED power saving
            Color.black
        } else {
            // Subtle gradient for light mode using watchOS-compatible colors
            LinearGradient(
                colors: [Color(white: 0.95), Color(white: 0.88)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}
