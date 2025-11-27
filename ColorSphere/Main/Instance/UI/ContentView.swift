//
//  ContentView.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var globalViewModel: GlobalViewModel
    @ObservedObject var model: ViewModel
    @ObservedObject var metalViewModel: MetalViewModel

    @State var windowFrame: CGRect?

    var body: some View {
        let merge = globalViewModel.merges.first(where: { $0.contains(windowNumber: model.windowNumber) })
        let isMerging = merge != nil

        VStack(spacing: Constants.instanceSpacing) {
            ToolbarView()
                .scaleEffect(isMerging ? 0.96 : 1)
                .opacity(isMerging ? 0 : 1)
                .animation(.spring(response: 0.06, dampingFraction: 1, blendDuration: 1), value: isMerging)
                .scaleEffect(model.interfaceShown ? 1 : 0.5)
                .rotation3DEffect(.degrees(model.interfaceShown ? 0 : 15), axis: (1, 0, 0), anchor: .bottom, perspective: 2.0)
                .animation(.spring(response: 0.4, dampingFraction: 0.6, blendDuration: 1).delay(0.32), value: model.interfaceShown)
                .opacity(model.interfaceShown ? 1 : 0)
                .animation(.spring(response: 0.8, dampingFraction: 1.0, blendDuration: 1).delay(0.32), value: model.interfaceShown)
                .sizeReader { size in
                    globalViewModel.toolbarSize = size
                }
//                .opacity(0)

            CircleView()
                .frameReader { frame in
                    model.circleFrameSwiftUI = frame

                    // update the shaders
                    GlobalViewModel.shared.liveFramesChanged.send()
                }
                .aspectRatio(1, contentMode: .fit)
        }
        .padding(Constants.instanceEdgePadding)
        .environmentObject(globalViewModel)
        .environmentObject(model)
        .environmentObject(metalViewModel)
        .environment(\.windowFrame, windowFrame)
        .frameReader { frame in
            windowFrame = frame
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                model.textBarBecomeFirstResponder.send(true)
            }
        }
    }
}
