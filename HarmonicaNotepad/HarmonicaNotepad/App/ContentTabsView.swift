//
//  ContentTabsView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 11.07.2024.
//

import SwiftData
import SwiftUI

struct ContentTabsView: View {
    // MARK: - Properties
    @Bindable private var _viewModel: ContentTabsViewModel
    @Environment(AppNavigationModel.self) private var _appNavigation

    private let _allTabs: [ContentTab] = [.songs, .lists, .favorites, .search]

    // MARK: - Init
    init(
        viewModel: ContentTabsViewModel
    ) {
        _viewModel = viewModel
    }

    var body: some View {
        @Bindable var appNavigation = _appNavigation

        TabView(selection: $appNavigation.selectedTab) {
            ForEach(_allTabs, id: \.self) { tab in
                Tab(
                    tab.title,
                    systemImage: tab.imageName(selectedTab: appNavigation.selectedTab),
                    value: tab
                ) {
                    _tabContentView(tab: tab, appNavigation: appNavigation)
                }
            }
        }
        .fontDesign(.rounded)
        .environment(\.currentTab, $appNavigation.selectedTab)
        .modelContainer(_viewModel.container)
        .onOpenURL(perform: _openIncomingBackupFile)
    }

    // MARK: - Private
    @ViewBuilder
    private func _tabContentView(tab: ContentTab, appNavigation: AppNavigationModel) -> some View {
        switch tab {
            case .songs: _songsTabView(router: appNavigation.mainRouter)
            case .lists: _listsTabView(router: appNavigation.songsLists)
            case .favorites: _favoritesTabView(router: appNavigation.favoriteRouter)
            case .search: _searchTabView(router: appNavigation.searchList)
        }
    }

    private func _songsTabView(router: MainRouter) -> some View {
        @Bindable var router = router
        return NavigationStack(path: $router.path) {
            SongListView(viewModel: _viewModel.songListViewModel)
                .navigationDestination(for: SongListRoute.self, destination: _songListDestinationView)
                .modifier(SongScreenDestinations())
        }
        .environment(router)
        .environment(\.currentRouter, router)
    }

    private func _listsTabView(router: SongsListsRouter) -> some View {
        @Bindable var router = router
        return NavigationStack(path: $router.path) {
            SongsListsView(songsListDetailsAssembly: _viewModel.songsListDetailsAssembly)
        }
        .environment(router)
    }

    private func _favoritesTabView(router: FavoritesRouter) -> some View {
        @Bindable var router = router
        return NavigationStack(path: $router.path) {
            NoteView()
        }
        .environment(router)
    }

    private func _searchTabView(router: SearchListRouter) -> some View {
        @Bindable var router = router
        return NavigationStack(path: $router.path) {
            SearchListView()
                .modifier(SearchTabDestinations(songScreenAssembly: _viewModel.songScreenAssembly))
        }
        .environment(\.currentRouter, router)
    }

    @ViewBuilder
    private func _songListDestinationView(route: SongListRoute) -> some View {
        switch route {
            case .showSong(let song):
                SongScreenView(viewModel: _viewModel.songScreenAssembly.makeViewModel(song: song))
            case .settings:
                SettingsView()
            case .backupRestore:
                BackupRestoreView(viewModel: _viewModel.backupRestoreAssembly.makeViewModel())
        }
    }

    private func _openIncomingBackupFile(_ fileURL: URL) {
        guard fileURL.isFileURL else { return }

        _appNavigation.incomingBackupFileURL = fileURL
        _appNavigation.selectedTab = .songs
        _appNavigation.mainRouter.popToRoot()
        _appNavigation.mainRouter.navigate(to: SongListRoute.settings)
        _appNavigation.mainRouter.navigate(to: SongListRoute.backupRestore)
    }
}
