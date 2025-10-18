//
//  GlanceVM.swift
//  GlanceApp
//
//  Created by Roy Dimapilis on 10/17/25.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class GlanceVM: ObservableObject {
    @Published var snapshot = FitnessSnapshot(time: .now, heartBPM: 72, steps: 1240)
    
    // Separate animation tasks for Heart and Steps
    private var heartAnimationTask: Task<Void, Never>?
    private var stepsAnimationTask: Task<Void, Never>?
    
    //
    func refreshMock() {
        let delta = Int.random(in: -3...3)
        
        // Steps increment more realistically, simulate small increases
        let stepDelta = Int.random(in: 0...60)
        
        let newHeartBPM = max(48, min(180, snapshot.heartBPM + delta))
        let newSteps = snapshot.steps + stepDelta
        
        // Update time immediately
        let newTime = Date.now
        
        // count-up for heart rate
        animateHeartRate(from: snapshot.heartBPM, to: newHeartBPM, newTime: newTime)
        
        // Animate steps
        animateSteps(from: snapshot.steps, to: newSteps, newTime: newTime)
    }
    
    // MARK: - Animation Helpers
    
    private func animateHeartRate(from start: Int, to end: Int, newTime: Date) {
        heartAnimationTask?.cancel()
        
        heartAnimationTask = Task {
            let steps = 20
            let difference = end - start
            let stepDuration = 0.5 / Double(steps)
            
            for step in 1...steps {
                guard !Task.isCancelled else { return }
                
                let progress = Double(step) / Double(steps)
                let easedProgress = easeInOutQuad(progress)
                let currentValue = start + Int(Double(difference) * easedProgress)
                
                snapshot = FitnessSnapshot(
                    time: newTime,
                    heartBPM: currentValue,
                    steps: snapshot.steps
                )
                
                try? await Task.sleep(for: .milliseconds(Int(stepDuration * 1000)))
            }
            
            // Ensure we end on the exact value
            snapshot = FitnessSnapshot(
                time: newTime,
                heartBPM: end,
                steps: snapshot.steps
            )
        }
    }
    
    private func animateSteps(from start: Int, to end: Int, newTime: Date) {
        stepsAnimationTask?.cancel()
        
        stepsAnimationTask = Task {
            let steps = 20
            let difference = end - start
            let stepDuration = 0.6 / Double(steps)
            
            for step in 1...steps {
                guard !Task.isCancelled else { return }
                
                let progress = Double(step) / Double(steps)
                let easedProgress = easeInOutQuad(progress)
                let currentValue = start + Int(Double(difference) * easedProgress)
                
                snapshot = FitnessSnapshot(
                    time: newTime,
                    heartBPM: snapshot.heartBPM,
                    steps: currentValue
                )
                
                try? await Task.sleep(for: .milliseconds(Int(stepDuration * 1000)))
            }
            
            // Ensure we end on the exact value
            snapshot = FitnessSnapshot(
                time: newTime,
                heartBPM: snapshot.heartBPM,
                steps: end
            )
        }
    }
    
    //Ease-in-out quadratic function for smooth animation
    private func easeInOutQuad(_ t: Double) -> Double {
        if t < 0.5 {
            return 2 * t * t
        } else {
            return -1 + (4 - 2 * t) * t
        }
    }
}

