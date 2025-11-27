//
//  SelectionFlashModifier.swift
//  ColorSphere
//  
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//


import Combine
import SwiftUI

struct SelectionFlashModifier: ViewModifier {
    var shouldFlash: Bool
    var flashCursorNow: PassthroughSubject<Void, Never>

    @State var selectionFlashOn = false
    @State var animationID = UUID()

    let fadeInDuration = CGFloat(0.12)
    let holdDuration = CGFloat(0.45)
    let fadeOutDuration = CGFloat(0.28)
    let spaceDuration = CGFloat(0.65)

    func body(content: Content) -> some View {
        content
            .environment(\.flashSelection, selectionFlashOn)
            .onAppear {
                if shouldFlash {
                    animateCursorFlash()
                }
            }
            .onChange(of: shouldFlash) { newValue in
                if newValue {
                    animateCursorFlash()
                } else {
                    self.animationID = UUID()
                    selectionFlashOn = false
                }
            }
            .onReceive(flashCursorNow) {
                if shouldFlash {
                    animateCursorFlash()
                }
            }
    }

    func animateCursorFlash() {
        let currentID = UUID()
        animationID = currentID

        withAnimation(.linear(duration: fadeInDuration)) {
            selectionFlashOn = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + fadeInDuration + holdDuration) {
            if self.animationID == currentID {
                withAnimation(.linear(duration: fadeOutDuration)) {
                    selectionFlashOn = false
                }
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + fadeInDuration + holdDuration + fadeOutDuration + spaceDuration) {
            if self.animationID == currentID {
                animateCursorFlash()
            }
        }
    }
}
