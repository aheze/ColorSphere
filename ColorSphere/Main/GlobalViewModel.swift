//
//  GlobalViewModel.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/11/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Combine
import simd
import SwiftUI

class GlobalViewModel: ObservableObject {
    static var shared: GlobalViewModel!
    
    var backingWindow: BackingWindow!
    var overlayWindow: BackingWindow!
    public private(set) var instances = [Instance]()
    
    var liveFramesChanged = PassthroughSubject<Void, Never>()
    var cancellables = Set<AnyCancellable>()
    
    @Published var contentFrame = CGRect(x: 0, y: 0, width: 500, height: 500)
    @Published var screenFrame = CGRect(x: 0, y: 0, width: 500, height: 500)
    var toolbarSize: CGSize?
    
    // MARK: - Merging

    @Published var potentialMerge: Merge?
    @Published var merges = [Merge]()
    
    var instancesAvailableToMerge: [Instance] {
        instances.filter { instance in
            !merges.contains(where: { $0.contains(windowNumber: instance.window.windowNumber) })
        }
    }
    
    func instancesAvailableToMerge(fromWindowNumber: Int) -> [Instance] {
        instancesAvailableToMerge.filter { $0.window.windowNumber != fromWindowNumber }
    }
    
    var globalMetalModel = GlobalMetalModel()
    
    init() {
        GlobalViewModel.shared = self
        
        liveFramesChanged.sink { [weak self] in
            guard let self else { return }
            self.handleLiveFramesChanged()
        }
        .store(in: &cancellables)
    }
    
    // MARK: - Conversions
    
    // for global coords
    func appKitToSwiftUI(point: CGPoint) -> CGPoint {
        var point = point
        point.y = contentFrame.height - point.y
        return point
    }

    // for global coords
    func appKitToSwiftUI(rect: CGRect) -> CGRect {
        var rect = rect
        rect.origin.y = contentFrame.height - rect.maxY
        return rect
    }

    // MARK: - Instances
    
    func addInstance(instance: Instance) {
        instances.append(instance)
        instance.window.makeKeyAndOrderFront(nil)
        
        let count = GlobalViewModel.shared.instances.count
        
        globalMetalModel.circlesPtr[count - 1] = BackingCircle()
        
        globalMetalModel.uniformsPtr.pointee.circleCount = UInt32(count)
    }
    
    func removeInstance(windowNumber: Int) {
        guard let index = instances.firstIndex(where: { $0.window.windowNumber == windowNumber }) else { return }
        instances.remove(at: index)
        
        let count = GlobalViewModel.shared.instances.count
        guard index < count else { return }
            
        // Shift elements to the left
        for i in index ..< count {
            globalMetalModel.circlesPtr[i] = globalMetalModel.circlesPtr[i + 1]
        }
        
        // Reset the last element to placeholder values
        globalMetalModel.circlesPtr[Constants.circlesCapacity - 1] = BackingCircle()
        
        globalMetalModel.uniformsPtr.pointee.circleCount = UInt32(count)
    }
}
