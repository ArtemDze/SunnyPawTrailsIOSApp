//
//  RootView.swift
//  Sunny Paw Trails
//

import SwiftUI
import SwiftData

struct RootView: View {
    @AppStorage(AppStorageKeys.hasOnboarded) private var hasOnboarded = false
    @AppStorage(AppStorageKeys.darkModeEnabled) private var darkModeEnabled = false
    @State private var showLaunch = true

    var body: some View {
        Group {
            if showLaunch {
                LaunchView {
                    showLaunch = false
                }
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
            } else if hasOnboarded {
                MainTabView()
                    .transition(.opacity)
            } else {
                OnboardingView()
                    .transition(.opacity.combined(with: .scale(scale: 1.02)))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: showLaunch)
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: hasOnboarded)
        .preferredColorScheme(darkModeEnabled ? .dark : nil)
    }
}

#Preview {
    RootView()
        .modelContainer(for: [DogProfile.self, TrainingProgram.self], inMemory: true)
}
