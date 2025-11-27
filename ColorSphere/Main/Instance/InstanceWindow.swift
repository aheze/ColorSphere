//
//  InstanceWindow.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/9/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import AppKit

class InstanceWindow: NSWindow {
    var viewController: ViewController!

    var beginMoveWindowFrame: CGRect?

    // MARK: - Frames

    var liveFrame: CGRect = .zero {
        didSet {
            GlobalViewModel.shared.liveFramesChanged.send()
        }
    }

    var liveFrameInGlobalAppKit: CGRect {
        var liveFrameInGlobal = liveFrame
        liveFrameInGlobal.origin.x -= GlobalViewModel.shared.contentFrame.origin.x
        liveFrameInGlobal.origin.y -= GlobalViewModel.shared.contentFrame.origin.y

        return liveFrameInGlobal
    }

    var circleFrameInGlobalAppKit: CGRect {
        let circleFrame = viewController.model.circleFrameAppKit ?? CGRect.zero
        let frameInGlobal = CGRect(origin: liveFrameInGlobalAppKit.origin + circleFrame.origin, size: circleFrame.size)
        return frameInGlobal
    }

    override var canBecomeKey: Bool {
        true
    }

    override var canBecomeMain: Bool {
        true
    }

    init(frame: NSRect) {
        super.init(
            contentRect: frame,
            styleMask: [
                .resizable
            ],
            backing: .buffered,
            defer: false
        )

        viewController = ViewController(windowNumber: windowNumber)
        viewController.model.window = self

        backgroundColor = .clear

        isMovableByWindowBackground = true
        hasShadow = false

        liveFrame = frame
        GlobalViewModel.shared.liveFramesChanged.send()

        delegate = self

        contentView = viewController.view
        contentViewController = viewController
    }

    // MARK: - Conversion

    func swiftUIToAppKit(point: CGPoint) -> CGPoint {
        var point = point
        point.y = liveFrame.height - point.y
        return point
    }

    func swiftUIToAppKit(rect: CGRect) -> CGRect {
        var rect = rect
        rect.origin.y = liveFrame.height - rect.maxY
        return rect
    }

    func globalToInstanceAppKit(point: CGPoint) -> CGPoint {
        var point = point
        point = point - liveFrameInGlobalAppKit.origin
        return point
    }

    // MARK: - Events

    override func mouseDown(with event: NSEvent) {
        super.mouseDown(with: event)
    }

    override func mouseDragged(with event: NSEvent) {
        super.mouseDragged(with: event)

        if let beginMoveWindowFrame {
            liveFrame.origin.x += event.deltaX
            liveFrame.origin.y -= event.deltaY
            GlobalViewModel.shared.liveFramesChanged.send()

            checkForMerge()
        }
    }

    override func mouseUp(with event: NSEvent) {
        super.mouseUp(with: event)

        liveFrame = frame
        GlobalViewModel.shared.liveFramesChanged.send()

        var testTextBar = true

        if let potentialMerge = GlobalViewModel.shared.potentialMerge {
            completeMerge(potentialMerge: potentialMerge)
            testTextBar = false
        }

        if beginMoveWindowFrame != nil {
            beginMoveWindowFrame = nil
            testTextBar = false
        }

        if testTextBar {
            let location = normalize(point: event.locationInWindow)
            if let textFrame = viewController.model.textFrameSwiftUI, textFrame.contains(location) {
                let point = CGPoint(x: location.x - textFrame.minX, y: location.y - textFrame.minY)
                viewController.model.pressedTextBar.send(point)
            }
        }
    }

    override func keyDown(with event: NSEvent) {
        guard let keyDown = viewController.model.keyDown else { return }

        let handled = keyDown(event)
        if !handled {
            super.keyDown(with: event)
        }
    }

    func normalize(point: CGPoint) -> CGPoint {
        var location = point
        location.y = frame.height - location.y
        return location
    }
}

extension InstanceWindow: NSWindowDelegate {
    func windowWillMove(_ notification: Notification) {
        beginMoveWindowFrame = frame
    }

    func windowDidMove(_ notification: Notification) {
        liveFrame = frame
    }

    func windowDidResize(_ notification: Notification) {
        liveFrame = frame
    }
}
