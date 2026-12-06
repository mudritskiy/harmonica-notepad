//
//  SongEditScreenAssembly.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

struct SongEditScreenAssembly {
    func makeViewModel(
        song: HarmonicaSong,
        onSave: @escaping (HarmonicaSongProperties) -> Void
    ) -> SongEditScreenViewModel {
        SongEditScreenViewModel(song: song, onSave: onSave)
    }
}
