//
//  AlchemyCell.swift
//  72AlchemyFlow
//
//  Single grid cell model.
//

import Foundation

struct AlchemyCell: Identifiable {
    let id = UUID()
    var kind: ElementKind
    var energyCost: Int   // for solar drops
    var lifeValue: Int    // 1, 2, 3 for different sizes

    static let empty = AlchemyCell(kind: .empty, energyCost: 0, lifeValue: 0)
}

