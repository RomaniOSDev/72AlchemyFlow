//
//  AlchemyGameViewModel.swift
//  72AlchemyFlow
//
//  Main game state & logic (MVVM ViewModel).
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class AlchemyGameViewModel: ObservableObject {
    @Published var gridSize: Int = 6
    @Published var cells: [[AlchemyCell]] = []

    @Published var selectedSolarIndex: (x: Int, y: Int)?
    @Published var selectedLifeTargets: Set<String> = []

    @Published var score: Int = 0
    @Published var level: Int = 1
    @Published var message: String = "Tap a Solar Drop to start an experiment."

    // Progression
    @Published var currentLevelConfig: AlchemyLevel
    @Published var currentMode: GameMode = .movesLimited
    @Published var currentGoal: LevelGoal
    @Published var movesLeft: Int = 30
    @Published var currentCombo: Int = 0
    @Published var bestCombo: Int = 0
    @Published var achievements: [AlchemyAchievement]
    @Published var knowledge: [KnowledgeEntry]
    @Published var pendingReward: AlchemyReward?

    // Counters for extended rewards
    @Published var totalMerges: Int = 0
    private var elementCreateCounts: [ElementKind: Int] = [:]

    // Skills
    @Published var skills: [AlchemySkill]
    @Published var equippedSkillIds: Set<SkillId> = []

    init() {
        // Level 1 config (simple demo)
        self.currentLevelConfig = AlchemyLevel(index: 1, targetScore: 400, solarBonus: 1)
        self.currentGoal = LevelGoal(
            kind: .score(target: 400),
            description: "Reach 400 score to complete the experiment."
        )

        // Initial achievements
        self.achievements = [
            AlchemyAchievement(id: .firstMerge,
                               isUnlocked: false,
                               title: "First Merge",
                               description: "Complete your very first alchemy merge."),
            AlchemyAchievement(id: .crystalMaker,
                               isUnlocked: false,
                               title: "Crystal Maker",
                               description: "Create a Crystal from fire and ice."),
            AlchemyAchievement(id: .stormBringer,
                               isUnlocked: false,
                               title: "Storm Bringer",
                               description: "Summon a Storm from steam and lightning."),
            AlchemyAchievement(id: .waterApprentice,
                               isUnlocked: false,
                               title: "Water Apprentice",
                               description: "Create Water 5 times in total."),
            AlchemyAchievement(id: .fireApprentice,
                               isUnlocked: false,
                               title: "Fire Apprentice",
                               description: "Create Fire 5 times in total."),
            AlchemyAchievement(id: .airApprentice,
                               isUnlocked: false,
                               title: "Air Apprentice",
                               description: "Create Air 5 times in total."),
            AlchemyAchievement(id: .elementScholar,
                               isUnlocked: false,
                               title: "Element Scholar",
                               description: "Discover 5 different advanced elements."),
            AlchemyAchievement(id: .codexScholar,
                               isUnlocked: false,
                               title: "Codex Scholar",
                               description: "Fill half of the Codex with discovered elements."),
            AlchemyAchievement(id: .codexMaster,
                               isUnlocked: false,
                               title: "Codex Master",
                               description: "Discover every advanced element in the Codex."),
            AlchemyAchievement(id: .level5,
                               isUnlocked: false,
                               title: "Journeyman Alchemist",
                               description: "Reach level 5."),
            AlchemyAchievement(id: .level10,
                               isUnlocked: false,
                               title: "Master Alchemist",
                               description: "Reach level 10.")
        ]

        // Knowledge base (full tree, but some undiscovered)
        self.knowledge = [
            KnowledgeEntry(
                element: .solarDrop,
                description: "Pure condensed solar energy. Rare and powerful. Combines with Life Essences to create basic elements.",
                isDiscovered: true
            ),
            KnowledgeEntry(
                element: .lifeEssenceSmall,
                description: "A tiny spark of living matter, basic ingredient for creation. Combines via Solar Drops into Water, Fire or Air.",
                isDiscovered: true
            ),
            KnowledgeEntry(
                element: .lifeEssenceMedium,
                description: "A stable fragment of life essence, ready to grow. Combines via Solar Drops into stronger elemental forms.",
                isDiscovered: true
            ),
            KnowledgeEntry(
                element: .lifeEssenceLarge,
                description: "A dense core of life essence, rich in potential. High Solar input can push it into advanced elements.",
                isDiscovered: true
            ),
            KnowledgeEntry(
                element: .water,
                description: "First elemental fluid, born from balanced energy and life. Combines with Fire → Steam, with Air → Ice.",
                isDiscovered: false
            ),
            KnowledgeEntry(
                element: .fire,
                description: "Raw burning force, created from excess life under solar focus. Combines with Water → Steam, with Air → Lightning, with Ice → Crystal.",
                isDiscovered: false
            ),
            KnowledgeEntry(
                element: .air,
                description: "Invisible currents of motion and change. Combines with Fire → Lightning, with Water → Ice.",
                isDiscovered: false
            ),
            KnowledgeEntry(
                element: .steam,
                description: "Vapor of transformation, between water and fire. Combines with Lightning → Storm.",
                isDiscovered: false
            ),
            KnowledgeEntry(
                element: .lightning,
                description: "Instant judgment of the sky, pure charged energy. Combines with Steam → Storm.",
                isDiscovered: false
            ),
            KnowledgeEntry(
                element: .ice,
                description: "Frozen stillness of time, water locked in silence. Combines with Fire → Crystal.",
                isDiscovered: false
            ),
            KnowledgeEntry(
                element: .storm,
                description: "Roaring equilibrium of clouds, wind and thunder. Result of Steam + Lightning.",
                isDiscovered: false
            ),
            KnowledgeEntry(
                element: .crystal,
                description: "Perfectly aligned matter, crystallized from extremes. Result of Ice + Fire.",
                isDiscovered: false
            )
        ]

        // Skills (all unlocked, up to 2 can be equipped)
        self.skills = [
            AlchemySkill(
                id: .precision,
                name: "Solar Precision",
                detail: "Score boost on advanced elements.",
                effectDescription: "+20% score when creating Water, Fire, Air, Steam, Lightning, Ice, Storm or Crystal."
            ),
            AlchemySkill(
                id: .efficiency,
                name: "Solar Efficiency",
                detail: "More Solar Drops at start.",
                effectDescription: "+1 Solar Drop when a new experiment board is created."
            ),
            AlchemySkill(
                id: .comboSurge,
                name: "Combo Surge",
                detail: "Combo-based bonus.",
                effectDescription: "+5% extra score per combo tier during a running combo."
            )
        ]

        // Start with precision equipped by default
        self.equippedSkillIds = [.precision]

        resetBoard()
    }

    func resetBoard() {
        cells = Array(
            repeating: Array(repeating: AlchemyCell.empty, count: gridSize),
            count: gridSize
        )
        score = 0
        currentCombo = 0
        bestCombo = 0
        totalMerges = 0
        elementCreateCounts = [:]

        // keep current level; board reset is a new experiment for this level
        selectedSolarIndex = nil
        selectedLifeTargets = []
        message = "Tap a Solar Drop to start an experiment."

        // reset moves for moves-limited mode
        switch currentMode {
        case .movesLimited:
            movesLeft = 30
        case .relaxed:
            movesLeft = 0
        case .timed:
            movesLeft = 0
        }

        spawnInitialElements()
    }

    private func spawnInitialElements() {
        // Spawn life essences
        for _ in 0..<(gridSize * 2) {
            spawnRandomLifeEssence()
        }
        // Spawn a few solar drops, plus bonus from level and skills
        let baseSolar = 3 + (equippedSkillIds.contains(.efficiency) ? 1 : 0)
        let extra = max(0, currentLevelConfig.solarBonus)
        for _ in 0..<(baseSolar + extra) {
            spawnSolarDrop()
        }
    }

    private func randomEmptyPosition() -> (x: Int, y: Int)? {
        var empty: [(Int, Int)] = []
        for y in 0..<gridSize {
            for x in 0..<gridSize {
                if cells[y][x].kind == .empty {
                    empty.append((x, y))
                }
            }
        }
        return empty.randomElement().map { ($0.0, $0.1) }
    }

    private func spawnRandomLifeEssence() {
        guard let pos = randomEmptyPosition() else { return }
        let size = [1, 2, 3].randomElement() ?? 1
        let kind: ElementKind
        switch size {
        case 1: kind = .lifeEssenceSmall
        case 2: kind = .lifeEssenceMedium
        default: kind = .lifeEssenceLarge
        }
        cells[pos.y][pos.x] = AlchemyCell(kind: kind, energyCost: 0, lifeValue: size)
    }

    private func spawnSolarDrop() {
        guard let pos = randomEmptyPosition() else { return }
        let energy = [1, 2].randomElement() ?? 1
        cells[pos.y][pos.x] = AlchemyCell(kind: .solarDrop, energyCost: energy, lifeValue: 0)
    }

    // MARK: - Interaction

    func tapCell(x: Int, y: Int) {
        let cell = cells[y][x]

        // First tap: select any non-empty element as a "core" element
        guard let currentSelection = selectedSolarIndex else {
            guard cell.kind != .empty else {
                message = "Choose an element, not an empty tile."
                return
            }

            selectedSolarIndex = (x, y)
            selectedLifeTargets.removeAll()

            switch cell.kind {
            case .solarDrop:
                message = "Select Life Essences to merge with this Solar Drop."
            default:
                message = "Select another element to merge with \(cell.kind.displayName)."
            }
            return
        }

        // Second (and further) taps: toggle targets
        if currentSelection.x == x && currentSelection.y == y {
            // Tapped the same cell again: cancel selection
            selectedSolarIndex = nil
            selectedLifeTargets.removeAll()
            message = "Selection cleared."
            return
        }

        let key = "\(x)-\(y)"

        let coreCell = cells[currentSelection.y][currentSelection.x]

        // Rules which cells can be added as targets
        let canBeTargetForSolar =
            (cell.kind == .lifeEssenceSmall || cell.kind == .lifeEssenceMedium || cell.kind == .lifeEssenceLarge)

        // For element-vs-element merges, запрещаем выбирать траву / пустоту / Solar
        let advancedKinds: Set<ElementKind> = [
            .water, .fire, .air, .steam, .lightning, .ice, .storm, .crystal
        ]
        let canBeTargetForElement = advancedKinds.contains(cell.kind)

        if coreCell.kind == .solarDrop {
            guard canBeTargetForSolar else {
                message = "Solar Drops can only merge with Life Essences."
                return
            }
        } else {
            guard canBeTargetForElement else {
                message = "Choose another element to merge with."
                return
            }
        }

        if selectedLifeTargets.contains(key) {
            selectedLifeTargets.remove(key)
        } else {
            selectedLifeTargets.insert(key)
        }
    }

    func performMerge() {
        guard let coreIndex = selectedSolarIndex else {
            message = "Select elements to start an experiment."
            return
        }

        let coreCell = cells[coreIndex.y][coreIndex.x]

        // Path 1: classic Solar + Life Essences
        if coreCell.kind == .solarDrop {
            mergeSolarWithLife(coreIndex: coreIndex)
        } else {
            mergeElementsFromCore(coreIndex: coreIndex)
        }
    }

    // MARK: - Merge helpers

    private func mergeSolarWithLife(coreIndex: (x: Int, y: Int)) {
        // Calculate total life and energy
        let solarCell = cells[coreIndex.y][coreIndex.x]
        let energy = solarCell.energyCost

        var totalLife = 0
        var lifePositions: [(x: Int, y: Int)] = []

        for key in selectedLifeTargets {
            let comps = key.split(separator: "-")
            if comps.count == 2,
               let x = Int(comps[0]),
               let y = Int(comps[1]),
               x >= 0, x < gridSize,
               y >= 0, y < gridSize
            {
                let cell = cells[y][x]
                totalLife += cell.lifeValue
                lifePositions.append((x, y))
            }
        }

        guard energy > 0, totalLife > 0 else {
            message = "Choose at least one Life Essence."
            return
        }

        let resultKind = resultingElement(energy: energy, life: totalLife)

        withAnimation(.easeInOut(duration: 0.25)) {
            // Clear used cells
            cells[coreIndex.y][coreIndex.x] = .empty
            for pos in lifePositions {
                cells[pos.y][pos.x] = .empty
            }

            // Place result on solar cell position
            cells[coreIndex.y][coreIndex.x] = AlchemyCell(kind: resultKind, energyCost: 0, lifeValue: 0)
        }

        // Register stats
        totalMerges += 1
        elementCreateCounts[resultKind, default: 0] += 1

        // Combo & moves
        currentCombo += 1
        bestCombo = max(bestCombo, currentCombo)
        if currentMode == .movesLimited {
            movesLeft = max(movesLeft - 1, 0)
        }

        let baseScore = scoreFor(resultKind: resultKind)
        let gainedScore = applyScoreModifiers(base: baseScore, for: resultKind)
        score += gainedScore

        message = "You created \(resultKind.displayName)! +\(gainedScore) pts"

        registerDiscovery(for: resultKind)
        updateAchievements(for: resultKind, isForged: false)
        evaluateGoalProgress(for: resultKind)
        checkLevelUpIfNeeded()

        // Clean selection
        selectedSolarIndex = nil
        selectedLifeTargets.removeAll()

        // Small progression: spawn new elements
        spawnRandomLifeEssence()
        if Bool.random() {
            spawnSolarDrop()
        }

        applyGravity()
    }

    private func mergeElementsFromCore(coreIndex: (x: Int, y: Int)) {
        guard let targetKey = selectedLifeTargets.first else {
            message = "Select at least one element to merge with."
            return
        }

        let comps = targetKey.split(separator: "-")
        guard comps.count == 2,
              let tx = Int(comps[0]),
              let ty = Int(comps[1]),
              tx >= 0, tx < gridSize,
              ty >= 0, ty < gridSize
        else {
            message = "Invalid target selection."
            return
        }

        let coreKind = cells[coreIndex.y][coreIndex.x].kind
        let targetKind = cells[ty][tx].kind

        guard let resultKind = mergeElements(coreKind, targetKind) else {
            message = "These elements cannot be merged yet."
            currentCombo = 0
            return
        }

        withAnimation(.easeInOut(duration: 0.25)) {
            cells[coreIndex.y][coreIndex.x] = .empty
            cells[ty][tx] = .empty
            cells[coreIndex.y][coreIndex.x] = AlchemyCell(kind: resultKind, energyCost: 0, lifeValue: 0)
        }

        // Register stats
        totalMerges += 1
        elementCreateCounts[resultKind, default: 0] += 1

        // Combo & moves
        currentCombo += 1
        bestCombo = max(bestCombo, currentCombo)
        if currentMode == .movesLimited {
            movesLeft = max(movesLeft - 1, 0)
        }

        let baseScore = scoreFor(resultKind: resultKind)
        let gainedScore = applyScoreModifiers(base: baseScore, for: resultKind)
        score += gainedScore
        message = "You forged \(resultKind.displayName)! +\(gainedScore) pts"

        registerDiscovery(for: resultKind)
        updateAchievements(for: resultKind, isForged: true)
        evaluateGoalProgress(for: resultKind)
        checkLevelUpIfNeeded()

        selectedSolarIndex = nil
        selectedLifeTargets.removeAll()

        applyGravity()
    }

    private func mergeElements(_ a: ElementKind, _ b: ElementKind) -> ElementKind? {
        // Level 2 combinations
        let pair: Set<ElementKind> = [a, b]

        if pair == [.water, .fire] {
            return .steam       // 💧 + 🔥 = 🌫️
        }
        if pair == [.fire, .air] {
            return .lightning   // 🔥 + 🌪️ = ⚡
        }
        if pair == [.water, .air] {
            return .ice         // 💧 + 🌪️ = ❄️
        }

        // Level 3 combinations
        if pair == [.steam, .lightning] {
            return .storm       // 🌫️ + ⚡ = ☁️
        }
        if pair == [.ice, .fire] {
            return .crystal     // ❄️ + 🔥 = 💎
        }

        return nil
    }

    private func resultingElement(energy: Int, life: Int) -> ElementKind {
        // Simple approximation of the described recipes
        switch (energy, life) {
        case (1, 1):
            return .water
        case (1, 2...3):
            return .fire
        case (2, 1):
            return .air
        case (1, 4...), (2, 2...3):
            return .steam
        case (2, 4...), (3..., 2...):
            return .lightning
        default:
            return .ice
        }
    }

    private func scoreFor(resultKind: ElementKind) -> Int {
        switch resultKind {
        case .water: return 50
        case .fire: return 80
        case .air: return 80
        case .steam: return 120
        case .lightning: return 200
        case .ice: return 100
        case .storm: return 400
        case .crystal: return 600
        default: return 30
        }
    }

    // MARK: - Progress helpers

    private func applyScoreModifiers(base: Int, for element: ElementKind) -> Int {
        var multiplier: Double = 1.0

        let advanced: Set<ElementKind> = [.water, .fire, .air, .steam, .lightning, .ice, .storm, .crystal]

        // Precision: boost advanced elements
        if equippedSkillIds.contains(.precision), advanced.contains(element) {
            multiplier += 0.2
        }

        // Combo Surge: scales with current combo
        if equippedSkillIds.contains(.comboSurge), currentCombo > 1 {
            let bonusPerTier = 0.05
            multiplier += Double(currentCombo - 1) * bonusPerTier
        }

        let modified = Int(Double(base) * multiplier)
        return max(modified, base)
    }

    private func applyGravity() {
        // Simple column-based gravity: elements fall down to fill empty spaces
        for x in 0..<gridSize {
            var column: [AlchemyCell] = []
            for y in 0..<gridSize {
                let cell = cells[y][x]
                if cell.kind != .empty {
                    column.append(cell)
                }
            }
            let emptiesCount = gridSize - column.count
            let newColumn = Array(repeating: AlchemyCell.empty, count: emptiesCount) + column
            for y in 0..<gridSize {
                cells[y][x] = newColumn[y]
            }
        }
    }

    private func evaluateGoalProgress(for created: ElementKind) {
        switch currentGoal.kind {
        case .score(let target):
            if score >= target {
                message = "Goal complete! You reached the target score."
            } else if currentMode == .movesLimited && movesLeft == 0 {
                message = "No moves left. Goal not completed."
            }
        case .createElement(let kind, let count):
            let createdCount = elementCreateCounts[kind, default: 0]
            if createdCount >= count {
                message = "Goal complete! You created enough \(kind.displayName)."
            } else if currentMode == .movesLimited && movesLeft == 0 {
                message = "No moves left. Goal not completed."
            }
        }
    }

    private func registerDiscovery(for element: ElementKind) {
        guard element != .empty,
              element != .solarDrop,
              !element.rawValue.hasPrefix("lifeEssence") else { return }

        if let idx = knowledge.firstIndex(where: { $0.element == element }) {
            if !knowledge[idx].isDiscovered {
                knowledge[idx].isDiscovered = true
            }
        }
    }

    private func updateAchievements(for element: ElementKind, isForged: Bool) {
        // First merge — первое успешное слияние
        if totalMerges == 1,
           let idx = achievements.firstIndex(where: { $0.id == .firstMerge }),
           !achievements[idx].isUnlocked {
            achievements[idx].isUnlocked = true
            pendingReward = AlchemyReward(
                title: "First Merge",
                description: "You completed your very first alchemy merge."
            )
        }

        // Element-specific counters
        let waterCount = elementCreateCounts[.water, default: 0]
        let fireCount = elementCreateCounts[.fire, default: 0]
        let airCount = elementCreateCounts[.air, default: 0]

        if waterCount >= 5,
           let idx = achievements.firstIndex(where: { $0.id == .waterApprentice }),
           !achievements[idx].isUnlocked {
            achievements[idx].isUnlocked = true
            pendingReward = AlchemyReward(
                title: "Water Apprentice",
                description: "You have shaped Water at least 5 times."
            )
        }

        if fireCount >= 5,
           let idx = achievements.firstIndex(where: { $0.id == .fireApprentice }),
           !achievements[idx].isUnlocked {
            achievements[idx].isUnlocked = true
            pendingReward = AlchemyReward(
                title: "Fire Apprentice",
                description: "You have ignited Fire at least 5 times."
            )
        }

        if airCount >= 5,
           let idx = achievements.firstIndex(where: { $0.id == .airApprentice }),
           !achievements[idx].isUnlocked {
            achievements[idx].isUnlocked = true
            pendingReward = AlchemyReward(
                title: "Air Apprentice",
                description: "You have summoned Air at least 5 times."
            )
        }

        // Crystal Maker
        if element == .crystal,
           let idx = achievements.firstIndex(where: { $0.id == .crystalMaker }),
           !achievements[idx].isUnlocked {
            achievements[idx].isUnlocked = true
            pendingReward = AlchemyReward(
                title: "Crystal Maker",
                description: "You forged a rare Crystal from extremes."
            )
        }

        // Storm Bringer
        if element == .storm,
           let idx = achievements.firstIndex(where: { $0.id == .stormBringer }),
           !achievements[idx].isUnlocked {
            achievements[idx].isUnlocked = true
            pendingReward = AlchemyReward(
                title: "Storm Bringer",
                description: "You summoned a powerful Storm."
            )
        }

        // Element Scholar / Codex achievements based on discovered entries
        let advancedElements: [ElementKind] = [.water, .fire, .air, .steam, .lightning, .ice, .storm, .crystal]
        let discoveredAdvanced = knowledge.filter { advancedElements.contains($0.element) && $0.isDiscovered }
        let discoveredCount = discoveredAdvanced.count
        let totalAdvanced = advancedElements.count

        if discoveredCount >= 5,
           let idx = achievements.firstIndex(where: { $0.id == .elementScholar }),
           !achievements[idx].isUnlocked {
            achievements[idx].isUnlocked = true
            pendingReward = AlchemyReward(
                title: "Element Scholar",
                description: "You have discovered at least 5 advanced elements."
            )
        }

        if discoveredCount >= totalAdvanced / 2,
           let idx = achievements.firstIndex(where: { $0.id == .codexScholar }),
           !achievements[idx].isUnlocked {
            achievements[idx].isUnlocked = true
            pendingReward = AlchemyReward(
                title: "Codex Scholar",
                description: "You have filled half of the Codex with advanced elements."
            )
        }

        if discoveredCount == totalAdvanced,
           let idx = achievements.firstIndex(where: { $0.id == .codexMaster }),
           !achievements[idx].isUnlocked {
            achievements[idx].isUnlocked = true
            pendingReward = AlchemyReward(
                title: "Codex Master",
                description: "You have discovered every advanced element in the Codex."
            )
        }

        // Level-based milestones
        if level >= 5,
           let idx = achievements.firstIndex(where: { $0.id == .level5 }),
           !achievements[idx].isUnlocked {
            achievements[idx].isUnlocked = true
            pendingReward = AlchemyReward(
                title: "Journeyman Alchemist",
                description: "You have reached level 5."
            )
        }

        if level >= 10,
           let idx = achievements.firstIndex(where: { $0.id == .level10 }),
           !achievements[idx].isUnlocked {
            achievements[idx].isUnlocked = true
            pendingReward = AlchemyReward(
                title: "Master Alchemist",
                description: "You have reached level 10."
            )
        }
    }

    private func checkLevelUpIfNeeded() {
        guard score >= currentLevelConfig.targetScore else { return }

        level += 1
        let newIndex = level
        let newTarget = Int(Double(currentLevelConfig.targetScore) * 1.6)
        let newBonus = currentLevelConfig.solarBonus + 1
        currentLevelConfig = AlchemyLevel(index: newIndex, targetScore: newTarget, solarBonus: newBonus)

        pendingReward = AlchemyReward(
            title: "Level \(level) reached",
            description: "New experiment unlocked with +\(currentLevelConfig.solarBonus) Solar Drop at start."
        )

        // New level = fresh board
        resetBoard()
    }
}

