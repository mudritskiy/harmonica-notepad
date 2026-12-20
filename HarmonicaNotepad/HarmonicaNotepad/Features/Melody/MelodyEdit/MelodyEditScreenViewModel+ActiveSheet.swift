//
//  MelodyEditScreenViewModel+ActiveSheet.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

extension MelodyEditScreenViewModel {
    enum ActiveSheet: Identifiable {
        case tempo
        case key
        case layout

        var id: Int { hashValue }
    }
}
