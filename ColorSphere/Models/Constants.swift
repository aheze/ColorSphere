//
//  Constants.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Foundation

enum Constants {
    static let maxInFlightFrameCount = 3

    static let constantBufferLength = 65_536 // Adjust this if you need to draw more objects
    static let constantAlignment = 256 // Adjust this if the size of the instance constants struct changes

    // clip the edge a bit. Use Float(1.865) for snug circle
//    static let sphereDistance = Float(1.85)
    static let sphereDistance = Float(1.865)
    
    static let mergeThreshold = CGFloat(40)
    
    static let circlesCapacity = 128
    
    static let defaultWindowSize = CGSize(width: 400, height: 400)
    
    static let instanceSpacing = Double(28)
    static let instanceEdgePadding = Double(32)
}
