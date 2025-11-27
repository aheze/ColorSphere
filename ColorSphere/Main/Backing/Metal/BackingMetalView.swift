//
//  BackingMetalView.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/12/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import SwiftUI
import MetalKit

struct BackingMetalViewRepresentable: NSViewRepresentable {
    @ObservedObject var backingMetalViewModel: BackingMetalViewModel
    
    func makeNSView(context: Context) -> NSView {
        BackingMetalView(backingMetalViewModel: backingMetalViewModel) ?? NSView()
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {}
}

class BackingMetalView: NSView {
    var backingMetalViewModel: BackingMetalViewModel
    var device: MTLDevice
    var commandQueue: MTLCommandQueue
    var backingRenderer: BackingRenderer
    
    var mtkView: MTKView
    
    let frameSemaphore = DispatchSemaphore(value: Constants.maxInFlightFrameCount)
    
    init?(backingMetalViewModel: BackingMetalViewModel) {
        self.backingMetalViewModel = backingMetalViewModel
        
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
            guard let backingRenderer = try BackingRenderer(backingMetalViewModel: backingMetalViewModel, view: mtkView) else {
                Logger.log("Couldn't make backing renderer", level: .error)
                return nil
            }
            self.backingRenderer = backingRenderer
        } catch {
            Logger.log("Renderer error: \(error)", level: .error)
            return nil
        }
        
        super.init(frame: .zero)
        setup()
    }
    
    func setup() {
        mtkView.layer?.isOpaque = false
        mtkView.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        mtkView.delegate = self
        
        addSubview(mtkView)
        mtkView.pinEdgesToSuperview()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension BackingMetalView: MTKViewDelegate {
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}
    
    func draw(in view: MTKView) {
        frameSemaphore.wait()
        
        
        guard let commandBuffer = commandQueue.makeCommandBuffer() else { return }
        guard let renderPassDescriptor = view.currentRenderPassDescriptor else { return }
        guard let renderCommandEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else { return }
        
        backingRenderer.draw(renderCommandEncoder: renderCommandEncoder)
        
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
