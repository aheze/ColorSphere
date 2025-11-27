//
//  Float++.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Foundation
import simd

extension SIMD4<Float> {
    init(_ v: SIMD3<Float>, _ w: Float) {
        self.init(x: v.x, y: v.y, z: v.z, w: w)
    }

    // RGB color from HSV color (all parameters in range [0, 1])
    init(hue: Float, saturation: Float, brightness: Float) {
        let c = brightness * saturation
        let x = c * (1 - fabsf(fmodf(hue * 6, 2) - 1))
        let m = brightness - saturation

        var r: Float = 0
        var g: Float = 0
        var b: Float = 0
        switch hue {
        case _ where hue < 0.16667:
            r = c; g = x; b = 0
        case _ where hue < 0.33333:
            r = x; g = c; b = 0
        case _ where hue < 0.5:
            r = 0; g = c; b = x
        case _ where hue < 0.66667:
            r = 0; g = x; b = c
        case _ where hue < 0.83333:
            r = x; g = 0; b = c
        case _ where hue <= 1.0:
            r = c; g = 0; b = x
        default:
            break
        }

        r += m; g += m; b += m
        self.init(x: r, y: g, z: b, w: 0.5)
    }

    var xyz: SIMD3<Float> {
        return SIMD3(x, y, z)
    }
}

extension float4x4 {
    static func rotation(xAngle: Float, yAngle: Float) -> float4x4 {
        let rotationX = float4x4(rotationAroundAxis: SIMD3<Float>(0, 1, 0), by: xAngle)
        let rotationY = float4x4(rotationAroundAxis: SIMD3<Float>(1, 0, 0), by: yAngle)
        return rotationY * rotationX
    }

    init(rotationAroundAxis axis: SIMD3<Float>, by angle: Float) {
        let unitAxis = normalize(axis)
        let ct = cosf(angle)
        let st = sinf(angle)
        let ci = 1 - ct
        let x = unitAxis.x, y = unitAxis.y, z = unitAxis.z
        self.init(columns: (
            SIMD4(ct + x * x * ci, y * x * ci + z * st, z * x * ci - y * st, 0),
            SIMD4(x * y * ci - z * st, ct + y * y * ci, z * y * ci + x * st, 0),
            SIMD4(x * z * ci + y * st, y * z * ci - x * st, ct + z * z * ci, 0),
            SIMD4(0, 0, 0, 1))
        )
    }

    init(translationBy v: SIMD3<Float>) {
        self.init(columns: (
            SIMD4(1, 0, 0, 0),
            SIMD4(0, 1, 0, 0),
            SIMD4(0, 0, 1, 0),
            SIMD4(v.x, v.y, v.z, 1))
        )
    }

    init(perspectiveProjectionRHFovY fovy: Float, aspectRatio: Float, nearZ: Float, farZ: Float) {
        let ys = 1 / tanf(fovy * 0.5)
        let xs = ys / aspectRatio
        let zs = farZ / (nearZ - farZ)
        self.init(columns: (
            SIMD4(xs, 0, 0, 0),
            SIMD4(0, ys, 0, 0),
            SIMD4(0, 0, zs, -1),
            SIMD4(0, 0, zs * nearZ, 0))
        )
    }
}
