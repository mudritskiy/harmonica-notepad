//
//  HarmonicaNote.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 01.07.2025.
//

@preconcurrency import MusicTheory

nonisolated struct HarmonicaNote: Equatable {
    // MARK: - Properties
    let position: HarmonicaNotePosition
    var basePitch: Pitch

    var hole: Int { position.hole }
    var direction: BreathDirection { position.direction }
    var technique: NoteTechnique { position.technique }
    var midiNote: UInt8 { UInt8(clamping: basePitch.rawValue) }
    var presentation: String { "\(direction.presentation)\(hole)\(technique.presentation)" }

    var velocity: UInt8 {
        switch technique {
            case .natural: 80
            case .bend: 90
            case .overblow,
                 .overdraw: 100
        }
    }

    // MARK: - Init
    init(hole: Int, direction: BreathDirection, technique: NoteTechnique, basePitch: Pitch) {
        position = HarmonicaNotePosition(
            hole: hole,
            direction: direction,
            technique: technique
        )
        self.basePitch = basePitch
    }
}

// MARK: - Presets
nonisolated extension HarmonicaNote {
    static let `default` = HarmonicaNote(
        hole: 1,
        direction: .blow,
        technique: .natural,
        basePitch: .default
    )

    static let maxPresentationSize = HarmonicaNote(
        hole: 10,
        direction: .draw,
        technique: .bend(.level2),
        basePitch: .default
    )
}
