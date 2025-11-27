//
//  Utilities.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import SwiftUI

enum Utilities {
    static func cgPointDistanceSquared(from: CGPoint, to: CGPoint) -> CGFloat {
        return (from.x - to.x) * (from.x - to.x) + (from.y - to.y) * (from.y - to.y)
    }

    static func cgPointDistance(from: CGPoint, to: CGPoint) -> CGFloat {
        return sqrt(self.cgPointDistanceSquared(from: from, to: to))
    }
}

extension Utilities {
    static func degreesToRadians(_ degrees: Float) -> Float {
        return (degrees / 180) * .pi
    }
}

extension NSView {
    func pinEdgesToSuperview() {
        guard let superview = superview else { return }
        self.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            self.topAnchor.constraint(equalTo: superview.topAnchor),
            self.rightAnchor.constraint(equalTo: superview.rightAnchor),
            self.bottomAnchor.constraint(equalTo: superview.bottomAnchor),
            self.leftAnchor.constraint(equalTo: superview.leftAnchor)
        ])
    }
}

extension NSView {
    /// add a border to a view
    func addDebugBorders(_ color: NSColor, width: CGFloat = 0.75) {
        wantsLayer = true
        layer?.backgroundColor = color.withAlphaComponent(0.2).cgColor
        layer?.borderColor = color.cgColor
        layer?.borderWidth = width
    }
}

/// from https://stackoverflow.com/a/68555127/14351818
extension View {
    func overlay<Target: View>(align originAlignment: Alignment, to targetAlignment: Alignment, @ViewBuilder of target: () -> Target) -> some View {
        let hGuide = HorizontalAlignment(Alignment.TwoSided.self)
        let vGuide = VerticalAlignment(Alignment.TwoSided.self)

        return alignmentGuide(hGuide) { $0[originAlignment.horizontal] }
            .alignmentGuide(vGuide) { $0[originAlignment.vertical] }
            .overlay(alignment: Alignment(horizontal: hGuide, vertical: vGuide)) {
                target()
                    .alignmentGuide(hGuide) { $0[targetAlignment.horizontal] }
                    .alignmentGuide(vGuide) { $0[targetAlignment.vertical] }
            }
    }
}

extension Alignment {
    enum TwoSided: AlignmentID {
        static func defaultValue(in context: ViewDimensions) -> CGFloat { 0 }
    }
}

public extension View {
    @inlinable
    func reverseMask<Mask: View>(
        padding: CGFloat = 0, /// extra negative padding for shadows
        @ViewBuilder _ mask: () -> Mask
    ) -> some View {
        self.mask(
            Rectangle()
                .padding(-padding)
                .overlay(
                    mask()
                        .blendMode(.destinationOut)
                )
        )
    }
}

extension View {
    func frame(rect: CGRect) -> some View {
        self.frame(width: rect.width, height: rect.height)
            .position(x: rect.midX, y: rect.midY)
    }
}
