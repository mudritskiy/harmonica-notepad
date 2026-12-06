//
//  SongScreenAssembly.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftData

struct SongScreenAssembly {
    // MARK: - Dependencies
    private let _dependencies: AppDependencies

    // MARK: - Init
    init(dependencies: AppDependencies) {
        _dependencies = dependencies
    }

    func makeViewModel(song: HarmonicaSong?, router: any AppRouter) -> SongScreenViewModel {
        SongScreenViewModel(
            song: song,
            modelContext: _dependencies.modelContainer.mainContext,
            playerService: _dependencies.playerService,
            melodyService: _dependencies.melodyService,
            listsService: _dependencies.songsListsService,
            melodyEditScreenAssembly: MelodyEditScreenAssembly(dependencies: _dependencies),
            songEditScreenAssembly: SongEditScreenAssembly(),
            router: router
        )
    }
}
