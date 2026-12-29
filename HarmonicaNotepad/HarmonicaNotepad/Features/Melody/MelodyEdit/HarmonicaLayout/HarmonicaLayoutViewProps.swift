//
//  HarmonicaLayoutViewProps.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 26.03.2026.
//

import SwiftUI

struct HarmonicaLayoutViewProps: Equatable {
    // MARK: - Properties
    let notesGrid: HarmonicaLayoutNotesGrid
    let keySize: CGSize
    let font: FontToken
    let serviceKeyboardProps: ServiceKeyboardProps

    let onNoteTap: (HarmonicaNote) -> Void

    var cardWidth: CGFloat { CGFloat(notesGrid.holesRange.count) * (keySize.width + 4) + 20 }

    // MARK: - Init
    init(
        notesGrid: HarmonicaLayoutNotesGrid,
        font: FontToken,
        serviceKeyboardEvents: EventStream<ServiceKeyboardEvent>,
        onNoteTap: @escaping (HarmonicaNote) -> Void
    ) {
        let fontCharWidth = font.size(with: "W")
        let keyWidth = fontCharWidth * 1.5
        let keySize = CGSize(width: keyWidth, height: keyWidth * 1.35)

        let serviceKeyboardProps = ServiceKeyboardProps(
            cornerRadius: 12,
            keySize: keySize,
            font: font,
            events: serviceKeyboardEvents
        )

        self.notesGrid = notesGrid
        self.keySize = keySize
        self.font = font
        self.serviceKeyboardProps = serviceKeyboardProps
        self.onNoteTap = onNoteTap
    }

    static func == (lhs: HarmonicaLayoutViewProps, rhs: HarmonicaLayoutViewProps) -> Bool {
        lhs.notesGrid == rhs.notesGrid &&
            lhs.keySize == rhs.keySize &&
            lhs.font == rhs.font &&
            lhs.serviceKeyboardProps == rhs.serviceKeyboardProps
    }
}
