//
//  CardView.swift
//  DCAssortment17
//
//  Created by joe on 11/25/26.
//

import SwiftUI
import Combine

struct CardView: View {
    var card: Card = cards[0]
    @Binding var screenSize: CGSize
    @State private var isTapped = false
    @State private var time = Date.now
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    @State private var isActive = false
    @State private var isDownloading = false
    let startDate = Date()
    @State private var hasSimpleWave = false
    @State private var hasComplexWave = false
    @State private var hasPattern = false
    @State private var hasNoise = false
    @State private var hasEmboss = false
    @State private var isPixellated = false
    @State private var number: Float = 0
    let numberTimer = Timer.publish(every: 0.1, on: RunLoop.main, in: RunLoop.Mode.common).autoconnect()
    @State private var isIncrementing = true
    
    struct AnimationValues {
        var position = CGPoint(x: 0, y: 0)
        var scale = 1.0
        var opacity = 0.0
    }
    
    var body: some View {
        TimelineView(.animation) { context in
            layout
                .frame(maxWidth: screenSize.width)
                .dynamicTypeSize(.xSmall ... .xxLarge)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.vertical, 10)
                .background(.blue.opacity(0.001))
        }
    }
    
    var layout: some View {
        ZStack {
            TimelineView(.animation) { context in
                card.image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: isTapped ? screenSize.height - 280 : 500)
                    .frame(width: isTapped ? screenSize.width : screenSize.width - 40)
                    .if(hasPattern, transform: { view in
                        view
                            .colorEffect(ShaderLibrary.circleLoader(.boundingRect, .float(startDate.timeIntervalSinceNow)), isEnabled: hasPattern)
                    })
                    .if(hasNoise, transform: { view in
                        view
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .colorEffect(ShaderLibrary.noise(.float(startDate.timeIntervalSinceNow)), isEnabled: hasNoise)
                                    .blendMode(.overlay)
                                    .opacity(hasNoise ? 1 : 0)
                            )
                    })
                    .if(hasEmboss, transform: { view in
                        view
                            .layerEffect(ShaderLibrary.emboss(.float(number)), maxSampleOffset: .zero, isEnabled: hasEmboss)
                    })
                    .if(isPixellated, transform: { view in
                        view
                            .layerEffect(ShaderLibrary.pixellate(.float(number)), maxSampleOffset: .zero, isEnabled: isPixellated)
                    })
                    .onReceive(numberTimer, perform: { _ in
                        guard isPixellated || hasEmboss else { return }
                        if isIncrementing {
                            number += 1
                        } else {
                            number -= 1
                        }
                        if number >= 10 {
                            isIncrementing = false
                        }
                        if number <= 0 {
                            isIncrementing = true
                        }
                    })
                    .if(hasSimpleWave, transform: { view in
                        view
                            .distortionEffect(ShaderLibrary.simpleWave(.float(startDate.timeIntervalSinceNow)), maxSampleOffset: CGSize(width: 100, height: 100), isEnabled: hasSimpleWave)
                    })
                    .if(hasComplexWave, transform: { view in
                        view
                            .visualEffect { [hasComplexWave] content, proxy in
                                content.distortionEffect(ShaderLibrary.complexWave(
                                    .float(startDate.timeIntervalSinceNow),
                                    .float2(proxy.size),
                                    .float(0.5),
                                    .float(8),
                                    .float(10)
                                ), maxSampleOffset: CGSize(width: 100, height: 100), isEnabled: hasComplexWave)
                            }
                    })
                    .overlay(
                        Text(card.title)
                            .font(.system(size: isTapped ? 80 : 17))
                            .foregroundStyle(.white)
                            .fontWeight(isTapped ? .heavy : .semibold)
                            .padding()
                            .shadow(color: .black, radius: isTapped ? 100 : 10, y: 10)
                            .frame(maxHeight: .infinity, alignment: isTapped ? .center : .top)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: isTapped ? 40 : 20))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(linearGradient)
                            .opacity(isTapped ? 0 : 1)
                    )
                    .offset(y: isTapped ? -200 : 0)
                    .phaseAnimator([1, 2], trigger: isTapped) { content, phase in
                        content.scaleEffect(phase == 2 ? 1.1 : 1)
                    }
                    .onTapGesture {
                        hasNoise.toggle()
                    }
            }
            
            Circle()
                .fill(.thinMaterial)
                .frame(width: 100)
                .overlay(Circle().stroke(.secondary))
                .overlay(Image(systemName: "photo").font(.largeTitle))
                .keyframeAnimator(initialValue: AnimationValues(), trigger: isDownloading) { content, value in
                    content.offset(x: value.position.x, y: value.position.y)
                        .scaleEffect(value.scale)
                        .opacity(value.opacity)
                } keyframes: { value in
                    KeyframeTrack(\.position) {
                        SpringKeyframe(CGPoint(x: 100, y: -100), duration: 0.5, spring: .bouncy)
                        CubicKeyframe(CGPoint(x: 400, y: 1000), duration: 0.5)
                    }
                    KeyframeTrack(\.scale) {
                        CubicKeyframe(1.2, duration: 0.5)
                        CubicKeyframe(1, duration: 0.5)
                    }
                    KeyframeTrack(\.opacity) {
                        CubicKeyframe(1, duration: 0)
                    }
                }

            content
                .padding(20.0)
                .background {
                    Color(.secondarySystemBackground)
                        .overlay {
                            if !hasSimpleWave && !hasComplexWave {
                                Rectangle().fill(.regularMaterial)
                            }
                        }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(linearGradient)
                )
                .clipShape(RoundedRectangle(cornerRadius: 20.0))
                .padding(40)
                .background(.blue.opacity(0.001))
                .offset(y: isTapped ? 220 : 80)
            
            play
                .frame(width: isTapped ? 220 : 50)
                .if(hasPattern) { view in
                    view.foregroundStyle(
                        ShaderLibrary.angledFill(
                            .float(10),
                            .float(10),
                            .color(.blue)
                        )
                    )
                }
                .foregroundStyle(.primary, .white)
                .font(.largeTitle)
                .padding(20)
                .background {
                    Color(.secondarySystemBackground)
                        .overlay {
                            if !hasSimpleWave && !hasComplexWave {
                                Rectangle().fill(.ultraThinMaterial)
                            }
                        }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(linearGradient)
                )
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .offset(y: isTapped ? 40 : -44)
        }
    }
    
    var linearGradient: LinearGradient {
        LinearGradient(colors: [.clear, .primary.opacity(0.3), .clear], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    
    var content: some View {
        VStack(alignment: .center) {
            Text(card.text)
                .font(.subheadline)
            HStack(spacing: 8.0) {
                VStack(alignment: .leading) {
                    Text("Size")
                        .foregroundStyle(.secondary)
                    Text("1024x1024")
                }
                .font(.subheadline)
                .fontWeight(.semibold)
                
                Divider()
                
                VStack(alignment: .leading) {
                    Text("Type")
                        .foregroundStyle(.secondary)
                    Text("Upscale")
                }
                .font(.subheadline)
                .fontWeight(.semibold)
                
                Divider()
                
                VStack(alignment: .leading) {
                    Text("Date")
                        .foregroundStyle(.secondary)
                    Text("Today 5:19")
                }
                .font(.subheadline)
                .fontWeight(.semibold)
            }
            .frame(height: 44.0)
            
            HStack {
                HStack {
                    Button { hasPattern.toggle() } label: {
                        Image(systemName: "ellipsis")
                            .symbolEffect(.pulse)
                    }
                    .tint(.primary)
                    Divider()
                    Image(systemName: "sparkle.magnifyingglass")
                        .symbolEffect(.scale.up, isActive: isActive)
                        .onTapGesture { hasSimpleWave.toggle() }
                    Divider()
                    Image(systemName: "face.smiling")
                        .symbolEffect(.appear, isActive: isActive)
                        .onTapGesture { hasComplexWave.toggle() }
                }
                .padding()
                .frame(height: 44)
                .overlay(
                    UnevenRoundedRectangle(cornerRadii: RectangleCornerRadii(topLeading: 20, bottomLeading: 0, bottomTrailing: 20, topTrailing: 0))
                        .strokeBorder(linearGradient)
                )
                .offset(x: -20, y: 20)
                
                Spacer()
                
                Image(systemName: "square.and.arrow.down")
                    .padding()
                    .frame(height: 44)
                    .overlay(
                        UnevenRoundedRectangle(cornerRadii: RectangleCornerRadii(topLeading: 0, bottomLeading: 20, bottomTrailing: 0, topTrailing: 20))
                            .strokeBorder(linearGradient)
                    )
                    .offset(x: 20, y: 20)
                    .symbolEffect(.bounce, value: isDownloading)
                    .onTapGesture {
                        isDownloading.toggle()
                    }
            }
        }
    }
    
    var play: some View {
        HStack(spacing: 30) {
            Image(systemName: "wand.and.rays")
                .frame(width: 44)
                .symbolEffect(.variableColor.iterative.reversing, options: .speed(3))
                .symbolEffect(.bounce, value: isTapped)
                .opacity(isTapped ? 1 : 0)
                .blur(radius: isTapped ? 0 : 20)
                .onTapGesture { hasEmboss.toggle() }
            Image(systemName: isTapped ? "pause.fill" : "play.fill")
                .frame(width: 44)
                .contentTransition(.symbolEffect(.replace))
                .onTapGesture {
                    withAnimation(.bouncy) {
                        isTapped.toggle()
                    }
                }
            Image(systemName: "bell.and.waves.left.and.right.fill")
                .frame(width: 44)
                .symbolEffect(.bounce, options: .speed(3).repeat(3), value: isTapped)
                .opacity(isTapped ? 1 : 0)
                .blur(radius: isTapped ? 0 : 20)
                .onReceive(timer) { value in
                    time = value
                    isActive.toggle()
                }
                .onTapGesture { isPixellated.toggle() }
        }
    }
}

#Preview {
    CardView(screenSize: .constant(CGSize(width: 402, height: 852)))
}
