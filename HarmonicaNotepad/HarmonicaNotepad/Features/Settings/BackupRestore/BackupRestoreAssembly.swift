//
//  BackupRestoreAssembly.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftData

struct BackupRestoreAssembly {
    // MARK: - Dependencies
    private let _dependencies: AppDependencies

    // MARK: - Init
    init(dependencies: AppDependencies) {
        _dependencies = dependencies
    }

    func makeViewModel() -> BackupRestoreViewModel {
        BackupRestoreViewModel(
            backupService: _dependencies.backupService,
            modelContext: _dependencies.modelContainer.mainContext,
            appNavigation: _dependencies.appNavigation
        )
    }
}
