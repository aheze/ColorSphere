//
//  BackingContentView.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/12/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import SwiftUI

struct BackingContentView: View {
    @ObservedObject var globalViewModel: GlobalViewModel

    @ObservedObject var backingMetalViewModel: BackingMetalViewModel

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .topLeading) {
                Color.clear
                    .overlay {
                        BackingMetalViewRepresentable(backingMetalViewModel: backingMetalViewModel)
                    }
                    .frame(width: globalViewModel.contentFrame.width, height: globalViewModel.contentFrame.height)
                    .padding(.top, globalViewModel.screenFrame.height - globalViewModel.contentFrame.maxY)
                    .padding(.leading, globalViewModel.contentFrame.minX)
            }
    }
}
