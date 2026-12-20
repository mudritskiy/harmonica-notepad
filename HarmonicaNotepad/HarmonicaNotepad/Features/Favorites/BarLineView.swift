//
//  BarLineView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftUI

struct BarLineView: View {
    var body: some View {
        Rectangle()
            .frame(width: 2, height: 50)
            .foregroundColor(.black)
            .offset(x: 80)
    }
}
