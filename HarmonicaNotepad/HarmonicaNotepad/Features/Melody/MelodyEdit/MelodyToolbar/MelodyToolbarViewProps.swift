//
//  MelodyToolbarViewProps.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

struct MelodyToolbarViewProps: Equatable {
    let playerEventStream: () -> AsyncStream<PlayerEvent>

    let tempoTitle: String
    let keyTitle: String

    let onPlayTap: Action
    let onClearTap: Action
    let onTempoTap: Action
    let onKeyTap: Action

    static func == (lhs: MelodyToolbarViewProps, rhs: MelodyToolbarViewProps) -> Bool {
        lhs.tempoTitle == rhs.tempoTitle &&
            lhs.keyTitle == rhs.keyTitle
    }
}
