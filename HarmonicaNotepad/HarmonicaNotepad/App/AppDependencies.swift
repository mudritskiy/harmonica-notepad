//
//  AppDependencies.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftData

struct AppDependencies {
    let modelContainer: ModelContainer
    let playerService: PlayerService
    let melodyService: MelodyService
    let songsListsService: SongsListsService
    let backupService: BackupService
    let appNavigation: AppNavigationModel
    let layoutConfiguration: HarmonicaLayoutConfiguration

    /// Dependencies for the running app.
    ///
    /// SwiftData uses the persistent on-disk store, so songs and lists survive relaunches.
    static var live: AppDependencies {
        let swiftDataCoreService = SwiftDataCoreServiceImpl(
            fileFactory: SwiftDataServiceFileFactoryImpl(),
            fileEncryptor: FileEncryptorImpl()
        )
        return AppDependencies(
            modelContainer: swiftDataCoreService.container(),
            playerService: PlayerServiceImpl(),
            melodyService: MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl()),
            songsListsService: SongsListsServiceImpl(),
            backupService: BackupServiceImpl(),
            appNavigation: AppNavigationModel(),
            layoutConfiguration: HarmonicaLayoutConfiguration()
        )
    }

    /// Dependencies for SwiftUI previews and tests.
    ///
    /// Same services as ``live``, but SwiftData uses an empty in-memory store
    /// that is discarded when the process ends, so the user's data is never touched.
    static var inMemory: AppDependencies {
        let swiftDataCoreService = SwiftDataCoreServiceImpl(
            fileFactory: SwiftDataServiceFileFactoryImpl(),
            fileEncryptor: FileEncryptorImpl()
        )
        return AppDependencies(
            modelContainer: swiftDataCoreService.previewContainer(),
            playerService: PlayerServiceImpl(),
            melodyService: MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl()),
            songsListsService: SongsListsServiceImpl(),
            backupService: BackupServiceImpl(),
            appNavigation: AppNavigationModel(),
            layoutConfiguration: HarmonicaLayoutConfiguration()
        )
    }
}
