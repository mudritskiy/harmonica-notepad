//
//  MelodyEditScreenAssembly.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import UIKit

struct MelodyEditScreenAssembly {
    // MARK: - Dependencies
    private let _dependencies: AppDependencies

    // MARK: - Init
    init(dependencies: AppDependencies) {
        _dependencies = dependencies
    }

    func makeViewModel(melody: Melody, onApply: @escaping (Melody) -> Void) -> MelodyEditScreenViewModel {
        MelodyEditScreenViewModel(
            melody: melody,
            onApply: onApply,
            playerService: _dependencies.playerService,
            melodyService: _dependencies.melodyService,
            pasteboard: .general,
            configuration: _dependencies.layoutConfiguration
        )
    }
}
