//
//  SongsListsTabDestinations.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 31.12.2026.
//

import SwiftUI

struct SongsListsTabDestinations: ViewModifier {
    let songScreenAssembly: SongScreenAssembly
    let songsListsService: SongsListsService
    let router: SongsListsRouter

    func body(content: Content) -> some View {
        content
            .modifier(SongScreenDestinations())
            .modifier(
                SongsListsDestinations(
                    songScreenAssembly: songScreenAssembly,
                    songsListsService: songsListsService,
                    router: router
                )
            )
    }
}
