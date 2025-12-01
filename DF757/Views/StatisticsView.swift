//
//  StatisticsView.swift
//  DF757
//

import SwiftUI

struct StatisticsView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var gameState = GameStateManager.shared
    
    var body: some View {
        ZStack {
            Color("MainBackground")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    HStack {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color("AccentCyan"))
                                .padding(12)
                                .background(Circle().fill(Color("AccentCyan").opacity(0.15)))
                        }
                        
                        Spacer()
                        
                        Text("Statistics")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Shards of Flow Card
                    VStack(spacing: 16) {
                        HStack {
                            Image(systemName: "diamond.fill")
                                .font(.system(size: 40, weight: .medium))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color("AccentCyan"), Color("AccentMagenta")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Shards of Flow")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.7))
                                
                                Text("\(gameState.globalStats.shardsOfFlow)")
                                    .font(.system(size: 36, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white.opacity(0.05))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [Color("AccentCyan"), Color("AccentMagenta")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                    )
                    .shadow(color: Color("AccentCyan").opacity(0.3), radius: 15, x: 0, y: 8)
                    .padding(.horizontal, 20)
                    
                    // Global Stats
                    VStack(spacing: 16) {
                        StatRow(
                            icon: "flag.checkered",
                            title: "Levels Completed",
                            value: "\(gameState.globalStats.totalLevelsCompleted)",
                            color: Color("AccentCyan")
                        )
                        
                        StatRow(
                            icon: "clock.fill",
                            title: "Time Played",
                            value: formatTime(gameState.globalStats.totalTimePlayed),
                            color: Color("AccentMagenta")
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // Per-Game Stats
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Game Progress")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                        
                        ForEach(GameType.allCases, id: \.self) { gameType in
                            GameStatsCard(gameType: gameType)
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .navigationBarHidden(true)
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct StatRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(color)
                .frame(width: 40)
            
            Text(title)
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(color.opacity(0.3), lineWidth: 1.5)
        )
    }
}

struct GameStatsCard: View {
    let gameType: GameType
    @StateObject private var gameState = GameStateManager.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: gameType.icon)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundColor(Color("AccentCyan"))
                
                Text(gameType.rawValue)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 10) {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    let progress = gameState.globalStats.getProgress(for: gameType, difficulty: difficulty)
                    
                    HStack {
                        Text(difficulty.rawValue)
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(difficultyColor(difficulty))
                            .frame(width: 80, alignment: .leading)
                        
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.white.opacity(0.1))
                                .frame(height: 12)
                            
                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(
                                        colors: [Color("AccentCyan"), Color("AccentMagenta")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: progressWidth(progress.highestLevelCompleted), height: 12)
                        }
                        
                        Text("\(progress.highestLevelCompleted)/15")
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.7))
                            .frame(width: 50, alignment: .trailing)
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1.5)
        )
    }
    
    private func difficultyColor(_ difficulty: Difficulty) -> Color {
        switch difficulty {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
    
    private func progressWidth(_ completed: Int) -> CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let availableWidth = screenWidth - 220 // Account for padding and other elements
        return max(0, min(availableWidth, availableWidth * CGFloat(completed) / 15.0))
    }
}

#Preview {
    NavigationView {
        StatisticsView()
    }
}

