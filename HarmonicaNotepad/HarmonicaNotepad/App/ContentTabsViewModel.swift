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
    // MARK: - Dependencies
    private let _swiftDataCoreService: SwiftDataCoreService

    // MARK: - Properties
    let songListViewModel: SongListViewModel
    let container: ModelContainer

    // MARK: - Init
    init(
        swiftDataCoreService: SwiftDataCoreService = SwiftDataCoreServiceImpl.shared
    ) {
        songListViewModel = SongListViewModel()
        _swiftDataCoreService = swiftDataCoreService
        container = swiftDataCoreService.container()
    }
}
