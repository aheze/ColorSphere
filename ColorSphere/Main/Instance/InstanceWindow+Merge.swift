//
//  InstanceWindow+Merge.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/15/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import SwiftUI

extension InstanceWindow {
    func checkForMerge() {
        guard !GlobalViewModel.shared.merges.contains(where: { $0.contains(windowNumber: windowNumber) }) else {
            return
        }

        let freeInstances = GlobalViewModel.shared.instancesAvailableToMerge(fromWindowNumber: windowNumber)

        let circlePoint = CGPoint(x: circleFrameInGlobalAppKit.midX, y: circleFrameInGlobalAppKit.midY)
        let result: (CGFloat, Instance)? = freeInstances
            .map { instance in
                let point = CGPoint(x: instance.window.circleFrameInGlobalAppKit.midX, y: instance.window.circleFrameInGlobalAppKit.midY)
                var distanceA = Utilities.cgPointDistance(from: circlePoint, to: point)

                // subtract the radii, so this distance is how far away from the edge of circle
                distanceA -= (circleFrameInGlobalAppKit.width / 2)
                distanceA -= (instance.window.circleFrameInGlobalAppKit.width / 2)
                return (distanceA, instance)
            }
            .min { a, b in
                a.0 < b.0
            }

        if let result {
            let distanceToClosestInstance = result.0
            let instance = result.1

            let withinThreshold = distanceToClosestInstance <= -Constants.mergeThreshold

            if withinThreshold {
                let merge = Merge(sourceWindowNumber: windowNumber, targetWindowNumber: instance.window.windowNumber)
                GlobalViewModel.shared.potentialMerge = merge

            } else {
                GlobalViewModel.shared.potentialMerge = nil
            }
        } else {
//            print("No free instances. \(freeInstances.count)")
        }
    }

    func completeMerge(potentialMerge: Merge) {
        guard
            let source = GlobalViewModel.shared.instances.first(where: { $0.window.windowNumber == potentialMerge.sourceWindowNumber }),
            let target = GlobalViewModel.shared.instances.first(where: { $0.window.windowNumber == potentialMerge.targetWindowNumber })
        else {
            return
        }

        let centerX = ((source.window.circleFrameInGlobalAppKit.midX + target.window.circleFrameInGlobalAppKit.midX) / 2)
        let centerY = ((source.window.circleFrameInGlobalAppKit.midY + target.window.circleFrameInGlobalAppKit.midY) / 2)
        let width = ((source.window.circleFrameInGlobalAppKit.width + target.window.circleFrameInGlobalAppKit.width) / 2)
        let height = ((source.window.circleFrameInGlobalAppKit.height + target.window.circleFrameInGlobalAppKit.height) / 2)

        var merge = potentialMerge

        let mergeFinalCenterGlobalAppKit = CGPoint(x: centerX, y: centerY)
        merge.mergeFinalCenterGlobalAppKit = mergeFinalCenterGlobalAppKit
        merge.mergeFinalSize = CGSize(width: width, height: height)

        print("merge.mergeFinalCenter: \(merge.mergeFinalCenterGlobalAppKit)")

        GlobalViewModel.shared.merges.append(merge)
        GlobalViewModel.shared.potentialMerge = nil

        let centerXMetal = centerX / GlobalViewModel.shared.contentFrame.width
        let centerYMetal = centerY / GlobalViewModel.shared.contentFrame.height
        let widthMetal = width / GlobalViewModel.shared.contentFrame.width
        let heightMetal = height / GlobalViewModel.shared.contentFrame.height

        let mergeFinalCenter = SIMD2<Float>(Float(centerXMetal), Float(centerYMetal))
        let mergeFinalSize = SIMD2<Float>(Float(widthMetal), Float(heightMetal))

        if let index = GlobalViewModel.shared.instances.firstIndex(where: { $0.window.windowNumber == merge.sourceWindowNumber }) {
            GlobalViewModel.shared.globalMetalModel.circlesPtr[index].isMergeSource = true
            GlobalViewModel.shared.globalMetalModel.circlesPtr[index].timeAtMergeActiveStart = GlobalViewModel.shared.globalMetalModel.uniformsPtr.pointee.time
            GlobalViewModel.shared.globalMetalModel.circlesPtr[index].mergeFinalCenter = mergeFinalCenter
            GlobalViewModel.shared.globalMetalModel.circlesPtr[index].mergeFinalSize = mergeFinalSize
        }

        if let index = GlobalViewModel.shared.instances.firstIndex(where: { $0.window.windowNumber == merge.targetWindowNumber }) {
            GlobalViewModel.shared.globalMetalModel.circlesPtr[index].isMergeSource = false
            GlobalViewModel.shared.globalMetalModel.circlesPtr[index].timeAtMergeActiveStart = GlobalViewModel.shared.globalMetalModel.uniformsPtr.pointee.time
            GlobalViewModel.shared.globalMetalModel.circlesPtr[index].mergeFinalCenter = mergeFinalCenter
            GlobalViewModel.shared.globalMetalModel.circlesPtr[index].mergeFinalSize = mergeFinalSize
        }

        let mixedMidpoint = Calculations.calculateGreatCircleMidpoint(
            lat1: -source.window.viewController.metalViewModel.angle.y,
            lat2: -target.window.viewController.metalViewModel.angle.y,
            long1: source.window.viewController.metalViewModel.angle.x,
            long2: target.window.viewController.metalViewModel.angle.x
        )
        print("mixedMidpoint: \(mixedMidpoint)")

//        let test = Calculations.calculateGreatCircleMidpoint(
//            lat1: 0,
//            lat2: -1.5,
//            long1: 0,
//            long2: 0
//        )
//        print("t: \(test)")
//        mixedMidpoint = test

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            var frame = NSRect(x: centerX - width / 2, y: centerY - height / 2, width: width, height: height)

            // add content frame
            frame.origin = frame.origin + GlobalViewModel.shared.contentFrame.origin

            frame = frame.insetBy(dx: -Constants.instanceEdgePadding, dy: -Constants.instanceEdgePadding)
            frame.size.height += Constants.instanceSpacing
            frame.size.height += GlobalViewModel.shared.toolbarSize?.height ?? 0

            let instance = Instance(frame: frame)
            instance.model.interfaceShown = false
            GlobalViewModel.shared.addInstance(instance: instance)
//            instance.window.viewController.metalViewModel.angle = CGPoint(x: mixedMidpoint.midLat, y: mixedMidpoint.midLong)
            instance.window.viewController.metalViewModel.angle = CGPoint(x: mixedMidpoint.midLong, y: -mixedMidpoint.midLat)

            if
                let rgbDoubleAtCenter = instance.window.viewController.metalViewModel.rgbDoubleAtCenter,
                let rgbDouble = rgbDoubleAtCenter()
            {
                print("merged angle: \(instance.window.viewController.metalViewModel.angle), rgbDouble: \(rgbDouble)")
                instance.model.rgbDouble = rgbDouble
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                instance.model.interfaceShown = true
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                GlobalViewModel.shared.removeInstance(windowNumber: merge.sourceWindowNumber)
                GlobalViewModel.shared.removeInstance(windowNumber: merge.targetWindowNumber)
            }
        }
    }
}
