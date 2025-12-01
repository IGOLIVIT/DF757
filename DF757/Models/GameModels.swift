//
//  GameModels.swift
//  DF757
//

import Foundation
import SwiftUI

// MARK: - Difficulty
enum Difficulty: String, CaseIterable, Codable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
}

// MARK: - Game Type
enum GameType: String, CaseIterable, Codable {
    case pulsePattern = "Pulse Pattern Rush"
    case fragmentTrail = "Fragment Trail Shift"
    case orbBalance = "Orb Balance Cascade"
    
    var description: String {
        switch self {
        case .pulsePattern:
            return "Tap glowing sequences in perfect order"
        case .fragmentTrail:
            return "Align fragments to form the pattern"
        case .orbBalance:
            return "Catch the right orbs, avoid the wrong"
        }
    }
    
    var icon: String {
        switch self {
        case .pulsePattern:
            return "circle.grid.3x3.fill"
        case .fragmentTrail:
            return "square.grid.3x2.fill"
        case .orbBalance:
            return "circle.hexagongrid.fill"
        }
    }
}

// MARK: - Game Progress
struct GameProgress: Codable {
    var gameType: GameType
    var difficulty: Difficulty
    var currentLevel: Int
    var highestLevelCompleted: Int
    var totalPlays: Int
    var bestScore: Int
    
    init(gameType: GameType, difficulty: Difficulty) {
        self.gameType = gameType
        self.difficulty = difficulty
        self.currentLevel = 1
        self.highestLevelCompleted = 0
        self.totalPlays = 0
        self.bestScore = 0
    }
}

// MARK: - Global Stats
struct GlobalStats: Codable {
    var totalLevelsCompleted: Int = 0
    var shardsOfFlow: Int = 0
    var totalTimePlayed: TimeInterval = 0
    var gamesProgress: [String: GameProgress] = [:]
    
    mutating func updateProgress(for gameType: GameType, difficulty: Difficulty, levelCompleted: Int, score: Int, timePlayed: TimeInterval) {
        let key = "\(gameType.rawValue)_\(difficulty.rawValue)"
        
        if var progress = gamesProgress[key] {
            progress.totalPlays += 1
            if levelCompleted > progress.highestLevelCompleted {
                progress.highestLevelCompleted = levelCompleted
                totalLevelsCompleted += 1
                shardsOfFlow += calculateShards(for: difficulty, level: levelCompleted)
            }
            if score > progress.bestScore {
                progress.bestScore = score
            }
            gamesProgress[key] = progress
        } else {
            var newProgress = GameProgress(gameType: gameType, difficulty: difficulty)
            newProgress.totalPlays = 1
            newProgress.highestLevelCompleted = levelCompleted
            newProgress.bestScore = score
            totalLevelsCompleted += 1
            shardsOfFlow += calculateShards(for: difficulty, level: levelCompleted)
            gamesProgress[key] = newProgress
        }
        
        totalTimePlayed += timePlayed
    }
    
    private func calculateShards(for difficulty: Difficulty, level: Int) -> Int {
        let baseShards: Int
        switch difficulty {
        case .easy: baseShards = 10
        case .medium: baseShards = 25
        case .hard: baseShards = 50
        }
        return baseShards + (level * 5)
    }
    
    func getProgress(for gameType: GameType, difficulty: Difficulty) -> GameProgress {
        let key = "\(gameType.rawValue)_\(difficulty.rawValue)"
        return gamesProgress[key] ?? GameProgress(gameType: gameType, difficulty: difficulty)
    }
}

