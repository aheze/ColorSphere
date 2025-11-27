//
//  NewColors.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Foundation

struct NewColors {
    static let PI = Double.pi
    
    static func linearSRGBToOKLab(_ c: SIMD3<Double>) -> SIMD3<Double> {
        let l = 0.4122214708 * c.x + 0.5363325363 * c.y + 0.0514459929 * c.z
        let m = 0.2119034982 * c.x + 0.6806995451 * c.y + 0.1073969566 * c.z
        let s = 0.0883024619 * c.x + 0.2817188376 * c.y + 0.6299787005 * c.z
        
        let l_ = pow(l, 1.0 / 3.0)
        let m_ = pow(m, 1.0 / 3.0)
        let s_ = pow(s, 1.0 / 3.0)
        
        return SIMD3<Double>(
            0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_,
            1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_,
            0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_
        )
    }
    
    static func oKLabToLinearSRGB(_ c: SIMD3<Double>) -> SIMD3<Double> {
        let l_ = c.x + 0.3963377774 * c.y + 0.2158037573 * c.z
        let m_ = c.x - 0.1055613458 * c.y - 0.0638541728 * c.z
        let s_ = c.x - 0.0894841775 * c.y - 1.2914855480 * c.z
        
        let l = l_ * l_ * l_
        let m = m_ * m_ * m_
        let s = s_ * s_ * s_
        
        return SIMD3<Double>(
            +4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
            -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
            -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
        )
    }
    
    static func toe(_ x: Double) -> Double {
        let k_1 = 0.206
        let k_2 = 0.03
        let k_3 = (1.0 + k_1) / (1.0 + k_2)
        return 0.5 * (k_3 * x - k_1 + sqrt((k_3 * x - k_1) * (k_3 * x - k_1) + 4.0 * k_2 * k_3 * x))
    }
    
    static func toeInv(_ x: Double) -> Double {
        let k_1 = 0.206
        let k_2 = 0.03
        let k_3 = (1.0 + k_1) / (1.0 + k_2)
        return (x * x + k_1 * x) / (k_3 * (x + k_2))
    }
    
    static func getSTMax(_ a: Double, _ b: Double) -> SIMD2<Double> {
        let S = 0.11516993 + 1.0 / (7.44778970 + 4.15901240 * b + a * (-2.19557347 + 1.75198401 * b + a * (-2.13704948 - 10.02301043 * b + a * (-4.24894561 + 5.38770819 * b + 4.69891013 * a))))
        
        let T = 0.11239642 + 1.0 / (1.61320320 - 0.68124379 * b + a * (0.40370612 + 0.90148123 * b + a * (-0.27087943 + 0.61223990 * b + a * (0.00299215 - 0.45399568 * b - 0.14661872 * a))))
        
        return SIMD2<Double>(S, T)
    }
    
    static func getSTMid(_ a: Double, _ b: Double) -> SIMD2<Double> {
        let S = 0.11516993 + 1.0 / (+7.44778970 + 4.15901240 * b + a * (-2.19557347 + 1.75198401 * b + a * (-2.13704948 - 10.02301043 * b + a * (-4.24894561 + 5.38770819 * b + 4.69891013 * a))))
        
        let T = 0.11239642 + 1.0 / (+1.61320320 - 0.68124379 * b + a * (+0.40370612 + 0.90148123 * b + a * (-0.27087943 + 0.61223990 * b + a * (+0.00299215 - 0.45399568 * b - 0.14661872 * a))))
        
        return SIMD2<Double>(S, T)
    }
    
    static func getCs(_ L: Double, _ a: Double, _ b: Double) -> SIMD3<Double> {
        let ST_max = getSTMax(a, b)
        let S_max = ST_max.x
        let T_max = ST_max.y
        
        let C_max = min(L * S_max, (1.0 - L) * T_max)
        
        let C_mid: Double
        do {
            let ST_mid = getSTMid(a, b)
            let S_mid = ST_mid.x
            let T_mid = ST_mid.y
            let C_a = L * S_mid
            let C_b = (1.0 - L) * T_mid
            C_mid = 0.9 * sqrt(sqrt(1.0 / (1.0 / (C_a * C_a * C_a * C_a) + 1.0 / (C_b * C_b * C_b * C_b))))
        }
        
        let C_0: Double
        do {
            let C_a = L * 0.4
            let C_b = (1.0 - L) * 0.8
            C_0 = sqrt(1.0 / (1.0 / (C_a * C_a) + 1.0 / (C_b * C_b)))
        }
        
        return SIMD3<Double>(C_0, C_mid, C_max)
    }
    
    static func okhslToSRGB(_ hsl: SIMD3<Double>) -> SIMD3<Double> {
        let h = hsl.x
        let s = hsl.y
        let l = hsl.z
        
        if l == 1.0 {
            return SIMD3<Double>(1.0, 1.0, 1.0)
        } else if l == 0.0 {
            return SIMD3<Double>(0.0, 0.0, 0.0)
        }
        
        let a_ = cos(2.0 * PI * h)
        let b_ = sin(2.0 * PI * h)
        let L = toeInv(l)
        
        let cs = getCs(L, a_, b_)
        let C_0 = cs.x
        let C_mid = cs.y
        let C_max = cs.z
        
        let mid = 0.8
        let mid_inv = 1.25
        
        var C: Double, t: Double, k_0: Double, k_1: Double, k_2: Double
        
        if s < mid {
            t = mid_inv * s
            k_1 = mid * C_0
            k_2 = (1.0 - k_1 / C_mid)
            C = t * k_1 / (1.0 - k_2 * t)
        } else {
            t = (s - mid) / (1.0 - mid)
            k_0 = C_mid
            k_1 = (1.0 - mid) * C_mid * C_mid * mid_inv * mid_inv / C_0
            k_2 = (1.0 - k_1 / (C_max - C_mid))
            C = k_0 + t * k_1 / (1.0 - k_2 * t)
        }
        
        let rgb = oKLabToLinearSRGB(SIMD3<Double>(L, C * a_, C * b_))
        return rgb
    }
    
    static func valueTransferFunction(_ value: Double) -> Double {
        if value <= 0.0031308 {
            return 12.92 * value
        } else {
            return 1.055 * pow(value, 1.0 / 2.4) - 0.055
        }
    }
    
    static func srgbTransferFunction(_ rgb: SIMD3<Double>) -> SIMD3<Double> {
        var rgb = rgb
        rgb.x = valueTransferFunction(rgb.x)
        rgb.y = valueTransferFunction(rgb.y)
        rgb.z = valueTransferFunction(rgb.z)
        return rgb
    }
}
