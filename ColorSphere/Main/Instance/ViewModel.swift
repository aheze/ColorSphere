//
//  ViewModel.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//
import Combine
import simd
import SwiftUI

class ViewModel: ObservableObject {
    weak var window: InstanceWindow!
    var windowNumber: Int
    
    @Published var interfaceShown = true

    // MARK: - Frames

    // frames here are in SwiftUI coordinate system
    // relative to the instance window
    var circleFrameSwiftUI: CGRect?
    var textFrameSwiftUI: CGRect?

    var circleFrameAppKit: CGRect? {
        guard let circleFrameSwiftUI else { return nil }
        return window.swiftUIToAppKit(rect: circleFrameSwiftUI)
    }

    var textFrameAppKit: CGRect? {
        guard let textFrameSwiftUI else { return nil }
        return window.swiftUIToAppKit(rect: textFrameSwiftUI)
    }

    @Published var rgbDouble: RGBDouble?

    // MARK: Text

    @Published var textBarIsActive = false
    var textBarBecomeFirstResponder = PassthroughSubject<Bool, Never>()

    var pressedTextBar = PassthroughSubject<CGPoint, Never>()

    // return true if handled
    var keyDown: ((NSEvent) -> Bool)?

    // MARK: - Combine

    var cancellables = Set<AnyCancellable>()

    init(windowNumber: Int) {
        self.windowNumber = windowNumber

        $rgbDouble.sink { [weak self] rgbDouble in
            guard let self else { return }

            if let index = GlobalViewModel.shared.instances.firstIndex(where: { $0.window.windowNumber == windowNumber }) {
                if let rgbDouble {
                    let simd = SIMD4<Float>(
                        Float(rgbDouble.r),
                        Float(rgbDouble.g),
                        Float(rgbDouble.b),
                        1
                    )
                    GlobalViewModel.shared.globalMetalModel.circlesPtr[index].color = simd

                } else {
                    GlobalViewModel.shared.globalMetalModel.circlesPtr[index].color = SIMD4(0)
                }
            }
        }
        .store(in: &cancellables)
    }
}
