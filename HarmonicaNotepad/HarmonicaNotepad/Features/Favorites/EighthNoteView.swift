//
//  EighthNoteView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftUI

struct EighthNoteView: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                Ellipse()
                    .rotation(.degrees(-20))
                    .frame(width: 16, height: 10)
                    .foregroundColor(.black)
                    .position(x: geometry.size.width / 2 - 10, y: geometry.size.height / 2)

                Rectangle()
                    .frame(width: 1.5, height: 30)
                    .foregroundColor(.black)
                    .position(x: geometry.size.width / 2 - 2, y: geometry.size.height / 2 - 5)

                Path { path in
                    let startPoint = CGPoint(x: geometry.size.width / 2 - 2, y: geometry.size.height / 2 - 20)
                    path.move(to: startPoint)
                    path.addQuadCurve(
                        to: CGPoint(x: startPoint.x + 10, y: startPoint.y + 6),
                        control: CGPoint(x: startPoint.x + 8, y: startPoint.y - 2)
                    )
                }
                .stroke(Color.black, lineWidth: 1.5)
            }
        }
        .frame(width: 40, height: 50)
        .offset(y: 9)
    }
}
