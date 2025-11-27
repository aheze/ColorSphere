//
//  ToolbarView.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Combine
import SwiftUI

struct ToolbarView: View {
    @Environment(\.appearsActive) var appearsActive: Bool

    @EnvironmentObject var globalViewModel: GlobalViewModel
    @EnvironmentObject var model: ViewModel

    @State var shimmer = PassthroughSubject<Void, Never>()

    var body: some View {
        let isSource = globalViewModel.potentialMerge?.sourceWindowNumber == model.windowNumber
        let isTarget = globalViewModel.potentialMerge?.targetWindowNumber == model.windowNumber

        HStack(spacing: 0) {
            CloseButton {}
                .overlay {
                    ShimmerView(trigger: shimmer)
                        .onChange(of: isSource) { newValue in
                            if newValue {
                                shimmer.send()
                            }
                        }
                }
                .clipShape(Circle())
//                .overlay {
//                    Circle()
//                        .stroke(model.rgbDouble?.color ?? Color.primary.opacity(0.5), lineWidth: 1)
//                        .brightness(-0.1)
//                        .opacity(0.75)
//                }
                .padding(isSource ? -8 : 0)
                .frame(width: 18, height: 18)
                .overlay {
                    if isSource {
                        Image(systemName: "plus")
                            .foregroundColor(.white)
                            .font(.title2.weight(.bold))
                            .transition(
                                .asymmetric(
                                    insertion: .scale(scale: 0.01),
                                    removal: .scale(scale: 0.5).combined(with: .opacity)
                                        .animation(.spring(response: 0.3, dampingFraction: 1, blendDuration: 1))
                                )
                            )
                    }
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.4, blendDuration: 1), value: isSource)
                .padding(11)

            Spacer()

            Button {
                guard let string = model.rgbDouble?.rgb.hexString else { return }
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(string, forType: .string)
            } label: {
                Image(systemName: "doc.on.doc.fill")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.primary.opacity(0.5), .primary.opacity(0.25))
            }
            .buttonStyle(.plain)
            .opacity(appearsActive ? 1 : 0.5)
            .padding(.horizontal, 12)
        }
        .overlay {
            TextBar()
                .padding(.horizontal, 32)
                .opacity(appearsActive ? 1 : 0.5)
        }
        .frame(maxWidth: 180)
        .font(.title3)
        .background {
            Rectangle()
                .fill(appearsActive ? .ultraThickMaterial : .ultraThinMaterial)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.25), radius: 16, x: 0, y: 8)
        }
    }

    struct ShimmerView: View {
        var trigger: PassthroughSubject<Void, Never>

        @State var active = false

        var body: some View {
            Color.clear.overlay {
                if active {
                    LinearGradient(
                        colors: [.clear, .white, .white, .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .drawingGroup()
                    .opacity(0.5)
                    .scaleEffect(1.5)
                    .transition(.asymmetric(
                        insertion: .offset(x: -30),
                        removal: .offset(x: 30)
                    ))
                }
            }
            .rotationEffect(.degrees(-45))
            .onReceive(trigger) {
                if !active {
                    withAnimation(.easeOut(duration: 0.2)) {
                        active = true
                    }
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    if active {
                        withAnimation(.easeIn(duration: 0.2)) {
                            active = false
                        }
                    }
                }
            }
        }
    }

    struct CloseButton: View {
        @EnvironmentObject var model: ViewModel

        var action: () -> Void

        @State var isHovering = false

        var body: some View {
            let color: Color = {
                if let rgbDouble = model.rgbDouble {
                    return rgbDouble.color
                }

                return Color.primary.opacity(0.5)
            }()

            color

//                .overlay {
//                    Circle()
//                        .fill(.primary)
//                        .opacity(isHovering ? 0.4 : 0.25)
//                }
//                .overlay {
//                    Image(systemName: "xmark")
//                        .foregroundColor(.primary)
//                        .font(.system(size: 8, weight: .semibold))
//                        .opacity(isHovering ? 1 : 0)
//                }
//                .onHover { isHovering in
//                    self.isHovering = isHovering
//                }
        }
    }
}
