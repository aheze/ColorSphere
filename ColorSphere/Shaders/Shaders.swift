//
//  Shaders.swift.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/14/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Foundation
import simd

func calculateSphereColor(at point: CGPoint, uniforms: Uniforms) -> SIMD3<Double> {
    let st = SIMD2<Float>(Float(point.x), Float(point.y))
    let center = SIMD2<Float>(0.5, 0.5)
    let radius: Float = 0.5
    
    let toCenter = st - center
    let dist = length(toCenter)
    
    // Calculate 3D sphere coordinates
    let x = toCenter.x / radius
    let y = toCenter.y / radius
    let z = sqrt(1.0 - x * x - y * y)
    
    // Rotate around x-axis
    let cosX = cos(uniforms.uRotationX)
    let sinX = sin(uniforms.uRotationX)
    let newY = y * cosX - z * sinX
    let newZ = y * sinX + z * cosX
    
    // Rotate around y-axis
    let cosY = cos(uniforms.uRotationY)
    let sinY = sin(uniforms.uRotationY)
    let finalX = x * cosY + newZ * sinY
    let finalZ = -x * sinY + newZ * cosY
    
    // Calculate color parameters
    let h = (atan2(finalX, finalZ) + .pi) / (2.0 * .pi)
    let s = length(SIMD2<Float>(finalX, finalZ))
    let l = (newY + 1.0) * 0.5

    let hsl = SIMD3<Double>(Double(h), Double(s), Double(l))
    var rgb = NewColors.okhslToSRGB(hsl)
    rgb = NewColors.srgbTransferFunction(rgb)
    
    return rgb
}
