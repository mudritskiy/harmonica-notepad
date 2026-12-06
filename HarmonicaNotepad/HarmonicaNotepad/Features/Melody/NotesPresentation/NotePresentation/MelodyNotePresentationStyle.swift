//
//  MelodyNotePresentationStyle.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 31.03.2026.
//

import SwiftUI

enum MelodyNotePresentationStyle {
    case numbersPrimary

    var width: CGFloat {
        switch self {
            case .numbersPrimary:
                let props = MelodyNotePresentationNumberPrimaryViewProps()
                return props.directionWidth + props.holeWidth + props.techniqueWidth
        }
    }

    var height: CGFloat {
        switch self {
            case .numbersPrimary:
                let props = MelodyNotePresentationNumberPrimaryViewProps()
                return props.baseFont.size(with: "W")
        }
    }

    @ViewBuilder
    func makeView(state: MelodyNotePresentationState) -> some View {
        switch self {
            case .numbersPrimary:
                let props = MelodyNotePresentationNumberPrimaryViewProps()
                MelodyNotePresentationNumberPrimaryView(state: state, props: props)
        }
    }
}

struct MelodyNotePresentationState {
    let note: HarmonicaNote
    let type: MelodyNoteType
    let isPlaying: Bool
}
