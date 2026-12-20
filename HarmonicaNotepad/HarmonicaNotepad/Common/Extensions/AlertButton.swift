//
//  AlertButton.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftUI

struct AlertButton {
    // MARK: - Properties
    var title: String
    var role: ButtonRole?
    var action: Action

    // MARK: - Init
    init(
        _ title: String,
        role: ButtonRole? = nil,
        action: @escaping Action = {}
    ) {
        self.title = title
        self.role = role
        self.action = action
    }
}
