//
//  PulsePatternGameView.swift
//  DF757
//

import SwiftUI
import Combine

struct PulsePatternGameView: View {
    let difficulty: Difficulty
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var gameState = GameStateManager.shared
    @State private var showLevelSelect = false
    @State private var showTutorial = true
    
    var body: some View {
        ZStack {
            Color("MainBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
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
                    
                    VStack(spacing: 4) {
                        Text("Pulse Pattern Rush")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text(difficulty.rawValue)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(difficultyColor)
                    }
                    
                    Spacer()
                    
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 44, height: 44)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Level Selection Grid
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 80, maximum: 100))], spacing: 16) {
                        ForEach(1...15, id: \.self) { level in
                            LevelButton(
                                level: level,
                                isUnlocked: gameState.canPlayLevel(level, for: .pulsePattern, difficulty: difficulty),
                                action: {
                                    showLevelSelect = true
                                }
                            )
                            .background(
                                NavigationLink(
                                    destination: PulsePatternPlayView(difficulty: difficulty, level: level),
                                    isActive: Binding(
                                        get: { showLevelSelect && gameState.canPlayLevel(level, for: .pulsePattern, difficulty: difficulty) },
                                        set: { if !$0 { showLevelSelect = false } }
                                    )
                                ) {
                                    EmptyView()
                                }
                                .hidden()
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            
            // Tutorial Overlay
            if showTutorial {
                TutorialOverlay(
                    title: "Pulse Pattern Rush",
                    instructions: "Watch the glowing dots light up in sequence, then tap them in the exact same order before time runs out!",
                    onDismiss: { showTutorial = false }
                )
            }
        }
        .navigationBarHidden(true)
    }
    
    private var difficultyColor: Color {
        switch difficulty {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
}

struct PulsePatternPlayView: View {
    let difficulty: Difficulty
    let level: Int
    
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var gameState = GameStateManager.shared
    @StateObject private var viewModel: PulsePatternViewModel
    @State private var showPauseMenu = false
    
    init(difficulty: Difficulty, level: Int) {
        self.difficulty = difficulty
        self.level = level
        _viewModel = StateObject(wrappedValue: PulsePatternViewModel(difficulty: difficulty, level: level))
    }
    
    var body: some View {
        ZStack {
            Color("MainBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Stats Bar with Control Buttons
                HStack {
                    // Back Button
                    GameControlButton(icon: "chevron.left", color: Color("AccentCyan")) {
                        presentationMode.wrappedValue.dismiss()
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Level \(level)")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("Score: \(viewModel.score)")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color("AccentCyan"))
                    }
                    
                    Spacer()
                    
                    // Timer
                    HStack(spacing: 8) {
                        Image(systemName: "timer")
                            .foregroundColor(Color("AccentMagenta"))
                        Text(String(format: "%.1f", viewModel.timeRemaining))
                            .font(.system(size: 18, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    
                    // Pause Button
                    if viewModel.gamePhase == .playing {
                        GameControlButton(icon: "pause.fill", color: Color("AccentMagenta")) {
                            viewModel.pauseGame()
                            showPauseMenu = true
                        }
                    }
                    
                    // Stop Button
                    GameControlButton(icon: "stop.fill", color: Color.red) {
                        viewModel.stopGame()
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Game Phase Indicator
                Text(viewModel.gamePhase == .showing ? "WATCH" : "TAP!")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(viewModel.gamePhase == .showing ? Color("AccentCyan") : Color("AccentMagenta"))
                    .opacity(viewModel.gamePhase == .idle ? 0 : 1)
                
                Spacer()
                
                // Dot Grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 20), count: 3), spacing: 20) {
                    ForEach(0..<9, id: \.self) { index in
                        PulseDot(
                            isActive: viewModel.activeDots.contains(index),
                            isCorrect: viewModel.correctTaps.contains(index),
                            isWrong: viewModel.wrongTap == index,
                            action: {
                                viewModel.tapDot(index)
                            }
                        )
                    }
                }
                .padding(.horizontal, 40)
                
                Spacer()
                
                // Start Button
                if viewModel.gamePhase == .idle {
                    Button(action: {
                        viewModel.startRound()
                    }) {
                        Text("Start Round")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                LinearGradient(
                                    colors: [Color("AccentCyan"), Color("AccentMagenta")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 40)
                }
                
                Spacer()
            }
            
            // Pause Menu Overlay
            if showPauseMenu {
                PauseMenuOverlay(
                    onResume: {
                        showPauseMenu = false
                        viewModel.resumeGame()
                    },
                    onRestart: {
                        showPauseMenu = false
                        viewModel.resetGame()
                    },
                    onExit: {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            }
            
            // Results Overlay
            if viewModel.showResults {
                GameResultsOverlay(
                    success: viewModel.roundSuccess,
                    score: viewModel.score,
                    accuracy: viewModel.accuracy,
                    onRetry: {
                        viewModel.resetGame()
                    },
                    onNext: {
                        if viewModel.roundSuccess {
                            gameState.completeLevel(
                                gameType: .pulsePattern,
                                difficulty: difficulty,
                                level: level,
                                score: viewModel.score,
                                timePlayed: viewModel.totalTimePlayed
                            )
                        }
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            }
        }
        .navigationBarHidden(true)
    }
}

class PulsePatternViewModel: ObservableObject {
    @Published var gamePhase: GamePhase = .idle
    @Published var activeDots: Set<Int> = []
    @Published var correctTaps: Set<Int> = []
    @Published var wrongTap: Int? = nil
    @Published var score: Int = 0
    @Published var timeRemaining: Double = 0
    @Published var showResults = false
    @Published var roundSuccess = false
    @Published var accuracy: Double = 0
    
    var totalTimePlayed: TimeInterval = 0
    
    private var pattern: [Int] = []
    private var currentTapIndex = 0
    private var timer: Timer?
    private let difficulty: Difficulty
    private let level: Int
    private var startTime: Date?
    
    enum GamePhase {
        case idle, showing, playing
    }
    
    init(difficulty: Difficulty, level: Int) {
        self.difficulty = difficulty
        self.level = level
        self.timeRemaining = timeLimit
    }
    
    private var patternLength: Int {
        let base: Int
        switch difficulty {
        case .easy: base = 3
        case .medium: base = 4
        case .hard: base = 5
        }
        return base + (level - 1) / 3
    }
    
    private var showDelay: Double {
        switch difficulty {
        case .easy: return 0.8
        case .medium: return 0.6
        case .hard: return 0.4
        }
    }
    
    private var timeLimit: Double {
        switch difficulty {
        case .easy: return 15.0
        case .medium: return 10.0
        case .hard: return 7.0
        }
    }
    
    func startRound() {
        gamePhase = .showing
        pattern = (0..<patternLength).map { _ in Int.random(in: 0..<9) }
        currentTapIndex = 0
        correctTaps = []
        wrongTap = nil
        startTime = Date()
        
        showPattern()
    }
    
    private func showPattern() {
        var delay = 0.0
        for dot in pattern {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                self.activeDots = [dot]
            }
            delay += showDelay
            
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                self.activeDots = []
            }
            delay += 0.2
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.5) {
            self.gamePhase = .playing
            self.timeRemaining = self.timeLimit
            self.startTimer()
        }
    }
    
    func tapDot(_ index: Int) {
        guard gamePhase == .playing else { return }
        
        if pattern[currentTapIndex] == index {
            correctTaps.insert(index)
            currentTapIndex += 1
            score += 10
            
            if currentTapIndex == pattern.count {
                // Success!
                roundSuccess = true
                accuracy = 100.0
                stopTimer()
                showResults = true
                if let start = startTime {
                    totalTimePlayed = Date().timeIntervalSince(start)
                }
            }
        } else {
            // Wrong tap
            wrongTap = index
            roundSuccess = false
            accuracy = Double(currentTapIndex) / Double(pattern.count) * 100
            stopTimer()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.showResults = true
                if let start = self.startTime {
                    self.totalTimePlayed = Date().timeIntervalSince(start)
                }
            }
        }
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.timeRemaining -= 0.1
            
            if self.timeRemaining <= 0 {
                self.timeRemaining = 0
                self.roundSuccess = false
                self.accuracy = Double(self.currentTapIndex) / Double(self.pattern.count) * 100
                self.stopTimer()
                self.showResults = true
                if let start = self.startTime {
                    self.totalTimePlayed = Date().timeIntervalSince(start)
                }
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    func pauseGame() {
        stopTimer()
    }
    
    func resumeGame() {
        if gamePhase == .playing && timeRemaining > 0 {
            startTimer()
        }
    }
    
    func stopGame() {
        stopTimer()
        gamePhase = .idle
    }
    
    func resetGame() {
        gamePhase = .idle
        activeDots = []
        correctTaps = []
        wrongTap = nil
        score = 0
        timeRemaining = timeLimit
        showResults = false
        roundSuccess = false
        currentTapIndex = 0
    }
}

struct PulseDot: View {
    let isActive: Bool
    let isCorrect: Bool
    let isWrong: Bool
    let action: () -> Void
    
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        Button(action: action) {
            Circle()
                .fill(
                    RadialGradient(
                        colors: gradientColors,
                        center: .center,
                        startRadius: 5,
                        endRadius: 40
                    )
                )
                .frame(width: 80, height: 80)
                .overlay(
                    Circle()
                        .stroke(borderColor, lineWidth: 3)
                )
                .shadow(color: shadowColor, radius: isActive ? 20 : 5, x: 0, y: 0)
                .scaleEffect(isActive ? 1.1 : (isWrong ? 0.9 : 1.0))
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isActive)
                .animation(.spring(response: 0.2, dampingFraction: 0.5), value: isWrong)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var gradientColors: [Color] {
        if isWrong {
            return [Color.red.opacity(0.6), Color.red.opacity(0.2)]
        } else if isCorrect {
            return [Color.green.opacity(0.6), Color.green.opacity(0.2)]
        } else if isActive {
            return [Color("AccentCyan"), Color("AccentMagenta")]
        } else {
            return [Color.white.opacity(0.1), Color.white.opacity(0.05)]
        }
    }
    
    private var borderColor: Color {
        if isWrong {
            return .red
        } else if isCorrect {
            return .green
        } else if isActive {
            return Color("AccentCyan")
        } else {
            return .white.opacity(0.3)
        }
    }
    
    private var shadowColor: Color {
        if isActive {
            return Color("AccentCyan")
        } else {
            return .clear
        }
    }
}

#Preview {
    PulsePatternGameView(difficulty: .medium)
}

