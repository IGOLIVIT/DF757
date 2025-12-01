//
//  OrbBalanceGameView.swift
//  DF757
//

import SwiftUI
import Combine

struct OrbBalanceGameView: View {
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
                        Text("Orb Balance Cascade")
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
                                isUnlocked: gameState.canPlayLevel(level, for: .orbBalance, difficulty: difficulty),
                                action: {
                                    showLevelSelect = true
                                }
                            )
                            .background(
                                NavigationLink(
                                    destination: OrbBalancePlayView(difficulty: difficulty, level: level),
                                    isActive: Binding(
                                        get: { showLevelSelect && gameState.canPlayLevel(level, for: .orbBalance, difficulty: difficulty) },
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
                    title: "Orb Balance Cascade",
                    instructions: "Tap left or right to move the paddle and catch the cyan orbs while avoiding the magenta ones!",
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

struct OrbBalancePlayView: View {
    let difficulty: Difficulty
    let level: Int
    
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var gameState = GameStateManager.shared
    @StateObject private var viewModel: OrbBalanceViewModel
    @State private var showPauseMenu = false
    
    init(difficulty: Difficulty, level: Int) {
        self.difficulty = difficulty
        self.level = level
        _viewModel = StateObject(wrappedValue: OrbBalanceViewModel(difficulty: difficulty, level: level))
    }
    
    var body: some View {
        ZStack {
            Color("MainBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Stats Bar with Control Buttons
                HStack(spacing: 12) {
                    // Back Button
                    GameControlButton(icon: "chevron.left", color: Color("AccentCyan")) {
                        presentationMode.wrappedValue.dismiss()
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Level \(level)")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        HStack(spacing: 12) {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text("\(viewModel.caughtGood)")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            HStack(spacing: 4) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.red)
                                Text("\(viewModel.missedBad)")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Timer
                    HStack(spacing: 8) {
                        Image(systemName: "timer")
                            .foregroundColor(Color("AccentMagenta"))
                        Text(String(format: "%.0f", viewModel.timeRemaining))
                            .font(.system(size: 18, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    
                    // Pause Button
                    GameControlButton(icon: "pause.fill", color: Color("AccentMagenta")) {
                        viewModel.pauseGame()
                        showPauseMenu = true
                    }
                    
                    // Stop Button
                    GameControlButton(icon: "stop.fill", color: Color.red) {
                        viewModel.stopGame()
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 10)
                .background(Color("MainBackground"))
                .zIndex(10)
                
                // Game Area
                GeometryReader { gameGeometry in
                    ZStack {
                        // Falling Orbs
                        ForEach(viewModel.orbs) { orb in
                            FallingOrb(orb: orb)
                        }
                        
                        // Paddle
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: [Color("AccentCyan"), Color("AccentMagenta")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: 100, height: 20)
                            .shadow(color: Color("AccentCyan").opacity(0.6), radius: 10, x: 0, y: 0)
                            .position(x: viewModel.paddlePosition, y: gameGeometry.size.height - 140)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .onAppear {
                        viewModel.startGame(screenWidth: gameGeometry.size.width, screenHeight: gameGeometry.size.height)
                    }
                }
                
                // Control Buttons
                HStack(spacing: 40) {
                    Button(action: {
                        viewModel.movePaddle(.left, screenWidth: UIScreen.main.bounds.width)
                    }) {
                        Image(systemName: "arrowtriangle.left.fill")
                            .font(.system(size: 40, weight: .medium))
                            .foregroundColor(Color("AccentCyan"))
                            .frame(width: 80, height: 80)
                            .background(
                                Circle()
                                    .fill(Color("AccentCyan").opacity(0.2))
                            )
                    }
                    
                    Button(action: {
                        viewModel.movePaddle(.right, screenWidth: UIScreen.main.bounds.width)
                    }) {
                        Image(systemName: "arrowtriangle.right.fill")
                            .font(.system(size: 40, weight: .medium))
                            .foregroundColor(Color("AccentMagenta"))
                            .frame(width: 80, height: 80)
                            .background(
                                Circle()
                                    .fill(Color("AccentMagenta").opacity(0.2))
                            )
                    }
                }
                .padding(.bottom, 40)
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
                        viewModel.resetGame(screenWidth: UIScreen.main.bounds.width)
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
                        viewModel.resetGame(screenWidth: UIScreen.main.bounds.width)
                    },
                    onNext: {
                        if viewModel.roundSuccess {
                            gameState.completeLevel(
                                gameType: .orbBalance,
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

class OrbBalanceViewModel: ObservableObject {
    @Published var orbs: [FallingOrbData] = []
    @Published var paddlePosition: CGFloat = 0
    @Published var caughtGood: Int = 0
    @Published var missedBad: Int = 0
    @Published var timeRemaining: Double = 0
    @Published var showResults = false
    @Published var roundSuccess = false
    @Published var score: Int = 0
    @Published var accuracy: Double = 0
    
    var totalTimePlayed: TimeInterval = 0
    
    private var timer: Timer?
    private var spawnTimer: Timer?
    private let difficulty: Difficulty
    private let level: Int
    private var startTime: Date?
    private var screenWidth: CGFloat = 0
    private var screenHeight: CGFloat = 0
    private var totalGoodOrbs = 0
    private var totalBadOrbs = 0
    
    private var timeLimit: Double {
        switch difficulty {
        case .easy: return 30.0
        case .medium: return 25.0
        case .hard: return 20.0
        }
    }
    
    private var spawnInterval: Double {
        let base: Double
        switch difficulty {
        case .easy: base = 1.2
        case .medium: base = 0.9
        case .hard: base = 0.6
        }
        return max(0.4, base - (Double(level) * 0.05))
    }
    
    private var fallSpeed: Double {
        let base: Double
        switch difficulty {
        case .easy: base = 2.0
        case .medium: base = 3.0
        case .hard: base = 4.0
        }
        return base + (Double(level) * 0.2)
    }
    
    init(difficulty: Difficulty, level: Int) {
        self.difficulty = difficulty
        self.level = level
        self.timeRemaining = timeLimit
    }
    
    func startGame(screenWidth: CGFloat, screenHeight: CGFloat) {
        self.screenWidth = screenWidth
        self.screenHeight = screenHeight
        paddlePosition = screenWidth / 2
        startTime = Date()
        startTimer()
        startSpawning()
    }
    
    func movePaddle(_ direction: PaddleDirection, screenWidth: CGFloat) {
        let moveAmount: CGFloat = 60
        
        switch direction {
        case .left:
            paddlePosition = max(50, paddlePosition - moveAmount)
        case .right:
            paddlePosition = min(screenWidth - 50, paddlePosition + moveAmount)
        }
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.timeRemaining -= 0.1
            
            if self.timeRemaining <= 0 {
                self.timeRemaining = 0
                self.endGame()
            }
        }
    }
    
    private func startSpawning() {
        spawnTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { [weak self] _ in
            self?.spawnOrb()
        }
    }
    
    private func spawnOrb() {
        guard screenWidth > 0 else { return }
        
        let isGood = Bool.random()
        let orb = FallingOrbData(
            position: CGPoint(x: CGFloat.random(in: 40...(screenWidth - 40)), y: -20),
            isGood: isGood,
            speed: fallSpeed
        )
        
        if isGood {
            totalGoodOrbs += 1
        } else {
            totalBadOrbs += 1
        }
        
        orbs.append(orb)
        animateOrb(orb)
    }
    
    private func animateOrb(_ orb: FallingOrbData) {
        withAnimation(.linear(duration: 3.0 / orb.speed)) {
            if let index = orbs.firstIndex(where: { $0.id == orb.id }) {
                orbs[index].position.y = screenHeight + 20
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0 / orb.speed) {
            self.checkOrbStatus(orb)
        }
    }
    
    private func checkOrbStatus(_ orb: FallingOrbData) {
        if let index = orbs.firstIndex(where: { $0.id == orb.id }) {
            let orbX = orbs[index].position.x
            let orbY = orbs[index].position.y
            
            // Check if orb hit the paddle
            let paddleY = screenHeight - 80
            let hitPaddle = abs(orbY - paddleY) < 30 && abs(orbX - paddlePosition) < 60
            
            if hitPaddle {
                if orb.isGood {
                    caughtGood += 1
                    score += 10
                } else {
                    // Caught a bad orb (penalty)
                    score = max(0, score - 5)
                }
            } else {
                if !orb.isGood {
                    // Successfully avoided bad orb
                    missedBad += 1
                    score += 5
                }
            }
            
            orbs.remove(at: index)
        }
    }
    
    private func endGame() {
        timer?.invalidate()
        spawnTimer?.invalidate()
        timer = nil
        spawnTimer = nil
        
        // Calculate success
        let targetCaught = Int(Double(totalGoodOrbs) * 0.7) // Need to catch 70% of good orbs
        roundSuccess = caughtGood >= targetCaught && missedBad >= Int(Double(totalBadOrbs) * 0.6)
        
        if totalGoodOrbs > 0 {
            accuracy = Double(caughtGood) / Double(totalGoodOrbs) * 100
        } else {
            accuracy = 0
        }
        
        if let start = startTime {
            totalTimePlayed = Date().timeIntervalSince(start)
        }
        
        showResults = true
    }
    
    func pauseGame() {
        timer?.invalidate()
        spawnTimer?.invalidate()
    }
    
    func resumeGame() {
        if timeRemaining > 0 && !showResults {
            startTimer()
            startSpawning()
        }
    }
    
    func stopGame() {
        timer?.invalidate()
        spawnTimer?.invalidate()
        timer = nil
        spawnTimer = nil
    }
    
    func resetGame(screenWidth: CGFloat) {
        orbs = []
        caughtGood = 0
        missedBad = 0
        totalGoodOrbs = 0
        totalBadOrbs = 0
        timeRemaining = timeLimit
        score = 0
        showResults = false
        roundSuccess = false
        paddlePosition = screenWidth / 2
        startTime = Date()
        startTimer()
        startSpawning()
    }
}

enum PaddleDirection {
    case left, right
}

struct FallingOrbData: Identifiable {
    let id = UUID()
    var position: CGPoint
    let isGood: Bool
    let speed: Double
}

struct FallingOrb: View {
    let orb: FallingOrbData
    
    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: orb.isGood ?
                        [Color("AccentCyan"), Color("AccentCyan").opacity(0.5)] :
                        [Color("AccentMagenta"), Color("AccentMagenta").opacity(0.5)],
                    center: .center,
                    startRadius: 5,
                    endRadius: 20
                )
            )
            .frame(width: 30, height: 30)
            .shadow(color: orb.isGood ? Color("AccentCyan").opacity(0.6) : Color("AccentMagenta").opacity(0.6), radius: 10, x: 0, y: 0)
            .position(orb.position)
    }
}

#Preview {
    OrbBalanceGameView(difficulty: .medium)
}

