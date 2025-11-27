//
//  Debug.swift
//  ColorSphere
//  
//  Created by Andrew Zheng (github.com/aheze) on 7/13/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Foundation

enum Logger {
    static var shouldLog = true

    enum Level: String {
        case info = "ℹ️"
        case warning = "⚠️"
        case error = "‼️"
        case success = "✅"
    }

    static func log(_ string: String, level: Level) {
        print("[COLORSPHERE \(level.rawValue)] \(string)")
    }
}
