//
//  Structs.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Foundation
import simd

// MARK: - Backing

struct BackingCircle {
    var center: SIMD2<Float> = SIMD2(0)
    var size: SIMD2<Float> = SIMD2(0)
    var color: SIMD4<Float> = SIMD4(0)
    var uRotationX: Float = .init(0)
    var uRotationY: Float = .init(0)
    var mergePotentialProgress: Float = .init(0)
    var mergeActiveProgress: Float = .init(0)
    var timeAtMergeActiveStart: Float = .init(0)
    var isMergeSource: Bool = false
    var mergeFinalCenter: SIMD2<Float> = SIMD2(0)
    var mergeFinalSize: SIMD2<Float> = SIMD2(0)
}

struct BackingUniforms {
    var time: Float
    var circleCount: UInt32
    var canvasSize: SIMD2<Float>
}

// MARK: - Sphere

struct InstanceConstants {
    var modelViewProjectionMatrix: float4x4
    var normalMatrix: float4x4
    var color: SIMD4<Float>
}

struct Uniforms {
    var uRotationX: Float
    var uRotationY: Float
}
