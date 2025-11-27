//
//  BackingWindow.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/11/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import AppKit

class BackingWindow: NSPanel {
    var backingViewController: BackingViewController

    init(kind: BackingMetalViewModel.Kind) {
        self.backingViewController = BackingViewController(kind: kind)
        
        super.init(
            contentRect: NSRect(x: 1400, y: 500, width: 300, height: 300),
            styleMask: [
            ],
            backing: .buffered,
            defer: false
        )

        collectionBehavior = .transient
        isOpaque = false
        backgroundColor = .clear

        ignoresMouseEvents = true

        if let screenFrame = NSScreen.main?.frame {
//            let frame = NSRect(x: screenFrame.maxX - 300 - 40, y: screenFrame.midY - 150, width: 300, height: 300)
//            setFrame(frame, display: true)
            setFrame(screenFrame, display: true)
            GlobalViewModel.shared.screenFrame = screenFrame
        }

        contentView = backingViewController.view
        contentViewController = backingViewController
    }
}

extension BackingWindow: NSWindowDelegate {}
