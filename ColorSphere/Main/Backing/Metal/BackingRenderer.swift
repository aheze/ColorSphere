//
//  BackingRenderer.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/12/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import AppKit
import Combine
import MetalKit

class BackingRenderer {
    let backingMetalViewModel: BackingMetalViewModel
    
    let view: MTKView
    let device: MTLDevice
    let renderPipelineState: MTLRenderPipelineState

    var cancellables = Set<AnyCancellable>()
    
    init?(backingMetalViewModel: BackingMetalViewModel, view: MTKView) throws {
        guard let device = view.device else { throw RendererInitError(description: "View device cannot be nil") }
        
        self.backingMetalViewModel = backingMetalViewModel
        self.view = view
        self.device = device
        
        do {
            renderPipelineState = try BackingRenderer.makeRenderPipelineState(view: view, kind: backingMetalViewModel.kind)
        } catch {
            Logger.log("Backing error: \(error)", level: .error)
            return nil
        }
    }
    
    class func makeRenderPipelineState(view: MTKView, kind: BackingMetalViewModel.Kind) throws -> MTLRenderPipelineState {
        guard let device = view.device else { throw RendererInitError(description: "View device cannot be nil") }
        
        guard let library = device.makeDefaultLibrary() else { throw RendererInitError(description: "Failed to create default Metal library") }
        
        let vertexFunction = library.makeFunction(name: kind == .backing ? "backingVertex" : "overlayVertex")
        let fragmentFunction = library.makeFunction(name: kind == .backing ? "backingFragment" : "overlayFragment")
        
        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.vertexFunction = vertexFunction
        pipelineDescriptor.fragmentFunction = fragmentFunction
        pipelineDescriptor.sampleCount = view.sampleCount
        pipelineDescriptor.colorAttachments[0].pixelFormat = view.colorPixelFormat
        pipelineDescriptor.depthAttachmentPixelFormat = view.depthStencilPixelFormat
        
        pipelineDescriptor.colorAttachments[0].isBlendingEnabled = true
        
        pipelineDescriptor.colorAttachments[0].rgbBlendOperation = .add
        
        if kind == .overlay {
            pipelineDescriptor.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
//            pipelineDescriptor.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
        } else {
            pipelineDescriptor.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
//            pipelineDescriptor.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
        }
//        pipelineDescriptor.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
        
        return try device.makeRenderPipelineState(descriptor: pipelineDescriptor)
    }
    
    // called during MTKView's draw command
    func draw(renderCommandEncoder: MTLRenderCommandEncoder) {
        if backingMetalViewModel.kind == .backing {
            GlobalViewModel.shared.globalMetalModel.uniformsPtr.pointee.time += (1.0 / 60.0)
            
            if let potentialMerge = GlobalViewModel.shared.potentialMerge {
                if let index = GlobalViewModel.shared.instances.firstIndex(where: { $0.window.windowNumber == potentialMerge.sourceWindowNumber }) {
                    var mergePotentialProgress = GlobalViewModel.shared.globalMetalModel.circlesPtr[index].mergePotentialProgress
                    mergePotentialProgress = min(1, mergePotentialProgress + 0.095)
                    GlobalViewModel.shared.globalMetalModel.circlesPtr[index].mergePotentialProgress = mergePotentialProgress
                }
                
                if let index = GlobalViewModel.shared.instances.firstIndex(where: { $0.window.windowNumber == potentialMerge.targetWindowNumber }) {
                    var mergePotentialProgress = GlobalViewModel.shared.globalMetalModel.circlesPtr[index].mergePotentialProgress
                    mergePotentialProgress = min(1, mergePotentialProgress + 0.095)
                    GlobalViewModel.shared.globalMetalModel.circlesPtr[index].mergePotentialProgress = mergePotentialProgress
                }
            } else {
                for i in 0 ..< Constants.circlesCapacity {
                    var mergePotentialProgress = GlobalViewModel.shared.globalMetalModel.circlesPtr[i].mergePotentialProgress
                    mergePotentialProgress = max(0, mergePotentialProgress - 0.135)
                    GlobalViewModel.shared.globalMetalModel.circlesPtr[i].mergePotentialProgress = mergePotentialProgress
                }
            }
        } else {
            for i in 0 ..< Constants.circlesCapacity {
                guard i < GlobalViewModel.shared.instances.count else {
                    break
                }
                    
                let instance = GlobalViewModel.shared.instances[i]
                if GlobalViewModel.shared.merges.contains(where: { $0.contains(windowNumber: instance.window.windowNumber) }) {
                    var mergeActiveProgress = GlobalViewModel.shared.globalMetalModel.circlesPtr[i].mergeActiveProgress
                    mergeActiveProgress = min(1, mergeActiveProgress + 0.009)
                    GlobalViewModel.shared.globalMetalModel.circlesPtr[i].mergeActiveProgress = mergeActiveProgress
                } else {
//                    var mergeActiveProgress = GlobalViewModel.shared.globalMetalModel.circlesPtr[i].mergeActiveProgress
//                    mergeActiveProgress = max(0, mergeActiveProgress - 0.005)
//                    GlobalViewModel.shared.globalMetalModel.circlesPtr[i].mergeActiveProgress = mergeActiveProgress
//                    print("subtract \(GlobalViewModel.shared.globalMetalModel.circlesPtr[i].mergeActiveProgress)")
                }
            }
        }
        
        renderCommandEncoder.setRenderPipelineState(renderPipelineState)
            
        renderCommandEncoder.setFragmentBuffer(GlobalViewModel.shared.globalMetalModel.circlesBuffer, offset: 0, index: 0)
        renderCommandEncoder.setFragmentBuffer(GlobalViewModel.shared.globalMetalModel.uniformsBuffer, offset: 0, index: 1)
            
        renderCommandEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
    }
}
