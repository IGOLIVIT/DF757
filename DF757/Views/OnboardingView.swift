//
//  OnboardingView.swift
//  DF757
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var gameState = GameStateManager.shared
    @State private var currentPage = 0
    @State private var isAnimating = false
    @Binding var showOnboarding: Bool
    
    var body: some View {
        ZStack {
            Color("MainBackground")
                .ignoresSafeArea()
            
            // Animated particles
            FloatingParticlesView()
            
            TabView(selection: $currentPage) {
                OnboardingPage1()
                    .tag(0)
                
                OnboardingPage2()
                    .tag(1)
                
                OnboardingPage3()
                    .tag(2)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
            
            VStack {
                Spacer()
                
                if currentPage == 2 {
                    Button(action: {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                            gameState.completeOnboarding()
                            showOnboarding = false
                        }
                    }) {
                        Text("Begin Journey")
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
                            .shadow(color: Color("AccentCyan").opacity(0.5), radius: 20, x: 0, y: 10)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 50)
                    .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .onAppear {
            isAnimating = true
        }
    }
}

struct OnboardingPage1: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("AccentCyan").opacity(0.4), Color.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                    .blur(radius: 20)
                
                Image(systemName: "sparkles")
                    .font(.system(size: 80, weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color("AccentCyan"), Color("AccentMagenta")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .scaleEffect(scale)
            .opacity(opacity)
            
            Text("Explore Patterns")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .opacity(opacity)
            
            Text("Dive into a vibrant abstract universe\nwhere motion meets precision")
                .font(.system(size: 17, weight: .regular, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .opacity(opacity)
            
            Spacer()
        }
        .padding(.horizontal, 40)
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

struct OnboardingPage2: View {
    @State private var rotationDegrees: Double = 0
    @State private var opacity: Double = 0
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            ZStack {
                ForEach(0..<3) { index in
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color("AccentMagenta"), Color("AccentCyan")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                        .frame(width: CGFloat(80 + index * 40), height: CGFloat(80 + index * 40))
                        .rotationEffect(.degrees(rotationDegrees + Double(index * 120)))
                }
            }
            .opacity(opacity)
            
            Text("Progress Through Realms")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .opacity(opacity)
            
            Text("Complete levels to unlock new challenges\nand master each unique realm")
                .font(.system(size: 17, weight: .regular, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .opacity(opacity)
            
            Spacer()
        }
        .padding(.horizontal, 40)
        .onAppear {
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                rotationDegrees = 360
            }
            withAnimation(.easeIn(duration: 0.6).delay(0.2)) {
                opacity = 1.0
            }
        }
    }
}

struct OnboardingPage3: View {
    @State private var pulseScale: CGFloat = 1.0
    @State private var opacity: Double = 0
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("AccentMagenta").opacity(0.6), Color.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                    .scaleEffect(pulseScale)
                    .blur(radius: 20)
                
                Image(systemName: "crown.fill")
                    .font(.system(size: 80, weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color("AccentCyan"), Color("AccentMagenta")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            .opacity(opacity)
            
            Text("Unlock Deeper Levels")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .opacity(opacity)
            
            Text("Collect Shards of Flow and prove\nyour mastery across all difficulties")
                .font(.system(size: 17, weight: .regular, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .opacity(opacity)
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 40)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                pulseScale = 1.2
            }
            withAnimation(.easeIn(duration: 0.6).delay(0.2)) {
                opacity = 1.0
            }
        }
    }
}

struct FloatingParticlesView: View {
    @State private var particles: [ParticleData] = []
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color)
                        .frame(width: particle.size, height: particle.size)
                        .blur(radius: 2)
                        .position(particle.position)
                        .opacity(particle.opacity)
                }
            }
            .onAppear {
                generateParticles(in: geometry.size)
                startAnimation()
            }
        }
    }
    
    func generateParticles(in size: CGSize) {
        particles = (0..<20).map { _ in
            ParticleData(
                position: CGPoint(
                    x: CGFloat.random(in: 0...size.width),
                    y: CGFloat.random(in: 0...size.height)
                ),
                size: CGFloat.random(in: 2...6),
                color: Bool.random() ? Color("AccentCyan") : Color("AccentMagenta"),
                opacity: Double.random(in: 0.2...0.6)
            )
        }
    }
    
    func startAnimation() {
        for index in particles.indices {
            animateParticle(at: index)
        }
    }
    
    func animateParticle(at index: Int) {
        withAnimation(
            .linear(duration: Double.random(in: 3...6))
            .repeatForever(autoreverses: true)
        ) {
            particles[index].position.x += CGFloat.random(in: -50...50)
            particles[index].position.y += CGFloat.random(in: -50...50)
        }
    }
}

struct ParticleData: Identifiable {
    let id = UUID()
    var position: CGPoint
    var size: CGFloat
    var color: Color
    var opacity: Double
}

