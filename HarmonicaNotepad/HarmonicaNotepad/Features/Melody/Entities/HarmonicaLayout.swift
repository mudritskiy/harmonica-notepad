//
//  HarmonicaLayout.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 25.05.2025.
//

@preconcurrency import MusicTheory

nonisolated struct HarmonicaLayout {
    // MARK: - Properties
    static let baseLayout: [(
        hole: Int,
        direction: BreathDirection,
        technique: NoteTechnique,
        pitch: Pitch
    )] = [
        (1, .blow, .natural, Pitch(key: Key(type: .c), octave: 4)),
        (1, .draw, .natural, Pitch(key: Key(type: .d), octave: 4)),
        (1, .draw, .bend(.level1), Pitch(key: Key(type: .d, accidental: .flat), octave: 4)),
        (1, .blow, .overblow, Pitch(key: Key(type: .e, accidental: .flat), octave: 4)),

        (2, .blow, .natural, Pitch(key: Key(type: .e), octave: 4)),
        (2, .draw, .natural, Pitch(key: Key(type: .g), octave: 4)),
        (2, .draw, .bend(.level1), Pitch(key: Key(type: .g, accidental: .flat), octave: 4)),
        (2, .draw, .bend(.level2), Pitch(key: Key(type: .f), octave: 4)),

        (3, .blow, .natural, Pitch(key: Key(type: .g), octave: 4)),
        (3, .draw, .natural, Pitch(key: Key(type: .b), octave: 4)),
        (3, .draw, .bend(.level1), Pitch(key: Key(type: .b, accidental: .flat), octave: 4)),
        (3, .draw, .bend(.level2), Pitch(key: Key(type: .a), octave: 4)),
        (3, .draw, .bend(.level3), Pitch(key: Key(type: .a, accidental: .flat), octave: 4)),

        (4, .blow, .natural, Pitch(key: Key(type: .c), octave: 5)),
        (4, .draw, .natural, Pitch(key: Key(type: .d), octave: 5)),
        (4, .draw, .bend(.level1), Pitch(key: Key(type: .d, accidental: .flat), octave: 5)),
        (4, .blow, .overblow, Pitch(key: Key(type: .e, accidental: .flat), octave: 5)),

        (5, .blow, .natural, Pitch(key: Key(type: .e), octave: 5)),
        (5, .draw, .natural, Pitch(key: Key(type: .f), octave: 5)),
        (5, .blow, .overblow, Pitch(key: Key(type: .g, accidental: .flat), octave: 5)),

        (6, .blow, .natural, Pitch(key: Key(type: .g), octave: 5)),
        (6, .draw, .natural, Pitch(key: Key(type: .a), octave: 5)),
        (6, .draw, .bend(.level1), Pitch(key: Key(type: .a, accidental: .flat), octave: 5)),
        (6, .blow, .overblow, Pitch(key: Key(type: .b, accidental: .flat), octave: 5)),

        (7, .blow, .natural, Pitch(key: Key(type: .c), octave: 6)),
        (7, .draw, .natural, Pitch(key: Key(type: .b), octave: 5)),
        (7, .draw, .overdraw, Pitch(key: Key(type: .d, accidental: .flat), octave: 6)),

        (8, .blow, .natural, Pitch(key: Key(type: .e), octave: 6)),
        (8, .draw, .natural, Pitch(key: Key(type: .d), octave: 6)),
        (8, .blow, .bend(.level1), Pitch(key: Key(type: .e, accidental: .flat), octave: 6)),

        (9, .blow, .natural, Pitch(key: Key(type: .g), octave: 6)),
        (9, .draw, .natural, Pitch(key: Key(type: .f), octave: 6)),
        (9, .blow, .bend(.level1), Pitch(key: Key(type: .g, accidental: .flat), octave: 6)),
        (9, .draw, .overdraw, Pitch(key: Key(type: .a, accidental: .flat), octave: 6)),

        (10, .blow, .natural, Pitch(key: Key(type: .c), octave: 7)),
        (10, .draw, .natural, Pitch(key: Key(type: .a), octave: 6)),
        (10, .blow, .bend(.level1), Pitch(key: Key(type: .b), octave: 6)),
        (10, .blow, .bend(.level2), Pitch(key: Key(type: .b, accidental: .flat), octave: 6)),
        (10, .draw, .overblow, Pitch(key: Key(type: .d, accidental: .flat), octave: 6))
    ]

    var key: Key
    let notes: [HarmonicaNote]

    // MARK: - Init
    init(key: Key) {
        self.key = key
        notes = HarmonicaLayout._generateNotes(for: key)
    }

    // MARK: - Private
    private static func _generateNotes(for key: Key) -> [HarmonicaNote] {
        if key.type == .c && key.accidental == .natural {
            return baseLayout.map { layout in
                HarmonicaNote(
                    hole: layout.hole,
                    direction: layout.direction,
                    technique: layout.technique,
                    basePitch: layout.pitch
                )
            }
        }

        let semitoneMap: [Key.KeyType: Int] = [
            .c: 0, .d: 2, .e: 4, .f: 5, .g: 7, .a: 9, .b: 11
        ]

        let baseSemitones = semitoneMap[.c] ?? 0
        let targetSemitones = (semitoneMap[key.type] ?? 0) + key.accidental.rawValue
        let semitoneDifference = ((targetSemitones - baseSemitones) % 12 + 12) % 12

        let interval: Interval = switch semitoneDifference {
            case 0: .P1
            case 1: .A1
            case 2: .M2
            case 3: .m3
            case 4: .M3
            case 5: .P4
            case 6: .A4
            case 7: .P5
            case 8: .m6
            case 9: .M6
            case 10: .m7
            case 11: .M7
            default: .P1
        }

        return baseLayout.map { layout in
            let transposedPitch = layout.pitch + interval

            return HarmonicaNote(
                hole: layout.hole,
                direction: layout.direction,
                technique: layout.technique,
                basePitch: transposedPitch
            )
        }
    }
}
