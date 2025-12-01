//
//  FragmentTrailGameView.swift
//  DF757
//

import SwiftUI
import Combine

struct FragmentTrailGameView: View {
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
                        Text("Fragment Trail Shift")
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
                                isUnlocked: gameState.canPlayLevel(level, for: .fragmentTrail, difficulty: difficulty),
                                action: {
                                    showLevelSelect = true
                                }
                            )
                            .background(
                                NavigationLink(
                                    destination: FragmentTrailPlayView(difficulty: difficulty, level: level),
                                    isActive: Binding(
                                        get: { showLevelSelect && gameState.canPlayLevel(level, for: .fragmentTrail, difficulty: difficulty) },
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
                    title: "Fragment Trail Shift",
                    instructions: "Swipe the tiles to reorder them and match the glowing target pattern shown at the top!",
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

struct FragmentTrailPlayView: View {
    let difficulty: Difficulty
    let level: Int
    
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var gameState = GameStateManager.shared
    @StateObject private var viewModel: FragmentTrailViewModel
    @State private var showPauseMenu = false
    
    init(difficulty: Difficulty, level: Int) {
        self.difficulty = difficulty
        self.level = level
        _viewModel = StateObject(wrappedValue: FragmentTrailViewModel(difficulty: difficulty, level: level))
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
                        Text("Moves: \(viewModel.moves)")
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
                
                // Target Pattern
                VStack(spacing: 8) {
                    Text("TARGET PATTERN")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                    
                    HStack(spacing: 8) {
                        ForEach(viewModel.targetPattern, id: \.self) { num in
                            Text("\(num)")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .frame(width: 40, height: 40)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(
                                            LinearGradient(
                                                colors: [Color("AccentCyan"), Color("AccentMagenta")],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                )
                                .shadow(color: Color("AccentCyan").opacity(0.5), radius: 10, x: 0, y: 5)
                        }
                    }
                }
                
                Spacer()
                
                // Current Pattern Grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: viewModel.gridSize), spacing: 16) {
                    ForEach(0..<viewModel.currentPattern.count, id: \.self) { index in
                        FragmentTile(
                            number: viewModel.currentPattern[index],
                            isCorrectPosition: viewModel.isCorrectPosition(index),
                            onSwipe: { direction in
                                viewModel.swipeTile(at: index, direction: direction)
                            }
                        )
                    }
                }
                .padding(.horizontal, 40)
                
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
                                gameType: .fragmentTrail,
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

class FragmentTrailViewModel: ObservableObject {
    @Published var currentPattern: [Int] = []
    @Published var targetPattern: [Int] = []
    @Published var moves: Int = 0
    @Published var timeRemaining: Double = 0
    @Published var showResults = false
    @Published var roundSuccess = false
    @Published var score: Int = 0
    @Published var accuracy: Double = 0
    
    var totalTimePlayed: TimeInterval = 0
    
    private var timer: Timer?
    private let difficulty: Difficulty
    private let level: Int
    private var startTime: Date?
    
    var gridSize: Int {
        switch difficulty {
        case .easy: return 2
        case .medium: return 3
        case .hard: return 3
        }
    }
    
    private var tileCount: Int {
        switch difficulty {
        case .easy: return 4
        case .medium: return 6
        case .hard: return 9
        }
    }
    
    private var timeLimit: Double {
        switch difficulty {
        case .easy: return 30.0
        case .medium: return 20.0
        case .hard: return 15.0
        }
    }
    
    init(difficulty: Difficulty, level: Int) {
        self.difficulty = difficulty
        self.level = level
        self.timeRemaining = timeLimit
        setupGame()
    }
    
    private func setupGame() {
        targetPattern = Array(1...tileCount)
        currentPattern = targetPattern.shuffled()
        
        // Ensure it's not already solved
        while currentPattern == targetPattern {
            currentPattern = targetPattern.shuffled()
        }
        
        startTime = Date()
        startTimer()
    }
    
    func swipeTile(at index: Int, direction: SwipeDirection) {
        var newIndex: Int?
        
        switch direction {
        case .left:
            if index % gridSize > 0 {
                newIndex = index - 1
            }
        case .right:
            if index % gridSize < gridSize - 1 {
                newIndex = index + 1
            }
        case .up:
            if index >= gridSize {
                newIndex = index - gridSize
            }
        case .down:
            if index < tileCount - gridSize {
                newIndex = index + gridSize
            }
        }
        
        if let newIndex = newIndex {
            currentPattern.swapAt(index, newIndex)
            moves += 1
            
            // Check if puzzle is solved
            if currentPattern == targetPattern {
                roundSuccess = true
                score = max(0, 1000 - (moves * 10) - Int(timeLimit - timeRemaining) * 5)
                accuracy = 100.0
                stopTimer()
                if let start = startTime {
                    totalTimePlayed = Date().timeIntervalSince(start)
                }
                showResults = true
            }
        }
    }
    
    func isCorrectPosition(_ index: Int) -> Bool {
        return currentPattern[index] == targetPattern[index]
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.timeRemaining -= 0.1
            
            if self.timeRemaining <= 0 {
                self.timeRemaining = 0
                self.roundSuccess = false
                let correctPositions = self.currentPattern.enumerated().filter { self.targetPattern[$0.offset] == $0.element }.count
                self.accuracy = Double(correctPositions) / Double(self.tileCount) * 100
                self.score = 0
                self.stopTimer()
                if let start = self.startTime {
                    self.totalTimePlayed = Date().timeIntervalSince(start)
                }
                self.showResults = true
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
        if timeRemaining > 0 && !showResults {
            startTimer()
        }
    }
    
    func stopGame() {
        stopTimer()
    }
    
    func resetGame() {
        moves = 0
        timeRemaining = timeLimit
        showResults = false
        roundSuccess = false
        score = 0
        setupGame()
    }
}

enum SwipeDirection {
    case left, right, up, down
}

struct FragmentTile: View {
    let number: Int
    let isCorrectPosition: Bool
    let onSwipe: (SwipeDirection) -> Void
    
    @State private var dragOffset: CGSize = .zero
    
    var body: some View {
        Text("\(number)")
            .font(.system(size: 28, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .frame(width: 70, height: 70)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        isCorrectPosition ?
                        LinearGradient(
                            colors: [Color.green.opacity(0.4), Color.green.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            colors: [Color.white.opacity(0.15), Color.white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isCorrectPosition ? Color.green : Color.white.opacity(0.3),
                        lineWidth: 2
                    )
            )
            .shadow(color: isCorrectPosition ? Color.green.opacity(0.5) : Color.clear, radius: 10, x: 0, y: 5)
            .offset(dragOffset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        dragOffset = value.translation
                    }
                    .onEnded { value in
                        let horizontalSwipe = abs(value.translation.width) > abs(value.translation.height)
                        
                        if horizontalSwipe {
                            if value.translation.width > 30 {
                                onSwipe(.right)
                            } else if value.translation.width < -30 {
                                onSwipe(.left)
                            }
                        } else {
                            if value.translation.height > 30 {
                                onSwipe(.down)
                            } else if value.translation.height < -30 {
                                onSwipe(.up)
                            }
                        }
                        
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            dragOffset = .zero
                        }
                    }
            )
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isCorrectPosition)
    }
}

#Preview {
    FragmentTrailGameView(difficulty: .medium)
}

