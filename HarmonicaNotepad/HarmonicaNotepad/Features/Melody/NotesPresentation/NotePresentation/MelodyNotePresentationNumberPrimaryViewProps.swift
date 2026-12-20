//
//  MelodyNotePresentationNumberPrimaryViewProps.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import CoreGraphics

struct MelodyNotePresentationNumberPrimaryViewProps {
    // MARK: - Properties
    let baseNote = HarmonicaNote.maxPresentationSize

    let baseFont: FontToken = .headline
    let techniqueFont: FontToken = .body2

    let directionWidth: CGFloat
    let holeWidth: CGFloat
    let techniqueWidth: CGFloat

    // MARK: - Init
    init() {
        directionWidth = baseFont.size(with: baseNote.direction.presentation)
        holeWidth = baseFont.size(with: String(baseNote.hole))
        techniqueWidth = techniqueFont.size(with: baseNote.technique.presentation)
    }
}
