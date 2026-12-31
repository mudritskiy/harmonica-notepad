//
//  SongsListsDestinations.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 31.12.2026.
//

import SwiftUI

// MARK: - Route
enum SongsListsRoute: Hashable {
    case showList(SongsListId)
    case showSong(HarmonicaSong)

    static func == (lhs: SongsListsRoute, rhs: SongsListsRoute) -> Bool {
        switch (lhs, rhs) {
            case (.showList(let lhsId), .showList(let rhsId)):
                lhsId == rhsId
            case (.showSong(let lhsSong), .showSong(let rhsSong)):
                lhsSong == rhsSong
            default:
                false
        }
    }

    func hash(into hasher: inout Hasher) {
        switch self {
            case .showList(let songsListId):
                hasher.combine(songsListId)
            case .showSong(let song):
                hasher.combine(song)
        }
    }
}

// MARK: - Destination
struct SongsListsDestinations: ViewModifier {
    let songScreenAssembly: SongScreenAssembly
    let songsListsService: SongsListsService
    let router: SongsListsRouter

    func body(content: Content) -> some View {
        content
            .navigationDestination(for: SongsListsRoute.self) { route in
                switch route {
                    case .showList(let songsListId):
                        SongListDetailedView(
                            songsListId: songsListId,
                            router: router,
                            songsListsService: songsListsService
                        )
                    case .showSong(let song):
                        let viewModel = songScreenAssembly.makeViewModel(
                            song: song,
                            router: router
                        )
                        SongScreenView(viewModel: viewModel)
                }
            }
    }
}
