//
//  Preview.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 06.07.2025.
//

import MusicTheory
import SwiftData
import SwiftUI

struct Preview {
    // MARK: - Properties
    let container: ModelContainer

    // MARK: - Init
    init() {
        container = SwiftDataCoreServiceImpl(
            fileFactory: SwiftDataServiceFileFactoryImpl(),
            fileEncryptor: FileEncryptorImpl()
        ).previewContainer()
    }

    func populate(with examples: [any PersistentModel]) throws {
        examples.forEach { container.mainContext.insert($0) }
        try container.mainContext.save()
    }

    func sampleSong(
        hasArtist: Bool = true,
        hasComments: Bool = true,
        hasTags: Bool = true,
        hasNotes: Bool = true
    ) -> HarmonicaSong {
        let melody = sampleMelody(hasNotes: hasNotes)
        let comments = """
        Chord progression, Strong Lyrics, Solid song structure (chord and lyrics have to come together), \
        Ability to evoke reaction and emotion, and having that Special hook with certain musical interlude \
        that can embed itself in your listeners’ brains.
        """
        let song = HarmonicaSong(
            id: UUID(),
            title: "All You Need Is Love",
            artist: hasArtist ? "The Beatles" : .empty,
            comments: hasComments ? comments : .empty,
            melody: MelodyWrapper(melody)
        )
        return song
    }

    func sampleMelody(hasNotes: Bool = true) -> Melody {
        let layout = sampleLayout()
        let notes = sampleMelodyNotes(with: layout)
        let melody = Melody(
            key: layout.key,
            tempo: .default,
            notes: hasNotes ? notes : []
        )
        return melody
    }

    func sampleMelodyNotes(with layout: HarmonicaLayout? = nil) -> [MelodyNote] {
        let layout: HarmonicaLayout = layout ?? sampleLayout()
        let notes = layout.notes.prefix(15).map {
            MelodyNote(note: $0)
        }
        return notes
    }

    func sampleLayout(with key: Key = .default) -> HarmonicaLayout {
        HarmonicaLayout(key: key)
    }
}
