//
//  GameStateManager.swift
//  DF757
//

import Foundation
import SwiftUI
import Combine

class GameStateManager: ObservableObject {
    static let shared = GameStateManager()
    
    @Published var globalStats: GlobalStats
    @Published var hasCompletedOnboarding: Bool
    
    private let statsKey = "globalStats"
    private let onboardingKey = "hasCompletedOnboarding"
    
    private init() {
        // Load stats
        if let data = UserDefaults.standard.data(forKey: statsKey),
           let decoded = try? JSONDecoder().decode(GlobalStats.self, from: data) {
            self.globalStats = decoded
        } else {
            self.globalStats = GlobalStats()
        }
        
        // Load onboarding status
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
    }
    
    func saveStats() {
        if let encoded = try? JSONEncoder().encode(globalStats) {
            UserDefaults.standard.set(encoded, forKey: statsKey)
        }
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingKey)
    }
    
    func resetProgress() {
        globalStats = GlobalStats()
        saveStats()
    }
    
    func completeLevel(gameType: GameType, difficulty: Difficulty, level: Int, score: Int, timePlayed: TimeInterval) {
        globalStats.updateProgress(for: gameType, difficulty: difficulty, levelCompleted: level, score: score, timePlayed: timePlayed)
        saveStats()
    }
    
    func getHighestLevel(for gameType: GameType, difficulty: Difficulty) -> Int {
        return globalStats.getProgress(for: gameType, difficulty: difficulty).highestLevelCompleted
    }
    
    func canPlayLevel(_ level: Int, for gameType: GameType, difficulty: Difficulty) -> Bool {
        let highestCompleted = getHighestLevel(for: gameType, difficulty: difficulty)
        return level <= highestCompleted + 1
    }
}

