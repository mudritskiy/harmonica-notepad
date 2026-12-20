//
//  NoteView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 25.05.2025.
//

import SwiftUI

struct NoteView: View {
    var body: some View {
        VStack(spacing: 4) {
            Text("4")
                .font(.caption)
                .fontWeight(.bold)
                .padding(6)
                .background(Circle().fill(Color.white).shadow(radius: 2))
                .overlay(Circle().stroke(Color.black, lineWidth: 1))

            ZStack {
                NoteStaffView()
                EighthNoteView()
                BarLineView()
            }
        }
    }
}
