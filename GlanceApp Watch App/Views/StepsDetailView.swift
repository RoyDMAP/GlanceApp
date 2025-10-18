import SwiftUI

struct StepReading: Identifiable {
    let id = UUID()
    let hoursAgo: Int
    let steps: Int
    
    var displayText: String {
        hoursAgo == 0 ? "Now" : "\(abs(hoursAgo))h ago"
    }
}

struct StepsDetailView: View {
    let steps: Int
    
    #if os(watchOS)
    @State private var crownValue: Double = 0.0
    @State private var selectedTimeOffset: Int = 0
    
    private let historicalSteps = [
        StepReading(hoursAgo: 0, steps: 1240),
        StepReading(hoursAgo: -1, steps: 1180),
        StepReading(hoursAgo: -2, steps: 1090),
        StepReading(hoursAgo: -3, steps: 980),
        StepReading(hoursAgo: -4, steps: 850)
    ]
    #endif
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Steps Today")
                .font(.system(.headline, design: .rounded))
            
            Text("\(displayedSteps)")
                .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                .contentTransition(.numericText())
            
            #if os(watchOS)
            if selectedTimeOffset != 0 {
                Text("\(abs(selectedTimeOffset))h ago")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
                    .transition(.opacity)
            }
            
            if historicalSteps.count > 1 {
                HStack(spacing: 4) {
                    ForEach(historicalSteps.indices, id: \.self) { index in
                        Circle()
                            .fill(index == selectedTimeOffset ? Color.accentColor : Color.gray.opacity(0.3))
                            .frame(width: 6, height: 6)
                    }
                }
                .padding(.top, 4)
            }
            
            Text("Turn Crown for history")
                .font(.system(.caption2, design: .rounded))
                .foregroundStyle(.tertiary)
                .opacity(selectedTimeOffset == 0 ? 0.6 : 0)
            #endif
        }
        .padding()
        .navigationTitle("Steps")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
        #if os(watchOS)
        .accessibilityHint("Turn Digital Crown for step history")
        .focusable()
        .digitalCrownRotation(
            $crownValue,
            from: 0,
            through: Double(historicalSteps.count - 1),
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
    
    private var displayedSteps: Int {
        #if os(watchOS)
        if selectedTimeOffset == 0 {
            return steps
        }
        guard selectedTimeOffset >= 0 && selectedTimeOffset < historicalSteps.count else {
            return steps
        }
        return historicalSteps[selectedTimeOffset].steps
        #else
        return steps
        #endif
    }
    
    private var accessibilityText: String {
        #if os(watchOS)
        return "Steps \(displayedSteps) \(selectedTimeOffset != 0 ? "\(abs(selectedTimeOffset)) hours ago" : "today")"
        #else
        return "Steps \(displayedSteps) today"
        #endif
    }
}
