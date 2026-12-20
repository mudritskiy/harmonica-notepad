//
//  HarmonicaNotePosition.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

nonisolated struct HarmonicaNotePosition: Codable, Equatable {
    var hole: Int
    var direction: BreathDirection
    var technique: NoteTechnique
}
