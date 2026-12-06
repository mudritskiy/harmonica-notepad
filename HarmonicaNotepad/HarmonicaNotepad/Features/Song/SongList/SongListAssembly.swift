//
//  SongListAssembly.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftData

struct SongListAssembly {
    // MARK: - Dependencies
    private let _dependencies: AppDependencies

    // MARK: - Init
    init(dependencies: AppDependencies) {
        _dependencies = dependencies
    }

    func makeViewModel() -> SongListViewModel {
        SongListViewModel(modelContext: _dependencies.modelContainer.mainContext)
    }
}
