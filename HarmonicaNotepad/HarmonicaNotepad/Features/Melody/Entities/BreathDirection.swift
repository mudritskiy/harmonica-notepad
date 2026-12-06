//
//  BreathDirection.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 25.05.2025.
//

import Foundation

nonisolated enum BreathDirection: Int, Codable, CaseIterable {
    case blow = 1
    case draw

    var presentation: String {
        switch self {
            case .blow: .empty
            case .draw: .minus
        }
    }
}
