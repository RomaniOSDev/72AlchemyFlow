//
//  SkillsView.swift
//  72AlchemyFlow
//
//  Simple alchemist skills screen.
//

import SwiftUI

struct SkillsView: View {
    @ObservedObject var game: AlchemyGameViewModel

    private let maxEquipped = 2

    var body: some View {
        NavigationView {
            List {
                Section("Alchemist Skills") {
                    ForEach(game.skills) { skill in
                        HStack(alignment: .top, spacing: 12) {
                            Circle()
                                .fill(isEquipped(skill.id) ? AlchemyColors.solarEnergy : Color.white.opacity(0.12))
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Text(shortIcon(for: skill.id))
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundColor(.black)
                                )

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(skill.name)
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)

                                    Spacer()

                                    if isEquipped(skill.id) {
                                        Text("Equipped")
                                            .font(.system(size: 11, weight: .bold, design: .rounded))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(AlchemyColors.solarEnergy.opacity(0.9))
                                            .foregroundColor(.black)
                                            .clipShape(Capsule())
                                    } else {
                                        Button {
                                            toggle(skill.id)
                                        } label: {
                                            Text("Equip")
                                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 3)
                                                .background(Color.white.opacity(0.12))
                                                .foregroundColor(.white)
                                                .clipShape(Capsule())
                                        }
                                    }
                                }

                                Text(skill.detail)
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundColor(Color.white.opacity(0.8))

                                Text(skill.effectDescription)
                                    .font(.system(size: 11, weight: .regular, design: .rounded))
                                    .foregroundColor(Color.white.opacity(0.7))
                            }
                        }
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            toggle(skill.id)
                        }
                    }
                }

                Section("Hint") {
                    Text("You can equip up to \(maxEquipped) skills at once. Skills affect score, Solar Drops and combos.")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.8))
                        .padding(.vertical, 4)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AlchemyColors.background.ignoresSafeArea())
            .navigationTitle("Alchemist Skills")
        }
        .preferredColorScheme(.dark)
    }

    private func isEquipped(_ id: SkillId) -> Bool {
        game.equippedSkillIds.contains(id)
    }

    private func toggle(_ id: SkillId) {
        if game.equippedSkillIds.contains(id) {
            game.equippedSkillIds.remove(id)
        } else {
            if game.equippedSkillIds.count >= maxEquipped {
                // remove an arbitrary existing one (FIFO behavior not guaranteed, but fine for now)
                if let first = game.equippedSkillIds.first {
                    game.equippedSkillIds.remove(first)
                }
            }
            game.equippedSkillIds.insert(id)
        }

        // Refresh board Solar Drops count when efficiency changes on next reset
    }

    private func shortIcon(for id: SkillId) -> String {
        switch id {
        case .precision: return "P"
        case .efficiency: return "E"
        case .comboSurge: return "C"
        }
    }
}

#Preview {
    SkillsView(game: AlchemyGameViewModel())
        .preferredColorScheme(.dark)
}

