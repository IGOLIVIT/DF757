//
//  SettingsView.swift
//  DF757
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var gameState = GameStateManager.shared
    @State private var showResetConfirmation = false
    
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
                        
                        Text("Settings")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Statistics Overview Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Statistics Overview")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                        
                        VStack(spacing: 12) {
                            SettingsStatRow(
                                icon: "diamond.fill",
                                title: "Shards of Flow",
                                value: "\(gameState.globalStats.shardsOfFlow)",
                                gradient: [Color("AccentCyan"), Color("AccentMagenta")]
                            )
                            
                            SettingsStatRow(
                                icon: "flag.checkered",
                                title: "Levels Completed",
                                value: "\(gameState.globalStats.totalLevelsCompleted)",
                                gradient: [Color("AccentCyan"), Color.blue]
                            )
                            
                            SettingsStatRow(
                                icon: "clock.fill",
                                title: "Time Played",
                                value: formatTime(gameState.globalStats.totalTimePlayed),
                                gradient: [Color("AccentMagenta"), Color.purple]
                            )
                            
                            SettingsStatRow(
                                icon: "gamecontroller.fill",
                                title: "Games Played",
                                value: "\(totalGamesPlayed())",
                                gradient: [Color.green, Color("AccentCyan")]
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Reset Progress Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Data Management")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                        
                        Button(action: {
                            showResetConfirmation = true
                        }) {
                            HStack {
                                Image(systemName: "arrow.clockwise.circle.fill")
                                    .font(.system(size: 24, weight: .medium))
                                    .foregroundColor(.red)
                                
                                Text("Reset Progress")
                                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.5))
                            }
                            .padding(20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.red.opacity(0.1))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.red.opacity(0.4), lineWidth: 2)
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer(minLength: 40)
                }
            }
            
            // Reset Confirmation Modal
            if showResetConfirmation {
                ResetConfirmationModal(
                    onConfirm: {
                        gameState.resetProgress()
                        showResetConfirmation = false
                    },
                    onCancel: {
                        showResetConfirmation = false
                    }
                )
            }
        }
        .navigationBarHidden(true)
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else if minutes > 0 {
            return "\(minutes)m"
        } else {
            return "0m"
        }
    }
    
    private func totalGamesPlayed() -> Int {
        return gameState.globalStats.gamesProgress.values.reduce(0) { $0 + $1.totalPlays }
    }
}

struct SettingsStatRow: View {
    let icon: String
    let title: String
    let value: String
    let gradient: [Color]
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(
                    LinearGradient(
                        colors: gradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 36)
            
            Text(title)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    LinearGradient(
                        colors: gradient.map { $0.opacity(0.3) },
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 1.5
                )
        )
    }
}

struct ResetConfirmationModal: View {
    let onConfirm: () -> Void
    let onCancel: () -> Void
    
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    @State private var warningPulse: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.9)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation {
                        onCancel()
                    }
                }
            
            VStack(spacing: 30) {
                // Warning Icon
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.red.opacity(0.4), Color.clear],
                                center: .center,
                                startRadius: 10,
                                endRadius: 80
                            )
                        )
                        .frame(width: 160, height: 160)
                        .blur(radius: 20)
                        .scaleEffect(warningPulse)
                    
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 80, weight: .medium))
                        .foregroundColor(.red)
                }
                
                VStack(spacing: 12) {
                    Text("Reset All Progress?")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("This will permanently delete all your game progress, levels, and Shards of Flow. This action cannot be undone.")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                
                VStack(spacing: 14) {
                    Button(action: {
                        withAnimation {
                            onCancel()
                        }
                    }) {
                        Text("Cancel")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [Color("AccentCyan"), Color("AccentMagenta")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(14)
                    }
                    
                    Button(action: {
                        withAnimation {
                            onConfirm()
                        }
                    }) {
                        Text("Reset")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.red.opacity(0.15))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.red, lineWidth: 2)
                            )
                    }
                }
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color("MainBackground"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color.red, lineWidth: 3)
                    )
            )
            .shadow(color: Color.red.opacity(0.5), radius: 30, x: 0, y: 15)
            .padding(.horizontal, 30)
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                warningPulse = 1.15
            }
        }
    }
}

#Preview {
    NavigationView {
        SettingsView()
    }
}

