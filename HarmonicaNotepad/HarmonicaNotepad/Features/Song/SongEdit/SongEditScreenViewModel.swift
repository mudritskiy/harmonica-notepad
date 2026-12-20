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
    init(song: HarmonicaSong?, onSave: @escaping (HarmonicaSongProperties) -> Void) {
        _onSave = onSave
        if let song {
            songProperties = SongEditableProperties(with: song)
            songId = song.id
            melody = song.melody.value
        } else {
            songProperties = SongEditableProperties()
            songId = UUID()
            melody = Melody()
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
