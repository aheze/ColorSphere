//
//  CircleView.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import SwiftUI

struct CircleView: View {
    @Environment(\.windowFrame) var windowFrame

    @EnvironmentObject var globalViewModel: GlobalViewModel
    @EnvironmentObject var model: ViewModel
    @EnvironmentObject var metalViewModel: MetalViewModel

    @StateObject var circleGestureViewModel = CircleGestureViewModel()

    @State var circleLength = CGFloat(0)

    var body: some View {
        let shouldHighlight: Bool = {
            if let potentialMerge = globalViewModel.potentialMerge {
                if potentialMerge.sourceWindowNumber == model.windowNumber {
                    return true
                }

                if potentialMerge.targetWindowNumber == model.windowNumber {
                    return true
                }
            }

            return false
        }()

        let merge = globalViewModel.merges.first(where: { $0.contains(windowNumber: model.windowNumber) })
        let isMerging = merge != nil
        let mergingTargetPoint: CGPoint? = {
            guard let merge else { return nil }
            guard let mergeFinalCenterGlobalAppKit = merge.mergeFinalCenterGlobalAppKit else { return nil }
            guard let circleFrameAppKit = model.circleFrameAppKit else { return nil }
            let mergeFinalCenterInstanceAppKit = model.window.globalToInstanceAppKit(point: mergeFinalCenterGlobalAppKit)
            let mergeFinalCenterCircleAppKit = mergeFinalCenterInstanceAppKit - circleFrameAppKit.origin
            let mergeFinalCenterCircleSwiftUI = CGPoint(x: mergeFinalCenterCircleAppKit.x, y: circleFrameAppKit.height - mergeFinalCenterCircleAppKit.y)
            return mergeFinalCenterCircleSwiftUI
        }()

//        let offset: CGSize = {
//            guard let mergingTargetPoint else { return .zero }
//            guard let circleFrameAppKit = model.circleFrameAppKit else { return .zero }
//
//            let currentCenterSwiftUI = CGPoint(x: circleFrameAppKit.width / 2, y: circleFrameAppKit.height / 2)
//            let offset = CGSize(width: mergingTargetPoint.x - currentCenterSwiftUI.x, height: mergingTargetPoint.y - currentCenterSwiftUI.y)
//            return offset
//        }()

        Color.clear
            .overlay {
                MetalViewRepresentable(metalViewModel: metalViewModel)
                    .padding(-circleLength * 0.01)
                    .opacity(isMerging ? 0 : 1)
                    .animation(.spring(response: 0.2, dampingFraction: 1, blendDuration: 1), value: isMerging)
                    .scaleEffect(model.interfaceShown ? 1 : 2.5)
                    .animation(.spring(response: 0.5, dampingFraction: 1, blendDuration: 1), value: model.interfaceShown)
            }
            .opacity(model.interfaceShown ? 1 : 0)
            .animation(.spring(response: 0.4, dampingFraction: 1, blendDuration: 1), value: model.interfaceShown)
            .clipShape(Circle())

            // remove shadow when highlighting
            .shadow(color: Color.black.opacity(shouldHighlight ? 0 : 0.25), radius: 8, x: 0, y: 8)
            .animation(.spring(response: 0.3, dampingFraction: 1, blendDuration: 1), value: shouldHighlight)
            .overlay {
                Button {} label: {
                    Color.clear
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
            }
            .overlay {
                CircleGestureViewRepresentable(circleGestureViewModel: circleGestureViewModel)
                    .padding(3)
            }
//            .offset(offset)
//            .animation(.easeOut(duration: 0.7), value: offset)
            .sizeReader { size in
                circleLength = size.width
            }
            .onReceive(circleGestureViewModel.tappedAtPoint) { point in
                model.textBarIsActive = false
                model.textBarBecomeFirstResponder.send(true)

                if
                    let rgbDoubleAtPoint = metalViewModel.rgbDoubleAtPoint,
                    let rgbDouble = rgbDoubleAtPoint(point)
                {
                    model.rgbDouble = rgbDouble
                }
            }
            .onChange(of: circleGestureViewModel.offset) { [oldValue = circleGestureViewModel.offset] newValue in
                let difference = newValue - oldValue
                let unit = CGFloat.pi / CGFloat(circleLength)
                let x = difference.x * unit
                let y = difference.y * unit

                metalViewModel.angle = metalViewModel.angle + CGPoint(x: x, y: y)

                if
                    let rgbDoubleAtCenter = metalViewModel.rgbDoubleAtCenter,
                    let rgbDouble = rgbDoubleAtCenter()
                {
                    model.rgbDouble = rgbDouble
                }
            }
            .onReceive(metalViewModel.initializedWithRGBDouble) { rgbDouble in
                model.rgbDouble = rgbDouble
            }
    }
}
