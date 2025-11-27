//
//  MetalView.swift
//  ColorSphere
//  
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import AppKit
import MetalKit

class MetalView: NSView {
    
    // MARK: - Metal
    var device: MTLDevice
    var commandQueue: MTLCommandQueue
    var renderer: Renderer
    
    var mtkView = MTKView()
    var scene = Scene()
    var pointOfView: Node?
    var cameraAngle: Float = 0
    
    let frameSemaphore = DispatchSemaphore(value: Constants.maxInFlightFrameCount)
    
    init() {
        device = MTLCreateSystemDefaultDevice()
        commandQueue = device.makeCommandQueue()
        
        mtkView.device = device
        mtkView.sampleCount = 4
        mtkView.colorPixelFormat = .bgra8Unorm
        mtkView.depthStencilPixelFormat = .depth32Float
        mtkView.delegate = self
        
        
        self.renderer = renderer
        self.mtkView = mtkView
        self.scene = scene
        self.pointOfView = pointOfView
        self.cameraAngle = cameraAngle
    }
}

extension MetalView
