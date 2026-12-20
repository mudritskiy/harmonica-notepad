//
//  ServiceKeyboardProps.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftUI

struct ServiceKeyboardProps: Equatable {
    let cornerRadius: CGFloat
    let keySize: CGSize
    let font: FontToken
    let fontColor: Color
    let backgroundColor: Color
    let borderColor: Color

    let events: EventStream<ServiceKeyboardEvent>

    static func == (lhs: ServiceKeyboardProps, rhs: ServiceKeyboardProps) -> Bool {
        lhs.cornerRadius == rhs.cornerRadius &&
            lhs.keySize == rhs.keySize &&
            lhs.font == rhs.font &&
            lhs.fontColor == rhs.fontColor &&
            lhs.backgroundColor == rhs.backgroundColor &&
            lhs.borderColor == rhs.borderColor
    }
}
