//  Created for FinalKickClash in 2026
//  WheelBetPicker.swift
//

import SwiftUI

// MARK: - BetControlView
struct BetControlView: View {
    @State var bet: Bet
    var action: (Bet) -> Void

    private var all: [Bet]            { Bet.allCases }
    private var isMinusDisabled: Bool { bet == all.first }
    private var isPlusDisabled: Bool  { bet == all.last }

    var body: some View {
        WheelBetPickerView(selection: $bet)
            .overlay {
                HStack(spacing: Design.value(250)) {
                    ButtonView {
                        step(-1)
                    } view: {
                        Image(.btnBetMinus)
                            .resizable()
                            .scaledToFit()
                    }
                    .frame(width: Design.value(70), height: Design.value(70))
                    .disabled(isMinusDisabled)
                    .opacity(isMinusDisabled ? 0.5 : 1)

                    ButtonView {
                        step(+1)
                    } view: {
                        Image(.btnBetPlus)
                            .resizable()
                            .scaledToFit()
                    }
                    .frame(width: Design.value(70), height: Design.value(70))
                    .disabled(isPlusDisabled)
                    .opacity(isPlusDisabled ? 0.5 : 1)
                }
            }
            .frame(maxHeight: .infinity)
            .overlay(alignment: .bottom) {
                MainBackButton(title: "save") {
                    action(bet)
                }
                .padding(.bottom, Design.value(30))
            }
    }

    private func step(_ delta: Int) {
        guard let currentIndex = all.firstIndex(of: bet) else { return }
        let newIndex = min(max(currentIndex + delta, 0), all.count - 1)
        let newBet = all[newIndex]
        guard newBet != bet else { return }

        bet = newBet
    }
}

// MARK: - WheelBetPickerView
struct WheelBetPickerView: View {
    let items: [Bet]
    @Binding var selection: Bet

    var itemHeight: CGFloat = Design.value(30)
    var visibleCount: Int = 7

    @State private var dragOffset: CGFloat = 0
    @State private var baseIndex: Int = 0
    @State private var isDragging: Bool = false

    init(items: [Bet] = Bet.allCases, selection: Binding<Bet>) {
        self.items = items
        self._selection = selection
        _baseIndex = State(initialValue: items.firstIndex(of: selection.wrappedValue) ?? 0)
    }

    var body: some View {
        GeometryReader { geo in
            let height = itemHeight * CGFloat(visibleCount)
            let centerY = height / 2

            ZStack {
                VStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                        let distance = distanceToCenter(for: idx)
                        let scale = scaleFor(distance: distance)
                        let opacity = opacityFor(distance: distance)

                        Text(item.title)
                            .font(Design.daciaBlack(24))
                            .foregroundColor(.white)
                            .frame(height: itemHeight)
                            .frame(maxWidth: .infinity)
                            .scaleEffect(scale)
                            .opacity(opacity)
                    }
                }
                .offset(y: contentOffset(centerY: centerY))
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            if !isDragging { isDragging = true }
                            dragOffset = value.translation.height
                            updateSelectionWhileDragging()
                        }
                        .onEnded { value in
                            let predicted = value.predictedEndTranslation.height
                            let final = dragOffset + (predicted - dragOffset) * 0.35
                            snap(with: final)
                            isDragging = false
                        }
                )
            }
            .frame(width: geo.size.width, height: height)
            .clipped()
            .onAppear {
                baseIndex = items.firstIndex(of: selection) ?? 0
                dragOffset = 0
            }
            .onChange(of: selection) { newValue in
                guard !isDragging else { return }

                if let idx = items.firstIndex(of: newValue), idx != baseIndex {
                    withAnimation(.easeOut(duration: 0.2)) {
                        baseIndex = idx
                        dragOffset = 0
                    }
                }
            }
        }
        .frame(height: itemHeight * CGFloat(visibleCount))
    }

    // MARK: - Math
    private func contentOffset(centerY: CGFloat) -> CGFloat {
        let base = CGFloat(baseIndex) * itemHeight
        return centerY - base - itemHeight / 2 + dragOffset
    }

    private func floatingIndex() -> CGFloat {
        CGFloat(baseIndex) - dragOffset / itemHeight
    }

    private func distanceToCenter(for index: Int) -> CGFloat {
        abs(CGFloat(index) - floatingIndex())
    }

    private func scaleFor(distance: CGFloat) -> CGFloat {
        let maxD: CGFloat = 4
        let minScale: CGFloat = 0.40
        let d = min(distance, maxD)

        let t = d / maxD
        return 1 - (1 - minScale) * t
    }

    private func opacityFor(distance: CGFloat) -> CGFloat {
        let maxD: CGFloat = 4
        let minOpacity: CGFloat = 0.0
        let d = min(distance, maxD)

        let t = d / maxD
        return 1 - (1 - minOpacity) * t
    }

    // MARK: - Selection update (Realtime)
    private func updateSelectionWhileDragging() {
        let idx = Int(round(floatingIndex()))
        let clamped = clamp(idx, 0, items.count - 1)
        selection = items[clamped]
    }

    private func snap(with finalOffset: CGFloat) {
        let shift = Int(round(-finalOffset / itemHeight))
        let newIndex = clamp(baseIndex + shift, 0, items.count - 1)

        withAnimation(.interpolatingSpring(stiffness: 350, damping: 38)) {
            baseIndex = newIndex
            dragOffset = 0
        }
        selection = items[newIndex]
    }

    private func clamp(_ v: Int, _ minV: Int, _ maxV: Int) -> Int {
        min(max(v, minV), maxV)
    }
}
