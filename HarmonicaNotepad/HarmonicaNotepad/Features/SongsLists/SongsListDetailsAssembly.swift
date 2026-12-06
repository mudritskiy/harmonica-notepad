//
//  SongsListDetailsAssembly.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftData

struct SongsListDetailsAssembly {
    // MARK: - Dependencies
    private let _dependencies: AppDependencies

    // MARK: - Init
    init(dependencies: AppDependencies) {
        _dependencies = dependencies
    }

    func makeViewModel(songsList: SongsList?) -> SongsListDetailsViewModel {
        SongsListDetailsViewModel(
            songsList: songsList,
            modelContext: _dependencies.modelContainer.mainContext,
            songsListsService: _dependencies.songsListsService
        )
    }
}
