//
//  Environment.swift
//  ColorSphere
//  
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import SwiftUI

private struct WindowFrameKey: EnvironmentKey {
    static let defaultValue: CGRect? = nil
}


private struct FlashSelectionKey: EnvironmentKey {
    static let defaultValue: Bool = false
}
extension EnvironmentValues {
    var windowFrame: CGRect? {
        get { self[WindowFrameKey.self] }
        set { self[WindowFrameKey.self] = newValue }
    }
    
    var flashSelection: Bool {
        get { self[FlashSelectionKey.self] }
        set { self[FlashSelectionKey.self] = newValue }
    }
}
