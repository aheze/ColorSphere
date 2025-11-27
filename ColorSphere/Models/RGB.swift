//
//  RGB.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import SwiftUI

struct RGB: Equatable {
    // from 0 to 255
    var r: Int
    var g: Int
    var b: Int

    var rgbDouble: RGBDouble {
        RGBDouble(
            r: Double(r) / 255,
            g: Double(g) / 255,
            b: Double(b) / 255
        )
    }

    var hex: Int {
        ((r & 0xFF) << 16) | ((g & 0xFF) << 8) | (b & 0xFF)
    }

    var hexString: String {
        return String(format: "%06X", hex)
    }
}

struct RGBDouble: Equatable {
    // from 0.0 to 1.0
    var r: Double
    var g: Double
    var b: Double

    var rgb: RGB {
        RGB(
            r: Int(r * 255),
            g: Int(g * 255),
            b: Int(b * 255)
        )
    }

    var cgColor: CGColor {
        CGColor(red: r, green: g, blue: b, alpha: 1)
    }

    var nsColor: NSColor {
        NSColor(calibratedRed: r, green: g, blue: b, alpha: 1)
    }

    var color: Color {
        Color(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }
}
