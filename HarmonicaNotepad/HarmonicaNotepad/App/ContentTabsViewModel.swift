//
//  ContentTabsViewModel.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 11.07.2024.
//

import SwiftData
import SwiftUI

@Observable
final class ContentTabsViewModel {
    // MARK: - Properties
    let songListViewModel: SongListViewModel
    let container: ModelContainer
    let songScreenAssembly: SongScreenAssembly
    let backupRestoreAssembly: BackupRestoreAssembly
    let songsListDetailsAssembly: SongsListDetailsAssembly

    // MARK: - Init
    init(dependencies: AppDependencies) {
        container = dependencies.modelContainer
        songListViewModel = SongListAssembly(dependencies: dependencies).makeViewModel()
        songScreenAssembly = SongScreenAssembly(dependencies: dependencies)
        backupRestoreAssembly = BackupRestoreAssembly(dependencies: dependencies)
        songsListDetailsAssembly = SongsListDetailsAssembly(dependencies: dependencies)
    }
}
