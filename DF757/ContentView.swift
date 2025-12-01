//
//  ContentView.swift
//  DF757
//

import SwiftUI

struct ContentView: View {
    @StateObject private var gameState = GameStateManager.shared
    @State private var showOnboarding = false
    
    var body: some View {
        ZStack {
            if gameState.hasCompletedOnboarding {
                HomeView()
            } else {
                OnboardingView(showOnboarding: $showOnboarding)
            }
        }
        .onAppear {
            showOnboarding = !gameState.hasCompletedOnboarding
        }
    }
}

#Preview {
    ContentView()
}
