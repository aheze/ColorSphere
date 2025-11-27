//
//  Renderer.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Metal
import MetalKit
import simd

struct RendererInitError: Error {
    var description: String
}

class Renderer {
    let metalViewModel: MetalViewModel
    
    let view: MTKView
    let device: MTLDevice
    let renderPipelineState: MTLRenderPipelineState
    
    let uniformsBuffer: MTLBuffer
    let uniformsPtr: UnsafeMutablePointer<Uniforms>

    init?(metalViewModel: MetalViewModel, view: MTKView) throws {
        guard let device = view.device else { throw RendererInitError(description: "View device cannot be nil") }
        
        self.metalViewModel = metalViewModel
        self.view = view
        self.device = device
        
        do {
            renderPipelineState = try Renderer.makeRenderPipelineState(view: view)
        } catch {
            Logger.log("Backing error: \(error)", level: .error)
            return nil
        }
        
        let uniformsBuffer = device.makeBuffer(length: MemoryLayout<Uniforms>.size, options: [])!
        let uniformsPtr = uniformsBuffer.contents().bindMemory(to: Uniforms.self, capacity: 1)
        self.uniformsBuffer = uniformsBuffer
        self.uniformsPtr = uniformsPtr
    }
    
    class func makeRenderPipelineState(view: MTKView) throws -> MTLRenderPipelineState {
        guard let device = view.device else { throw RendererInitError(description: "View device cannot be nil") }
        
        guard let library = device.makeDefaultLibrary() else { throw RendererInitError(description: "Failed to create default Metal library") }
        
        let vertexFunction = library.makeFunction(name: "vertexShader")
        let fragmentFunction = library.makeFunction(name: "fragmentShader")
        
        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.vertexFunction = vertexFunction
        pipelineDescriptor.fragmentFunction = fragmentFunction
        pipelineDescriptor.sampleCount = view.sampleCount
        pipelineDescriptor.colorAttachments[0].pixelFormat = view.colorPixelFormat
        pipelineDescriptor.depthAttachmentPixelFormat = view.depthStencilPixelFormat
        
        pipelineDescriptor.colorAttachments[0].isBlendingEnabled = true
        
        pipelineDescriptor.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
        
        return try device.makeRenderPipelineState(descriptor: pipelineDescriptor)
    }
    
    // called during MTKView's draw command
    func draw(renderCommandEncoder: MTLRenderCommandEncoder) {
        renderCommandEncoder.setRenderPipelineState(renderPipelineState)
            
        renderCommandEncoder.setFragmentBuffer(uniformsBuffer, offset: 0, index: 0)
        
        uniformsPtr.pointee.uRotationY = Float(metalViewModel.angle.x)
        uniformsPtr.pointee.uRotationX = -Float(metalViewModel.angle.y)
            
        renderCommandEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
    }
}
