//
//  Merge.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/15/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Foundation

struct Merge: Identifiable {
    var id: Int {
        sourceWindowNumber
    }
    
    var sourceWindowNumber: Int
    var targetWindowNumber: Int
    var mergeActiveProgress = Float(0)
    
    var mergeFinalCenterGlobalAppKit: CGPoint?
    var mergeFinalSize: CGSize?

    func contains(windowNumber: Int) -> Bool {
        sourceWindowNumber == windowNumber || targetWindowNumber == windowNumber
    }
}
