//
//  CircularView.swift
//  ColorSphere
//  
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Cocoa

class CircularView: NSView {
    override func awakeFromNib() {
        super.awakeFromNib()
        setupView()
    }
    
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        self.wantsLayer = true
        self.layer?.cornerRadius = self.bounds.width / 2
        self.layer?.masksToBounds = true
    }
    
    override func layout() {
        super.layout()
        self.layer?.cornerRadius = self.bounds.width / 2
    }
}
