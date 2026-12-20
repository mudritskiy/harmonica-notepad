//
//  SongEditScreenAssembly.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

struct SongEditScreenAssembly {
    func makeViewModel(
        songId: SongId,
        properties: HarmonicaSongProperties,
        melody: Melody,
        onSave: @escaping (HarmonicaSongProperties) -> Void
    ) -> SongEditScreenViewModel {
        SongEditScreenViewModel(songId: songId, properties: properties, melody: melody, onSave: onSave)
    }
}
