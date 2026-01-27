//
//  PlayerProgress.swift
//  72AlchemyFlow
//
//  Simple progression/achievements models.
//

import Foundation

struct AlchemyLevel {
    let index: Int
    let targetScore: Int
    let solarBonus: Int
}

struct AlchemyReward {
    let title: String
    let description: String
}

// MARK: - Modes & Level Goals

enum GameMode: String {
    case relaxed
    case movesLimited
    case timed
}

enum LevelGoalKind {
    case score(target: Int)
    case createElement(kind: ElementKind, count: Int)
}

struct LevelGoal {
    let kind: LevelGoalKind
    let description: String
}

// MARK: - Achievements

enum AchievementId: String, CaseIterable {
    case firstMerge
    case crystalMaker
    case stormBringer
    case waterApprentice
    case fireApprentice
    case airApprentice
    case elementScholar
    case codexScholar
    case codexMaster
    case level5
    case level10
}

struct AlchemyAchievement: Identifiable {
    let id: AchievementId
    var isUnlocked: Bool
    let title: String
    let description: String
}

struct KnowledgeEntry: Identifiable {
    let id = UUID()
    let element: ElementKind
    let description: String
    var isDiscovered: Bool
}

// MARK: - Alchemist Skills

enum SkillId: String, CaseIterable, Identifiable {
    case precision
    case efficiency
    case comboSurge

    var id: String { rawValue }
}

struct AlchemySkill: Identifiable {
    let id: SkillId
    let name: String
    let detail: String
    let effectDescription: String
}


