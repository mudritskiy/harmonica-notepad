//
//  SongsListsSortOption.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

enum SongsListsSortOption: String, CaseIterable, Identifiable {
    case name = "Name"
    case count = "Song Count"
    case lastAdded = "Last Added"

    var id: Self { self }
}
