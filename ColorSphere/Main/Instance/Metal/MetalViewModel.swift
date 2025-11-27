//
//  MetalViewModel.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Combine
import simd
import SwiftUI

class MetalViewModel: ObservableObject {
    static let sphereName = "ColorSphere"
    
    @Published var angle = CGPoint.zero
    
    var windowNumber: Int
 
    var rgbDoubleAtPoint: ((CGPoint) -> RGBDouble?)?
    
    var rgbDoubleAtCenter: (() -> RGBDouble?)?
    
    var initializedWithRGBDouble = PassthroughSubject<RGBDouble, Never>()
    
    var cancellables = Set<AnyCancellable>()
    
    init(windowNumber: Int) {
        self.windowNumber = windowNumber
        
        $angle.sink { [weak self] angle in
            guard let self else { return }
            
            if let index = GlobalViewModel.shared.instances.firstIndex(where: { $0.window.windowNumber == windowNumber }) {
                GlobalViewModel.shared.globalMetalModel.circlesPtr[index].uRotationX = -Float(angle.y)
                GlobalViewModel.shared.globalMetalModel.circlesPtr[index].uRotationY = Float(angle.x)
            }
        }
        .store(in: &cancellables)
    }
}
