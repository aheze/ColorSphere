//
//  Selection.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/11/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Foundation

struct Selection: Equatable {
    var startIndex: Int
    var endIndex: Int

    var isRange: Bool {
        startIndex != endIndex
    }

    var range: Range<Int> {
        if startIndex <= endIndex {
            return startIndex ..< endIndex
        } else {
            return endIndex ..< startIndex
        }
    }
}

extension Selection {
    init(index: Int) {
        self.startIndex = index
        self.endIndex = index
    }
}
