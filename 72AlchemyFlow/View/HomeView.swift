//
//  HomeView.swift
//  72AlchemyFlow
//
//  Main home screen for Alchemy Flow.
//

import SwiftUI

struct HomeView: View {
    let onStart: () -> Void
    let onOpenCodex: () -> Void
    let onOpenAchievements: () -> Void
    let onOpenSettings: () -> Void

    var body: some View {
        ZStack {
            AlchemyColors.background
                .ignoresSafeArea()
                .overlay(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.18),
                            Color.clear
                        ]),
                        center: .topTrailing,
                        startRadius: 40,
                        endRadius: 360
                    )
                    .blendMode(.screen)
                    .opacity(0.7)
                )

            VStack(spacing: 32) {
                VStack(spacing: 8) {
                    Text("Alchemy Flow")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AlchemyColors.solarEnergy, Color.white],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color.black.opacity(0.7), radius: 12, x: 0, y: 10)

                    Text("Merge with magic, think with strategy.")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.8))
                }
                .padding(.top, 20)

                VStack(spacing: 16) {
                    HStack(spacing: 16) {
                        statPill(title: "Mode", value: "Casual Puzzle")
                        statPill(title: "Grid", value: "6×6 Lab Table")
                    }

                    HStack(spacing: 16) {
                        statPill(title: "Energy", value: "Solar Drops")
                        statPill(title: "Matter", value: "Life Essences")
                    }
                }

                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.6), radius: 18, x: 0, y: 12)

                    VStack(spacing: 20) {
                        Text("Welcome to the Lunar Lab.")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)

                        Text("Shape Water, Fire and Air from Solar Drops and Life Essences. Discover rare Crystals and command the Storm.")
                            .font(.system(size: 13, weight: .regular, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.85))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 12)

                        Button(action: onStart) {
                            HStack(spacing: 8) {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 16, weight: .bold))
                                Text("Start Experiment")
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                            }
                            .padding(.horizontal, 32)
                            .padding(.vertical, 12)
                            .background(
                                LinearGradient(
                                    colors: [AlchemyColors.solarEnergy, Color.orange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .foregroundColor(.black)
                            .clipShape(Capsule())
                            .shadow(color: AlchemyColors.solarEnergy.opacity(0.9), radius: 18, x: 0, y: 10)
                        }

                        HStack(spacing: 16) {
                            Button(action: onOpenCodex) {
                                HStack(spacing: 6) {
                                    Image(systemName: "book.closed")
                                    Text("Codex")
                                }
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color.white.opacity(0.06))
                                .clipShape(Capsule())
                            }

                            Button(action: onOpenAchievements) {
                                HStack(spacing: 6) {
                                    Image(systemName: "rosette")
                                    Text("Achievements")
                                }
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color.white.opacity(0.06))
                                .clipShape(Capsule())
                            }

                            Button(action: onOpenSettings) {
                                HStack(spacing: 6) {
                                    Image(systemName: "gearshape")
                                    Text("Settings")
                                }
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color.white.opacity(0.06))
                                .clipShape(Capsule())
                            }
                        }
                        .foregroundColor(Color.white.opacity(0.95))
                    }
                    .padding(24)
                }

                Spacer()

                VStack(spacing: 4) {
                    Text("Tip")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(AlchemyColors.solarEnergy)
                    Text("Start small: try 1 Solar Drop with 1, 2 or 3 Life Essences and watch the elements appear.")
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .padding(.bottom, 24)
            }
        }
    }

    private func statPill(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(title.uppercased())
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .foregroundColor(Color.white.opacity(0.6))
            Text(value)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(Color.white)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

#Preview {
    HomeView(
        onStart: {},
        onOpenCodex: {},
        onOpenAchievements: {},
        onOpenSettings: {}
    )
    .preferredColorScheme(.dark)
}

