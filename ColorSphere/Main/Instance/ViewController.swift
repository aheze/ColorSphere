//
//  ViewController.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/9/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import SwiftUI

class ViewController: NSViewController {
    let model: ViewModel
    let metalViewModel: MetalViewModel

    init(windowNumber: Int) {
        model = ViewModel(windowNumber: windowNumber)
        metalViewModel = MetalViewModel(windowNumber: windowNumber)
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        view = NSView()

        view.wantsLayer = true
        view.layer?.backgroundColor = .clear

        let contentView = ContentView(globalViewModel: GlobalViewModel.shared, model: model, metalViewModel: metalViewModel)
        let hostingView = NSHostingView(rootView: contentView)
        view.addSubview(hostingView)
        hostingView.pinEdgesToSuperview()

//        view.addDebugBorders(.black)
    }
}

class ContainerView: NSView {
    override public func mouseDown(with event: NSEvent) {
        window?.performDrag(with: event)
    }
}
