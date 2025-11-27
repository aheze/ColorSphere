//
//  MetalView+HitTest.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Foundation
import MetalKit

extension MetalViewController {
    func hitTest(point: CGPoint) -> RGBDouble? {
        let normalizedPoint = CGPoint(
            x: point.x / view.bounds.width,
            y: point.y / view.bounds.height
        )

        let uniforms = Uniforms(
            uRotationX: -Float(metalViewModel.angle.y),
            uRotationY: Float(metalViewModel.angle.x)
        )

        let simd = calculateSphereColor(at: normalizedPoint, uniforms: uniforms)

        return RGBDouble(r: simd.x, g: simd.y, b: simd.z)
    }

    func hitTestCenter() -> RGBDouble? {
        let point = CGPoint(x: view.bounds.width / 2, y: view.bounds.height / 2)
        return hitTest(point: point)
    }
}
