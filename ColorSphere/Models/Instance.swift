//
//  Instance.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/11/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import AppKit

struct Instance {
    var window: InstanceWindow

    var rgbDouble: RGBDouble? {
        window.viewController.model.rgbDouble
    }

    var model: ViewModel {
        window.viewController.model
    }

    init(window: InstanceWindow) {
        self.window = window
    }

    init(frame: NSRect) {
        self.window = InstanceWindow(frame: frame)
    }
}
