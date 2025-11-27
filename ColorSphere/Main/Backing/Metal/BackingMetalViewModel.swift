//
//  BackingMetalViewModel.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/12/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import SwiftUI

class BackingMetalViewModel: ObservableObject {
    var kind: Kind

    init(kind: Kind) {
        self.kind = kind
    }

    enum Kind {
        case backing
        case overlay
    }
}
