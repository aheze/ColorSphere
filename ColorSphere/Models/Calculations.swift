//
//  Calculations.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/16/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Foundation
import simd

enum Calculations {}

extension Calculations {
    static func calculateGreatCircleMidpoint(lat1: Double, lat2: Double, long1: Double, long2: Double) -> (midLat: Double, midLong: Double) {
        // Convert latitude and longitude to Cartesian coordinates
        let x1 = SIMD3<Double>(
            cos(lat1) * cos(long1),
            cos(lat1) * sin(long1),
            sin(lat1)
        )
        
        let x2 = SIMD3<Double>(
            cos(lat2) * cos(long2),
            cos(lat2) * sin(long2),
            sin(lat2)
        )
        
        // Calculate the midpoint in Cartesian coordinates
        let midPoint = simd_normalize(x1 + x2)
        
        // Convert the midpoint back to latitude and longitude
        let midLat = atan2(midPoint.z, sqrt(midPoint.x * midPoint.x + midPoint.y * midPoint.y))
        let midLong = atan2(midPoint.y, midPoint.x)
        
        return (midLat, midLong)
    }
}
