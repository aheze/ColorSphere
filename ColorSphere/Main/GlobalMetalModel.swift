//
//  GlobalMetalModel.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/13/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import MetalKit

class GlobalMetalModel {
    let device = MTLCreateSystemDefaultDevice()!

    var circlesBuffer: MTLBuffer
    var uniformsBuffer: MTLBuffer
    var circlesPtr: UnsafeMutablePointer<BackingCircle>
    var uniformsPtr: UnsafeMutablePointer<BackingUniforms>

    init() {
        let circlesBuffer = device.makeBuffer(length: MemoryLayout<BackingCircle>.stride * Constants.circlesCapacity, options: [])!
        let circlesPtr = circlesBuffer.contents().bindMemory(to: BackingCircle.self, capacity: Constants.circlesCapacity)
        self.circlesBuffer = circlesBuffer
        self.circlesPtr = circlesPtr

        // initialize to empty
        for i in 0 ..< Constants.circlesCapacity {
            circlesPtr[i] = BackingCircle()
        }

        let uniformsBuffer = device.makeBuffer(length: MemoryLayout<BackingUniforms>.size, options: [])!
        let uniformsPtr = uniformsBuffer.contents().bindMemory(to: BackingUniforms.self, capacity: 1)
        uniformsPtr.pointee = BackingUniforms(time: 0, circleCount: UInt32(0), canvasSize: SIMD2(0, 0))

        self.uniformsBuffer = uniformsBuffer
        self.uniformsPtr = uniformsPtr
    }
}
