//
//  MetalView.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import MetalKit
import SwiftUI

struct MetalViewRepresentable: NSViewControllerRepresentable {
    @ObservedObject var metalViewModel: MetalViewModel
    
    func makeNSViewController(context: Context) -> NSViewController {
        MetalViewController(metalViewModel: metalViewModel) ?? NSViewController()
    }
    
    func updateNSViewController(_ nsViewController: NSViewController, context: Context) {}
}

class MetalViewController: NSViewController {
    var metalViewModel: MetalViewModel

    // MARK: - Metal

    var device: MTLDevice
    var commandQueue: MTLCommandQueue
    var renderer: Renderer
    
    var mtkView: MTKView
    
    let frameSemaphore = DispatchSemaphore(value: Constants.maxInFlightFrameCount)
    
    init?(metalViewModel: MetalViewModel) {
        self.metalViewModel = metalViewModel
        
        guard
            let device = MTLCreateSystemDefaultDevice(),
            let commandQueue = device.makeCommandQueue()
        else {
            return nil
        }
        
        self.device = device
        self.commandQueue = commandQueue
        
        let mtkView = MTKView()
        mtkView.device = device
        mtkView.sampleCount = 4
        mtkView.colorPixelFormat = .bgra8Unorm
        self.mtkView = mtkView
    
        do {
            guard let renderer = try Renderer(metalViewModel: metalViewModel, view: mtkView) else {
                Logger.log("Couldn't make renderer", level: .error)
                return nil
            }
            self.renderer = renderer
        } catch {
            Logger.log("Renderer error: \(error)", level: .error)
            return nil
        }
        
        super.init(nibName: nil, bundle: nil)
        setup()
    }
    
    func setup() {
        mtkView.layer?.isOpaque = false
        mtkView.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        mtkView.delegate = self
        
        view.addSubview(mtkView)
        mtkView.pinEdgesToSuperview()
        
        metalViewModel.rgbDoubleAtPoint = { [weak self] point in
            guard let self else { return nil }
            return self.hitTest(point: point)
        }
        metalViewModel.rgbDoubleAtCenter = { [weak self] in
            guard let self else { return nil }
            return self.hitTestCenter()
        }
    }
    
    override func viewWillAppear() {
        super.viewWillAppear()
        
        if let rgbDouble = hitTestCenter() {
            metalViewModel.initializedWithRGBDouble.send(rgbDouble)
        } else {
            Logger.log("No initial rgb double. Bounds: \(view.bounds)", level: .error)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension MetalViewController: MTKViewDelegate {
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}
    
    func draw(in view: MTKView) {
        frameSemaphore.wait()
        
        guard let commandBuffer = commandQueue.makeCommandBuffer() else { return }
        guard let renderPassDescriptor = view.currentRenderPassDescriptor else { return }
        guard let renderCommandEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else { return }
        
        
        renderer.draw(renderCommandEncoder: renderCommandEncoder)
        
        renderCommandEncoder.endEncoding()
        
        if let drawable = view.currentDrawable {
            commandBuffer.present(drawable)
        }
        
        commandBuffer.addCompletedHandler { _ in
            self.frameSemaphore.signal()
        }
        
        commandBuffer.commit()
    }
}
