//
//  KnowledgeBaseView.swift
//  72AlchemyFlow
//
//  Simple element codex (knowledge base).
//

import SwiftUI

struct KnowledgeBaseView: View {
    let entries: [KnowledgeEntry]
    let onClose: (() -> Void)?

    var body: some View {
        NavigationView {
            List {
                Section {
                    ForEach(entries) { entry in
                        HStack(spacing: 12) {
                            Text(entry.element.emoji)
                                .font(.system(size: 24))

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(entry.element.displayName)
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    if entry.isDiscovered {
                                        Text("Discovered")
                                            .font(.system(size: 11, weight: .bold, design: .rounded))
                                            .foregroundColor(AlchemyColors.solarEnergy)
                                    } else {
                                        Text("Unknown")
                                            .font(.system(size: 11, weight: .bold, design: .rounded))
                                            .foregroundColor(Color.white.opacity(0.4))
                                    }
                                }

                                Text(entry.description)
                                    .font(.system(size: 12, weight: .regular, design: .rounded))
                                    .foregroundColor(Color.white.opacity(0.8))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    HStack {
                        Text("Element Codex")
                        Spacer()
                        if let onClose {
                            Button(action: onClose) {
                                Text("Close")
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Color.white.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AlchemyColors.background.ignoresSafeArea())
            .navigationTitle("Alchemy Codex")
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    KnowledgeBaseView(
        entries: [
            KnowledgeEntry(element: .water, description: "Basic fluid of creation, born from Solar and Life in balance.", isDiscovered: true),
            KnowledgeEntry(element: .crystal, description: "A rare crystal forged from perfect balance of fire and ice.", isDiscovered: false)
        ],
        onClose: nil
    )
}

