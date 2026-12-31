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
    let appNavigation: AppNavigationModel
    let songScreenAssembly: SongScreenAssembly
    let backupRestoreAssembly: BackupRestoreAssembly
    let songsListDetailsAssembly: SongsListDetailsAssembly
    let songsListsService: SongsListsService

    // MARK: - Init
    init(dependencies: AppDependencies) {
        container = dependencies.modelContainer
        appNavigation = dependencies.appNavigation
        songListViewModel = SongListAssembly(dependencies: dependencies).makeViewModel()
        songScreenAssembly = SongScreenAssembly(dependencies: dependencies)
        backupRestoreAssembly = BackupRestoreAssembly(dependencies: dependencies)
        songsListDetailsAssembly = SongsListDetailsAssembly(dependencies: dependencies)
        songsListsService = dependencies.songsListsService
    }
}
