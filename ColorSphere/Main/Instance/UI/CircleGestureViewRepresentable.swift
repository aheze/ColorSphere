//
//  CircleGestureViewRepresentable.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Combine
import SwiftUI

class CircleGestureViewModel: ObservableObject {
    @Published var offset = CGPoint.zero
    
    var tappedAtPoint = PassthroughSubject<CGPoint, Never>()
}

struct CircleGestureViewRepresentable: NSViewRepresentable {
    @ObservedObject var circleGestureViewModel: CircleGestureViewModel
    
    func makeNSView(context: Context) -> NSView {
        CircleGestureView(circleGestureViewModel: circleGestureViewModel)
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {}
}

class CircleGestureView: NSView {
    var circleGestureViewModel: CircleGestureViewModel
    
    var scrollView = SimpleScrollView()
    var cancellables = Set<AnyCancellable>()
    
    init(circleGestureViewModel: CircleGestureViewModel) {
        self.circleGestureViewModel = circleGestureViewModel
        super.init(frame: .zero)
        
        addSubview(scrollView)
        scrollView.pinEdgesToSuperview()
        
        scrollView.$contentOffset
            .receive(on: RunLoop.main)
            .assign(to: &circleGestureViewModel.$offset)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func mouseUp(with event: NSEvent) {
        super.mouseUp(with: event)
        
        let point = normalize(point: event.locationInWindow)
        circleGestureViewModel.tappedAtPoint.send(point)
    }
    
    override func scrollWheel(with event: NSEvent) {
        super.scrollWheel(with: event)
        
        circleGestureViewModel.offset.x -= event.deltaX
        circleGestureViewModel.offset.y += event.deltaY
    }

    func normalize(point: CGPoint) -> CGPoint {
        var location = convert(point, from: nil)
        location.y = bounds.height - location.y
        return location
    }
}
