//
//  TextBar.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Combine
import SwiftUI

class TextBarViewModel: ObservableObject {
    @Published var text = ""
    @Published var selection: Selection?
    var flashCursorNow = PassthroughSubject<Void, Never>()
}

struct TextBar: View {
    static let identifier = "TextBar"

    @EnvironmentObject var model: ViewModel

    @StateObject var textBarViewModel = TextBarViewModel()

    @State var textFrame: CGRect?

    let horizontalPadding = Double(8)

    var body: some View {
        Content(textBarViewModel: textBarViewModel, textFrame: $textFrame)
            .modifier(SelectionFlashModifier(shouldFlash: model.textBarIsActive, flashCursorNow: textBarViewModel.flashCursorNow))
            .coordinateSpace(name: TextBar.identifier)
            .padding(.vertical, 2)
            .padding(.horizontal, horizontalPadding)
            .contentShape(Rectangle())
            .frameReader { frame in
                model.textFrameSwiftUI = frame
            }
            .onReceive(model.pressedTextBar) { location in
                pressedTextBar(location: location)
            }
//            .simultaneousGesture(
//                DragGesture(minimumDistance: 0, coordinateSpace: .named(TextBar.identifier))
//                    .onEnded(onEnded)
//            )
            .onChange(of: model.rgbDouble) { newValue in
                guard let newValue else { return }
                textBarViewModel.text = newValue.rgb.hexString
                if textBarViewModel.selection == nil {
                    textBarViewModel.selection = Selection(index: newValue.rgb.hexString.count)
                }
            }
            .onChange(of: textBarViewModel.selection) { newValue in
                if newValue != nil {
                    textBarViewModel.flashCursorNow.send()
                }
            }
    }

    func pressedTextBar(location: CGPoint) {
        // if greater, the window moved
//        guard max(value.translation.width, value.translation.height) < 0.1 else { return }

        model.textBarIsActive = true
        model.textBarBecomeFirstResponder.send(true)

        if textBarViewModel.text.isEmpty {
            textBarViewModel.selection = Selection(index: 0)
        } else {
            let x = location.x - horizontalPadding
            guard let textFrame else { return }
            let charWidth = textFrame.width / CGFloat(textBarViewModel.text.count)

            let offsets = (0 ... textBarViewModel.text.count).map { CGFloat($0) * charWidth }
            let min = offsets.indices.min { a, b in
                abs(offsets[a] - x) < abs(offsets[b] - x)
            }

            if let min {
                textBarViewModel.selection = Selection(index: min)
            }
        }
    }

    struct Content: View {
        @Environment(\.flashSelection) var flashSelection: Bool

        @EnvironmentObject var model: ViewModel
        @ObservedObject var textBarViewModel: TextBarViewModel

        @Binding var textFrame: CGRect?

        var body: some View {
            let charWidth = (textFrame?.width ?? 0) / CGFloat(textBarViewModel.text.count)
            let leadingPadding: Double = {
                if textBarViewModel.text.isEmpty {
                    return 0
                }

                return charWidth * Double(textBarViewModel.selection?.range.startIndex ?? 0)
            }()

            HStack(spacing: 1) {
                Text("#")
                    .blendMode(.overlay)
                    .overlay {
                        Text("#")
                            .opacity(0.75)
                    }
                    .font(.system(.title2, design: .monospaced))

                Text(textBarViewModel.text)
                    .blendMode(.overlay)
                    .overlay {
                        Text(textBarViewModel.text)
                            .opacity(0.75)
                    }
                    .font(.system(.title2, design: .monospaced))
                    .frameReader { frame in
                        self.textFrame = frame
                    }
                    .background(alignment: .leading) {
                        if let selection = textBarViewModel.selection, selection.isRange {
                            let width = charWidth * Double(selection.range.count)
                            Color.accentColor
                                .opacity(0.25)
                                .frame(width: width)
                                .padding(.leading, leadingPadding)
                        }
                    }
                    .overlay(alignment: .leading) {
                        if let selection = textBarViewModel.selection, !selection.isRange {
                            Color.clear.frame(width: 0)
                                .overlay {
                                    Capsule()
                                        .fill(Color.accentColor)
                                        .frame(width: 2)
                                        .padding(.vertical, -0.5)
                                }
                                .opacity(flashSelection ? 1 : 0)
                                .padding(.leading, leadingPadding)
                        }
                    }
                    .frame(minWidth: 50)
                    .overlay {
                        TextBarViewRepresentable(model: model, textBarViewModel: textBarViewModel)
                    }
            }
        }
    }
}
