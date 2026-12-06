//
//  SongEditScreenAssembly.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftData

struct SongEditScreenAssembly {
    // MARK: - Dependencies
    private let _dependencies: AppDependencies

    // MARK: - Init
    init(dependencies: AppDependencies) {
        _dependencies = dependencies
    }

    func makeViewModel(song: HarmonicaSong) -> SongEditScreenViewModel {
        SongEditScreenViewModel(song: song, modelContext: _dependencies.modelContainer.mainContext)
    }
}
