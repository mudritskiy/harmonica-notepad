//
//  SongListViewModel.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftData
import SwiftUI

@Observable
final class SongListViewModel {
    // MARK: - Dependencies
    private let _modelContext: ModelContext

    // MARK: - Properties
    var songs: [HarmonicaSong] = []

    // MARK: - Init
    init(modelContext: ModelContext) {
        _modelContext = modelContext
    }

    func fetchSongs() {
        let descriptor = _songDescriptor()
        guard let fetchedSongs = try? _modelContext.fetch(descriptor) else { return }

        songs = fetchedSongs
    }

    func delete(at offsets: IndexSet) {
        guard let offset = offsets.first else { return }

        let song = songs.remove(at: offset)
        _modelContext.delete(song)
        try? _modelContext.save()
    }

    // MARK: - Private
    private func _songDescriptor() -> FetchDescriptor<HarmonicaSong> {
        FetchDescriptor<HarmonicaSong>()
    }
}
