//
//  HarmonicaSongProperties.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

nonisolated protocol HarmonicaSongProperties {
    var title: String { get set }
    var artist: String { get set }
    var comments: String { get set }
}

extension HarmonicaSongProperties {
    func placeholder(for property: HarmonicaSongProperty) -> String {
        switch property {
            case .title: "Title"
            case .artist: "Artist"
            case .comments: "Comments"
        }
    }
}
