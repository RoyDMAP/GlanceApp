//
//  HeartDetailView.swift
//  GlanceApp
//
//  Created by Roy Dimapilis on 10/17/25.
//

import SwiftUI

struct HeartDetailView: View {
    let bpm: Int
    
    #if os(watchOS)
    
    // Digital Crown support for scrubbing through history
    @State private var crownValue: Double = 0.0
    @State private var selectedTimeOffset: Int = 0
    
    // Mock historical data, will need Healthkit data for real application
    private let historicalBPM = [
        (hour: 0, bpm: 72),
        (hour: -1, bpm: 68),
        (hour: -2, bpm: 75),
        (hour: -3, bpm: 71),
        (hour: -4, bpm: 65)
    ]
    #endif

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "heart.fill")
                .font(.system(size: 32))
                .foregroundStyle(heartColor)
                .symbolEffect(.pulse, options: .repeating)
            
            Text("Heart Rate")
                .font(.system(.headline, design: .rounded))
            
            Text("\(displayedBPM)")
                .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                .contentTransition(.numericText())
            
            Text("bpm")
                .font(.system(.body, design: .rounded))
                .opacity(0.8)
            
            #if os(watchOS)
            if selectedTimeOffset != 0 {
                Text("\(abs(selectedTimeOffset))h ago")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
                    .transition(.opacity)
            }
            
            // Visual indicator of historical navigation
            if historicalBPM.count > 1 {
                HStack(spacing: 4) {
                    ForEach(0..<historicalBPM.count, id: \.self) { index in
                        Circle()
                            .fill(index == selectedTimeOffset ? Color.red : Color.gray.opacity(0.3))
                            .frame(width: 6, height: 6)
                    }
                }
                .padding(.top, 4)
            }
            
            Text("Turn Crown to see history")
                .font(.system(.caption2, design: .rounded))
                .foregroundStyle(.tertiary)
                .opacity(selectedTimeOffset == 0 ? 0.6 : 0)
            #endif
        }
        .padding()
        .navigationTitle("Heart")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
        #if os(watchOS)
        .accessibilityHint("Turn Digital Crown to view heart rate history")
        .focusable()
        .digitalCrownRotation(
            $crownValue,
            from: 0,
            through: Double(historicalBPM.count - 1),
            by: 1,
            sensitivity: .medium,
            isContinuous: false,
            isHapticFeedbackEnabled: true
        )
        .onChange(of: crownValue) { oldValue, newValue in
            let newIndex = Int(newValue.rounded())
            if newIndex != selectedTimeOffset {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTimeOffset = newIndex
                }
            }
        }
        #endif
    }
    
    /// Returns the BPM based on selected time offset
    private var displayedBPM: Int {
        #if os(watchOS)
        if selectedTimeOffset == 0 {
            return bpm
        }
        return historicalBPM[safe: selectedTimeOffset]?.bpm ?? bpm
        #else
        return bpm
        #endif
    }
    
    /// Changes heart color based on rate zone
    private var heartColor: Color {
        let currentBPM = displayedBPM
        if currentBPM < 60 {
            return .blue // Resting
        } else if currentBPM < 100 {
            return .red // Normal
        } else {
            return .orange // Elevated
        }
    }
    
    /// Accessibility text that adapts to platform
    private var accessibilityText: String {
        #if os(watchOS)
        return "Heart rate \(displayedBPM) beats per minute \(selectedTimeOffset != 0 ? "\(abs(selectedTimeOffset)) hours ago" : "")"
        #else
        return "Heart rate \(displayedBPM) beats per minute"
        #endif
    }
}
