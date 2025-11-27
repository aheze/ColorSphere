//
//  TextBarView.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Carbon.HIToolbox
import Combine
import SwiftUI

struct TextBarViewRepresentable: NSViewRepresentable {
    @ObservedObject var model: ViewModel
    @ObservedObject var textBarViewModel: TextBarViewModel

    func makeNSView(context: Context) -> NSView {
        TextBarView(model: model, textBarViewModel: textBarViewModel)
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}

class TextBarView: NSView {
    var model: ViewModel
    var textBarViewModel: TextBarViewModel

    var cancellables = Set<AnyCancellable>()

    init(model: ViewModel, textBarViewModel: TextBarViewModel) {
        self.model = model
        self.textBarViewModel = textBarViewModel
        super.init(frame: .zero)

        model.keyDown = { [weak self] event in
            guard let self else { return false }
            return self.keyDown(event: event)
        }
    }

    func keyDown(event: NSEvent) -> Bool {
        if !model.textBarIsActive {
            textBarViewModel.selection = Selection(index: textBarViewModel.text.count)
        }

        guard let selection = textBarViewModel.selection else { return false }

        switch Int(event.keyCode) {
        case kVK_LeftArrow, kVK_UpArrow:
            if event.modifierFlags.contains([.shift]) {
                if event.modifierFlags.contains(.command) || event.modifierFlags.contains(.option) {
                    textBarViewModel.selection = Selection(startIndex: selection.startIndex, endIndex: 0)
                } else {
                    let i = max(0, selection.endIndex - 1)
                    textBarViewModel.selection = Selection(startIndex: selection.startIndex, endIndex: i)
                }
            } else {
                if selection.isRange {
                    textBarViewModel.selection = Selection(index: selection.range.lowerBound)
                } else {
                    let i = max(0, selection.startIndex - 1)
                    textBarViewModel.selection = Selection(index: i)
                }
            }
            model.textBarIsActive = true
            return true
        case kVK_RightArrow, kVK_DownArrow:
            if event.modifierFlags.contains([.shift]) {
                if event.modifierFlags.contains(.command) || event.modifierFlags.contains(.option) {
                    textBarViewModel.selection = Selection(startIndex: selection.startIndex, endIndex: textBarViewModel.text.count)
                } else {
                    let i = min(textBarViewModel.text.count, selection.endIndex + 1)
                    textBarViewModel.selection = Selection(startIndex: selection.startIndex, endIndex: i)
                }
            } else {
                if selection.isRange {
                    textBarViewModel.selection = Selection(index: selection.range.upperBound)
                } else {
                    let i = min(textBarViewModel.text.count, selection.startIndex + 1)
                    textBarViewModel.selection = Selection(index: i)
                }
            }
            model.textBarIsActive = true
            return true
        case kVK_Delete:
            if selection.isRange {
                let a = textBarViewModel.text.index(textBarViewModel.text.startIndex, offsetBy: selection.range.lowerBound)
                let b = textBarViewModel.text.index(textBarViewModel.text.startIndex, offsetBy: selection.range.upperBound)
                textBarViewModel.text.removeSubrange(a ..< b)
                textBarViewModel.selection = Selection(index: selection.range.lowerBound)
                model.textBarIsActive = true
                return true
            } else {
                if !textBarViewModel.text.isEmpty, selection.startIndex > 0 {
                    let i = textBarViewModel.text.index(textBarViewModel.text.startIndex, offsetBy: selection.startIndex - 1)
                    textBarViewModel.text.remove(at: i)
                    textBarViewModel.selection = Selection(index: selection.startIndex - 1)
                    model.textBarIsActive = true
                    return true
                }
            }
        case kVK_ForwardDelete:
            if selection.isRange {
                let a = textBarViewModel.text.index(textBarViewModel.text.startIndex, offsetBy: selection.range.lowerBound)
                let b = textBarViewModel.text.index(textBarViewModel.text.startIndex, offsetBy: selection.range.upperBound)
                textBarViewModel.text.removeSubrange(a ..< b)
                textBarViewModel.selection = Selection(index: selection.range.lowerBound)
                model.textBarIsActive = true
                return true
            } else {
                if !textBarViewModel.text.isEmpty, selection.startIndex < textBarViewModel.text.count {
                    let i = textBarViewModel.text.index(textBarViewModel.text.startIndex, offsetBy: selection.startIndex)
                    textBarViewModel.text.remove(at: i)
                    textBarViewModel.selection = Selection(index: selection.startIndex)
                    model.textBarIsActive = true
                    return true
                }
            }
        default:
            break
        }
        let text = switch Int(event.keyCode) {
        case kVK_ANSI_0: "0"
        case kVK_ANSI_1: "1"
        case kVK_ANSI_2: "2"
        case kVK_ANSI_3: "3"
        case kVK_ANSI_4: "4"
        case kVK_ANSI_5: "5"
        case kVK_ANSI_6: "6"
        case kVK_ANSI_7: "7"
        case kVK_ANSI_8: "8"
        case kVK_ANSI_9: "9"
        case kVK_ANSI_A: "A"
        case kVK_ANSI_B: "B"
        case kVK_ANSI_C: "C"
        case kVK_ANSI_D: "D"
        case kVK_ANSI_E: "E"
        case kVK_ANSI_F: "F"
        default: ""
        }

        if !text.isEmpty {
            if selection.isRange {
                textBarViewModel.text = text
                textBarViewModel.selection = Selection(index: text.count)
            } else {
                textBarViewModel.text.append(text)
                textBarViewModel.selection = Selection(index: selection.startIndex + 1)
            }
            model.textBarIsActive = true
            return true
        }

        // if not handled, use default (plays error sound)
        return false
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
