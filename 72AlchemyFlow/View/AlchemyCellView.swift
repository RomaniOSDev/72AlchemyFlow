//
//  AlchemyCellView.swift
//  72AlchemyFlow
//
//  Single grid cell view.
//

import SwiftUI

struct AlchemyCellView: View {
    let cell: AlchemyCell
    let isSelected: Bool
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.02))

            if cell.kind != .empty {
                Circle()
                    .fill(fillColor.opacity(0.9))
                    .shadow(color: fillColor.opacity(0.8), radius: 12, x: 0, y: 6)
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(0.4), lineWidth: 1)
                    )
                    .scaleEffect(isSelected ? 0.95 : 0.88)
                    .animation(.easeInOut(duration: 0.18), value: isSelected)

                Text(cell.kind.emoji)
                    .font(.system(size: size * 0.4))
            }

            if isSelected {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(AlchemyColors.solarEnergy, lineWidth: 2)
                    .shadow(color: AlchemyColors.solarEnergy.opacity(0.9), radius: 10, x: 0, y: 0)
            }
        }
        .frame(width: size, height: size)
    }

    private var fillColor: Color {
        switch cell.kind {
        case .solarDrop:
            return AlchemyColors.solarEnergy
        case .lifeEssenceSmall, .lifeEssenceMedium, .lifeEssenceLarge:
            return AlchemyColors.lifeEssence
        case .water:
            return Color.blue.opacity(0.9)
        case .fire:
            return Color.orange
        case .air:
            return Color.white.opacity(0.8)
        case .steam:
            return Color.gray.opacity(0.7)
        case .lightning:
            return Color.purple
        case .ice:
            return Color.cyan
        case .storm:
            return Color.gray
        case .crystal:
            return Color(hue: 0.6, saturation: 0.7, brightness: 1.0)
        case .empty:
            return Color.clear
        }
    }
}

#Preview {
    AlchemyCellView(
        cell: AlchemyCell(kind: .solarDrop, energyCost: 1, lifeValue: 0),
        isSelected: true,
        size: 48
    )
    .preferredColorScheme(.dark)
}

