//
//  ElementKind.swift
//  72AlchemyFlow
//
//  Game element type definitions.
//

import Foundation

enum ElementKind: String {
    case solarDrop
    case lifeEssenceSmall
    case lifeEssenceMedium
    case lifeEssenceLarge

    case water
    case fire
    case air

    case steam
    case lightning
    case ice

    case storm
    case crystal

    case empty

    var displayName: String {
        switch self {
        case .solarDrop: return "Solar Drop"
        case .lifeEssenceSmall: return "Life Essence (S)"
        case .lifeEssenceMedium: return "Life Essence (M)"
        case .lifeEssenceLarge: return "Life Essence (L)"
        case .water: return "Water"
        case .fire: return "Fire"
        case .air: return "Air"
        case .steam: return "Steam"
        case .lightning: return "Lightning"
        case .ice: return "Ice"
        case .storm: return "Storm"
        case .crystal: return "Crystal"
        case .empty: return ""
        }
    }

    var emoji: String {
        switch self {
        case .solarDrop: return "☀️"
        case .lifeEssenceSmall, .lifeEssenceMedium, .lifeEssenceLarge: return "🌿"
        case .water: return "💧"
        case .fire: return "🔥"
        case .air: return "🌪️"
        case .steam: return "🌫️"
        case .lightning: return "⚡"
        case .ice: return "❄️"
        case .storm: return "☁️"
        case .crystal: return "💎"
        case .empty: return ""
        }
    }
}

