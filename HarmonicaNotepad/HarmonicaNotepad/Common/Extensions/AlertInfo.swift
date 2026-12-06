//
//  AlertInfo.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

struct AlertInfo {
    var title: String
    var message: String?
    var buttons: [AlertButton]
}

extension AlertInfo {
    static let empty = AlertInfo(title: .empty, message: nil, buttons: [])
}
