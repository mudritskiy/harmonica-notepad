//
//  SongEditScreenViewModel.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 03.11.2025.
//

import MusicTheory
import SwiftUI

@Observable
final class SongEditScreenViewModel {
    // MARK: - Dependencies
    private let _onSave: (HarmonicaSongProperties) -> Void

    // MARK: - Properties
    var songId: SongId
    var melody: Melody
    var songProperties: HarmonicaSongProperties

    // MARK: - Init
    init(
        songId: SongId,
        properties: HarmonicaSongProperties,
        melody: Melody,
        onSave: @escaping (HarmonicaSongProperties) -> Void
    ) {
        _onSave = onSave
        self.songId = songId
        songProperties = SongEditableProperties(with: properties)
        self.melody = melody
    }

    convenience init(song: HarmonicaSong?, onSave: @escaping (HarmonicaSongProperties) -> Void) {
        if let song {
            self.init(songId: song.id, properties: song, melody: song.melody.value, onSave: onSave)
        } else {
            self.init(songId: UUID(), properties: SongEditableProperties(), melody: Melody(), onSave: onSave)
        }
    }

    func isMelodyAvailable() -> Bool {
        !melody.notes.isEmpty
    }

    func saveProperties() {
        _onSave(songProperties)
    }

    func binding(for property: HarmonicaSongProperty) -> Binding<String> {
        switch property {
            case .title:
                Binding(
                    get: { self.songProperties.title },
                    set: { self.songProperties.title = $0 }
                )
            case .artist:
                Binding(
                    get: { self.songProperties.artist },
                    set: {
                        guard self.songProperties.artist != $0 else { return }

                        self.songProperties.artist = $0
                    }
                )
            case .comments:
                Binding(
                    get: { self.songProperties.comments },
                    set: { self.songProperties.comments = $0 }
                )
        }
    }
}
