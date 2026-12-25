//
//  MelodyNotesPresentationViewProps.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import CoreGraphics

struct MelodyNotesPresentationViewProps: Equatable {
    // MARK: - Properties
    let presentationStyle: MelodyNotePresentationStyle
    let melodyRows: [MelodyRow]
    let playerEventStream: () -> AsyncStream<PlayerEvent>

    let rowHeight: CGFloat
    let itemWidth: CGFloat

    // MARK: - Init
    init(
        presentationStyle: MelodyNotePresentationStyle = .numbersPrimary,
        melodyRows: [MelodyRow],
        playerEventStream: @escaping () -> AsyncStream<PlayerEvent>
    ) {
        self.presentationStyle = presentationStyle
        self.melodyRows = melodyRows
        self.playerEventStream = playerEventStream

        rowHeight = presentationStyle.height
        itemWidth = presentationStyle.width
    }

    static func == (lhs: MelodyNotesPresentationViewProps, rhs: MelodyNotesPresentationViewProps) -> Bool {
        lhs.melodyRows == rhs.melodyRows
    }
}
