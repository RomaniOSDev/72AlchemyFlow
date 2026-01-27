//
//  AchievementsView.swift
//  72AlchemyFlow
//
//  Simple achievements list overlay.
//

import SwiftUI

struct AchievementsView: View {
    let achievements: [AlchemyAchievement]

    var body: some View {
        NavigationView {
            List {
                Section("Achievements") {
                    ForEach(achievements) { achievement in
                        HStack(spacing: 12) {
                            Circle()
                                .fill(achievement.isUnlocked ? AlchemyColors.solarEnergy : Color.gray.opacity(0.5))
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Image(systemName: achievement.isUnlocked ? "checkmark.seal.fill" : "seal")
                                        .foregroundColor(.black)
                                        .font(.system(size: 14, weight: .bold))
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                Text(achievement.title)
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)

                                Text(achievement.description)
                                    .font(.system(size: 12, weight: .regular, design: .rounded))
                                    .foregroundColor(Color.white.opacity(0.8))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AlchemyColors.background.ignoresSafeArea())
            .navigationTitle("Achievements")
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    AchievementsView(
        achievements: [
            AlchemyAchievement(id: .firstMerge, isUnlocked: true, title: "First Merge", description: "Complete your very first alchemy merge."),
            AlchemyAchievement(id: .crystalMaker, isUnlocked: false, title: "Crystal Maker", description: "Create a Crystal from fire and ice.")
        ]
    )
}

