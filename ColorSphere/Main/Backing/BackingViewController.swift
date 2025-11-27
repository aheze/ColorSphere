//
//  BackingViewController.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/11/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import SwiftUI

class BackingViewController: NSViewController {
    let backingMetalViewModel: BackingMetalViewModel

    init(kind: BackingMetalViewModel.Kind) {
        backingMetalViewModel = BackingMetalViewModel(kind: kind)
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

        let contentView = BackingContentView(globalViewModel: GlobalViewModel.shared, backingMetalViewModel: backingMetalViewModel)
        let hostingView = NSHostingView(rootView: contentView)
        view.addSubview(hostingView)
        hostingView.pinEdgesToSuperview()

//        view.addDebugBorders(.black)
    }
}
