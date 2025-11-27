//
//  SimpleScrollView.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/11/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import AppKit

class SimpleScrollView: NSView {
    @Published var contentOffset: CGPoint = .zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Private

    private enum State {
        case `default`
        case dragging(initialOffset: CGPoint)
    }

    lazy var panRecognizer = NSPanGestureRecognizer(target: self, action: #selector(handlePanRecognizer))
    private var lastPan: Date?
    
    private var state: State = .default
    
    private var contentOffsetAnimation: TimerAnimation?

    private func setup() {
        addGestureRecognizer(panRecognizer)
    }
    
    @objc private func handlePanRecognizer(_ sender: NSPanGestureRecognizer) {
        let newPan = Date()
        
        switch sender.state {
        case .began:
            stopOffsetAnimation()
            state = .dragging(initialOffset: contentOffset)
        
        case .changed:
            let translation = sender.translation(in: self)
            if case .dragging(let initialOffset) = state {
                contentOffset = initialOffset - translation
            }
        
        case .ended:
            state = .default
            
            // Pan gesture recognizers report a non-zero terminal velocity even
            // when the user had stopped dragging:
            // https://stackoverflow.com/questions/19092375/how-to-determine-true-end-velocity-of-pan-gesture
            // In virtually all cases, the pan recognizer seems to call this
            // handler at intervals of less than 100ms while the user is
            // dragging, so if this call occurs outside that window, we can
            // assume that the user had stopped, and finish scrolling without
            // deceleration.
            let userHadStoppedDragging = newPan.timeIntervalSince(lastPan ?? newPan) >= 0.1
            let velocity: CGPoint = userHadStoppedDragging ? .zero : sender.velocity(in: self)
            completeGesture(withVelocity: -velocity)
            
        case .cancelled, .failed:
            state = .default
            
        case .possible:
            break
        
        @unknown default:
            fatalError()
        }
        lastPan = newPan
    }
    
    override func mouseDown(with event: NSEvent) {
        super.mouseDown(with: event)
        
        // Freeze the scroll view at its current position so that the user can
        // interact with its content or scroll it.
        stopOffsetAnimation()
    }

    private func stopOffsetAnimation() {
        contentOffsetAnimation?.invalidate()
        contentOffsetAnimation = nil
    }
    
    private func startDeceleration(withVelocity velocity: CGPoint) {
        let d = 0.994
        let parameters = DecelerationTimingParameters(
            initialValue: contentOffset,
            initialVelocity: velocity,
            decelerationRate: d, threshold: 0.5
        )
                                                      
        let duration: TimeInterval = parameters.duration
        
        contentOffsetAnimation = TimerAnimation(
            duration: duration,
            animations: { [weak self] _, time in
                self?.contentOffset = parameters.value(at: time)
            },
            completion: { [weak self] _ in
            }
        )
    }
    
    private func completeGesture(withVelocity velocity: CGPoint) {
        startDeceleration(withVelocity: velocity)
    }
}
