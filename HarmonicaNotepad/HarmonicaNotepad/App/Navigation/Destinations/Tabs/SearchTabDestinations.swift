//
//  SearchTabDestinations.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 04.04.2026.
//

import SwiftUI

struct SearchTabDestinations: ViewModifier {
    let songScreenAssembly: SongScreenAssembly
    let router: SearchListRouter

    func body(content: Content) -> some View {
        content
            .modifier(SongScreenDestinations())
            .modifier(SearchListDestinations(songScreenAssembly: songScreenAssembly, router: router))
    }
}
