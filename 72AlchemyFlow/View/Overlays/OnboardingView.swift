//
//  OnboardingView.swift
//  72AlchemyFlow
//
//  Three-screen onboarding for Alchemy Flow.
//

import SwiftUI

struct OnboardingView: View {
    let onFinished: () -> Void

    @State private var pageIndex: Int = 0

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

            VStack {
                TabView(selection: $pageIndex) {
                    page(
                        title: "Welcome to the Lunar Lab",
                        subtitle: "Tap Solar Drops and Life Essences to craft the first elemental forces.",
                        icon: "sun.max.fill"
                    )
                    .tag(0)

                    page(
                        title: "Master the Elements",
                        subtitle: "Combine Water, Fire and Air into Steam, Lightning, Ice and beyond.",
                        icon: "flame.fill"
                    )
                    .tag(1)

                    page(
                        title: "Chase High Scores",
                        subtitle: "Trigger combos, unlock skills and complete level goals as a true alchemist.",
                        icon: "sparkles"
                    )
                    .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))

                HStack {
                    Button("Skip") {
                        onFinished()
                    }
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.8))

                    Spacer()

                    HStack(spacing: 6) {
                        ForEach(0..<3) { idx in
                            Circle()
                                .fill(idx == pageIndex ? AlchemyColors.solarEnergy : Color.white.opacity(0.3))
                                .frame(width: idx == pageIndex ? 10 : 6, height: idx == pageIndex ? 10 : 6)
                        }
                    }

                    Spacer()

                    Button(pageIndex == 2 ? "Start" : "Next") {
                        if pageIndex < 2 {
                            pageIndex += 1
                        } else {
                            onFinished()
                        }
                    }
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(
                        LinearGradient(
                            colors: [AlchemyColors.solarEnergy, Color.orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .foregroundColor(.black)
                    .clipShape(Capsule())
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func page(title: String, subtitle: String, icon: String) -> some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: icon)
                .font(.system(size: 56))
                .foregroundStyle(
                    LinearGradient(
                        colors: [AlchemyColors.solarEnergy, Color.white],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color.black.opacity(0.7), radius: 12, x: 0, y: 10)

            Text(title)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            Text(subtitle)
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(Color.white.opacity(0.85))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()
        }
    }
}

#Preview {
    OnboardingView(onFinished: {})
        .preferredColorScheme(.dark)
}

