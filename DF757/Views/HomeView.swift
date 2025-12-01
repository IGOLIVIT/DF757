//
//  HomeView.swift
//  DF757
//

import SwiftUI

struct HomeView: View {
    @State private var showGamesHub = false
    @State private var showStatistics = false
    @State private var showSettings = false
    @State private var animateBackground = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Animated Background
                AnimatedBackgroundView()
                
                VStack(spacing: 40) {
                    Spacer()
                    
                    // Floating Particles Decoration
                    FloatingParticlesView()
                        .frame(height: 150)
                        .opacity(0.6)
                    
                    Spacer()
                    
                    // Main Buttons
                    VStack(spacing: 20) {
                        MainMenuButton(title: "Play", icon: "play.fill", gradient: [Color("AccentCyan"), Color("AccentMagenta")])
                            .onTapGesture {
                                showGamesHub = true
                            }
                        
                        MainMenuButton(title: "Statistics", icon: "chart.bar.fill", gradient: [Color("AccentMagenta"), Color("AccentCyan")])
                            .onTapGesture {
                                showStatistics = true
                            }
                        
                        MainMenuButton(title: "Settings", icon: "gearshape.fill", gradient: [Color("AccentCyan").opacity(0.8), Color("AccentMagenta").opacity(0.8)])
                            .onTapGesture {
                                showSettings = true
                            }
                    }
                    .padding(.horizontal, 40)
                    
                    // Hidden NavigationLinks
                    NavigationLink(destination: GamesHubView(), isActive: $showGamesHub) {
                        EmptyView()
                    }
                    .hidden()
                    
                    NavigationLink(destination: StatisticsView(), isActive: $showStatistics) {
                        EmptyView()
                    }
                    .hidden()
                    
                    NavigationLink(destination: SettingsView(), isActive: $showSettings) {
                        EmptyView()
                    }
                    .hidden()
                    
                    Spacer()
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct AnimatedBackgroundView: View {
    @State private var animateGradient = false
    
    var body: some View {
        ZStack {
            Color("MainBackground")
                .ignoresSafeArea()
            
            // Animated gradient blobs
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color("AccentCyan").opacity(0.15), Color.clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 200
                    )
                )
                .frame(width: 300, height: 300)
                .blur(radius: 50)
                .offset(x: animateGradient ? -100 : 100, y: animateGradient ? -150 : -50)
            
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color("AccentMagenta").opacity(0.15), Color.clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 200
                    )
                )
                .frame(width: 350, height: 350)
                .blur(radius: 50)
                .offset(x: animateGradient ? 100 : -100, y: animateGradient ? 200 : 100)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                animateGradient = true
            }
        }
    }
}

struct MainMenuButton: View {
    let title: String
    let icon: String
    let gradient: [Color]
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .semibold))
            
            Text(title)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
            
            Spacer()
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: gradient.map { $0.opacity(0.2) },
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(
                        colors: gradient,
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 2
                )
        )
        .shadow(color: gradient[0].opacity(0.3), radius: 15, x: 0, y: 8)
    }
}

#Preview {
    HomeView()
}

