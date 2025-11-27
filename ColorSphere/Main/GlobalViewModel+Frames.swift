//
//  GlobalViewModel+Frames.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/16/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import SwiftUI

extension GlobalViewModel {
    func convertGlobalPointToInstanceWindow(point: CGPoint, windowNumber: Int, normalizeToSwiftUI: Bool) -> CGPoint? {
        guard let instance = instances.first(where: { $0.window.windowNumber == windowNumber }) else { return nil }
        
//        instance.window.liveFrameInGlobal
        return nil
    }
}

extension GlobalViewModel {
    func handleLiveFramesChanged() {
        let minX = instances.lazy.map { $0.window.liveFrame.minX }.min()
        let minY = instances.lazy.map { $0.window.liveFrame.minY }.min()
        let maxX = instances.lazy.map { $0.window.liveFrame.maxX }.max()
        let maxY = instances.lazy.map { $0.window.liveFrame.maxY }.max()
        
        if let minX, let minY, let maxX, let maxY {
            let frame = NSRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
            
//            backingWindow.setFrame(frame, display: false)
            contentFrame = frame
            
            globalMetalModel.uniformsPtr.pointee.canvasSize = SIMD2(Float(frame.width), Float(frame.height))
            
            for index in instances.indices {
                let instance = instances[index]
                
                let viewportSize = contentFrame.size
                
                let centerX = Float(instance.window.circleFrameInGlobalAppKit.midX) / Float(viewportSize.width)
                let centerY = (Float(instance.window.circleFrameInGlobalAppKit.midY) / Float(viewportSize.height))
                let width = Float(instance.window.circleFrameInGlobalAppKit.width) / Float(viewportSize.width)
                let height = Float(instance.window.circleFrameInGlobalAppKit.height) / Float(viewportSize.height)
                
                globalMetalModel.circlesPtr[index].center = SIMD2(centerX, centerY)
                globalMetalModel.circlesPtr[index].size = SIMD2(width, height)
            }
        }
    }
}

extension CGRect {
    func normalizeToWindow() -> CGRect {
        var frame = self
        frame.origin.y = GlobalViewModel.shared.contentFrame.height - frame.maxY
        return frame
    }
}
