//
//  NoteTechnique.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 25.05.2025.
//

import Foundation

nonisolated enum NoteTechnique: Equatable, Codable, Identifiable {
    enum BendLevel: Int, Codable, Comparable, CaseIterable, Equatable {
        case none
        case level1
        case level2
        case level3

        static func < (lhs: Self, rhs: Self) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    case natural
    case bend(BendLevel)
    case overblow
    case overdraw

    var id: Int {
        switch self {
            case .natural: 1
            case .overblow: 2
            case .overdraw: 3
            case .bend(let level): 3 + level.rawValue
        }
    }

    var presentation: String {
        switch self {
            case .natural: .empty
            case .bend(let level): String(repeating: .apostrophe, count: level.rawValue)
            case .overblow,
                 .overdraw: .degree
        }
    }
}
