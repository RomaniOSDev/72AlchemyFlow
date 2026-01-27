//
//  ContentView.swift
//  72AlchemyFlow
//
//  Created by Роман Главацкий on 27.01.2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var game = AlchemyGameViewModel()
    @State private var showAchievements = false
    @State private var showKnowledge = false
    @State private var showSkills = false
    @State private var showSettings = false
    @State private var isInGame = false
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false
    @State private var showOnboarding: Bool = false

    var body: some View {
        ZStack {
            if isInGame {
                gameScreen
            } else {
                HomeView(
                    onStart: {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.9)) {
                            isInGame = true
                        }
                    },
                    onOpenCodex: { showKnowledge = true },
                    onOpenAchievements: { showAchievements = true },
                    onOpenSettings: { showSettings = true }
                )
            }
        }
        .onAppear {
            if !hasSeenOnboarding {
                showOnboarding = true
            }
        }
        .sheet(isPresented: $showAchievements) {
            AchievementsView(achievements: game.achievements)
        }
        .sheet(isPresented: $showKnowledge) {
            KnowledgeBaseView(entries: game.knowledge, onClose: { showKnowledge = false })
        }
        .sheet(isPresented: $showSkills) {
            SkillsView(game: game)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView {
                hasSeenOnboarding = true
                showOnboarding = false
            }
        }
        .alert(item: Binding(
            get: { game.pendingReward.map { RewardWrapper(reward: $0) } },
            set: { _ in game.pendingReward = nil }
        )) { wrapper in
            Alert(
                title: Text(wrapper.reward.title),
                message: Text(wrapper.reward.description),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    private struct RewardWrapper: Identifiable {
        let id = UUID()
        let reward: AlchemyReward
    }

    // MARK: - Subviews

    private var gameScreen: some View {
        ZStack {
            AlchemyColors.background
                .ignoresSafeArea()
                .overlay(
                    // subtle starfield / runes effect imitation
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.12),
                            Color.clear
                        ]),
                        center: .topTrailing,
                        startRadius: 20,
                        endRadius: 300
                    )
                    .blendMode(.screen)
                    .opacity(0.5)
                )

            VStack(spacing: 16) {
                header
                scorePanel
                gameBoard
                controlPanel
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 24)
        }
    }

    private var header: some View {
        HStack {
            Button {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.9)) {
                    isInGame = false
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                    Text("Lab")
                }
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.08))
                .clipShape(Capsule())
            }
            .foregroundColor(Color.white.opacity(0.9))

            Spacer()

            VStack(spacing: 4) {
                Text("Alchemy Flow")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [AlchemyColors.solarEnergy, Color.white],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.black.opacity(0.6), radius: 8, x: 0, y: 6)

                Text("Merge with magic, think with strategy.")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.8))
            }

            Spacer()
        }
    }

    private var scorePanel: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Level \(game.level)")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.7))

                    Text("Score")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                    Text("\(game.score)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)

                    HStack(spacing: 8) {
                        Text("Mode: \(game.currentMode == .relaxed ? "Relaxed" : (game.currentMode == .movesLimited ? "Moves Lab" : "Timed"))")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.7))
                        if game.currentMode == .movesLimited {
                            Text("Moves: \(game.movesLeft)")
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundColor(Color.white.opacity(0.9))
                        }
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Text("Experiment Log")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.7))

                    Text(game.message)
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.9))
                        .multilineTextAlignment(.trailing)
                        .lineLimit(2)

                    HStack(spacing: 8) {
                        Text("Combo: \(game.currentCombo)x")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(AlchemyColors.solarEnergy)
                        Text("Best: \(game.bestCombo)x")
                            .font(.system(size: 10, weight: .regular, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.8))
                    }
                }
            }

            HStack(spacing: 8) {
                Button {
                    showAchievements = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "rosette")
                            .font(.system(size: 13, weight: .bold))
                        Text("Achievements")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Capsule())
                }

                Button {
                    showKnowledge = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "book.closed")
                            .font(.system(size: 13, weight: .bold))
                        Text("Codex")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Capsule())
                }

                Button {
                    showSkills = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 13, weight: .bold))
                        Text("Skills")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Capsule())
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("Level goal")
                        .font(.system(size: 10, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.6))
                    Text(game.currentGoal.description)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.9))
                        .lineLimit(2)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.4), radius: 10, x: 0, y: 8)
        )
    }

    private var gameBoard: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            let cellSize = size / CGFloat(game.gridSize) - 4

            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.06),
                                Color.white.opacity(0.03)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.6), radius: 16, x: 0, y: 10)

                // Grid lines imitation
                VStack(spacing: 0) {
                    ForEach(0..<game.gridSize, id: \.self) { _ in
                        Rectangle()
                            .fill(Color.white.opacity(0.08))
                            .frame(height: 0.5)
                        Spacer()
                    }
                }
                .padding(.vertical, 20)
                .padding(.horizontal, 20)

                HStack(spacing: 0) {
                    ForEach(0..<game.gridSize, id: \.self) { _ in
                        Rectangle()
                            .fill(Color.white.opacity(0.08))
                            .frame(width: 0.5)
                        Spacer()
                    }
                }
                .padding(.vertical, 20)
                .padding(.horizontal, 20)

                // Cells
                VStack(spacing: 4) {
                    ForEach(0..<game.gridSize, id: \.self) { y in
                        HStack(spacing: 4) {
                            ForEach(0..<game.gridSize, id: \.self) { x in
                                let cell = game.cells[y][x]
                                AlchemyCellView(
                                    cell: cell,
                                    isSelected: isSelected(x: x, y: y),
                                    size: cellSize
                                )
                                .onTapGesture {
                                    game.tapCell(x: x, y: y)
                                }
                            }
                        }
                    }
                }
                .padding(12)
            }
            .frame(width: size, height: size)
        }
        .frame(maxHeight: 420)
    }

    private var controlPanel: some View {
        HStack(spacing: 12) {
            Button(action: {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) {
                    game.performMerge()
                }
            }) {
                VStack(spacing: 4) {
                    Text("Activate Alchemy")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                    Text("Use Solar + Life Essences")
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [AlchemyColors.solarEnergy, Color.orange],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .foregroundColor(.black)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: AlchemyColors.solarEnergy.opacity(0.8), radius: 14, x: 0, y: 8)
            }

            Button(action: {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) {
                    game.resetBoard()
                }
            }) {
                VStack(spacing: 2) {
                    Text("New Board")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                    Text("Fresh experiment")
                        .font(.system(size: 10, weight: .regular, design: .rounded))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.08))
                )
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.6), radius: 10, x: 0, y: 6)
            }
        }
    }

    private func isSelected(x: Int, y: Int) -> Bool {
        if let solar = game.selectedSolarIndex, solar.x == x && solar.y == y {
            return true
        }
        let key = "\(x)-\(y)"
        return game.selectedLifeTargets.contains(key)
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
