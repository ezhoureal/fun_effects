import SwiftUI

struct FlipCardsDemoView: View {
    private let slots = 5
    private let cardSize = CGSize(width: 300, height: 450)
    private let slotOffset = CGSize(width: 20, height: -20)

    @StateObject private var imageStore = CardImageStore()
    @State private var cards = [5, 4, 3, 2, 1].map(Card.init(number:))
    @State private var leaving: TransientCard?
    @State private var leaveProgress = 0.0
    @State private var teleportedCardID: Card.ID?
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            Color(red: 0.955, green: 0.941, blue: 0.906)
                .ignoresSafeArea()

            VStack(spacing: 34) {
                Text("Click anywhere to flip the image stack")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)

                ZStack(alignment: .topLeading) {
                    ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                        cardView(card)
                            .offset(slotPosition(index))
                            .zIndex(Double(index))
                            .animation(card.id == teleportedCardID ? nil : .easeInOut(duration: 0.58), value: cards)
                    }

                    if let leaving {
                        cardView(leaving.card)
                            .offset(leaveOffset(for: leaving.slot))
                            .compositingGroup()
                            .opacity(1.0 - leaveProgress)
                            .zIndex(Double(leaving.slot) + 1)
                            .allowsHitTesting(false)
                    }
                }
                .frame(
                    width: cardSize.width + CGFloat(slots - 1) * abs(slotOffset.width),
                    height: cardSize.height + CGFloat(slots - 1) * abs(slotOffset.height),
                    alignment: .topLeading
                )
                .contentShape(Rectangle())
                .shadow(color: .black.opacity(0.12), radius: 30, y: 24)
            }
            .padding(48)
        }
        .task {
            imageStore.load(cards)
        }
        .onTapGesture(perform: advanceStack)
    }

    private func cardView(_ card: Card) -> some View {
        ZStack {
            if let image = imageStore.image(for: card) {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFill()
            } else if imageStore.didFail(card) {
                fallbackCard(card)
            } else {
                ProgressView()
                    .controlSize(.small)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.white.opacity(0.55))
            }
        }
        .frame(width: cardSize.width, height: cardSize.height)
        .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .stroke(.black.opacity(0.08), lineWidth: 1)
        }
    }

    private func fallbackCard(_ card: Card) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hue: Double(card.number) / 7.0, saturation: 0.62, brightness: 0.84),
                    Color(hue: Double(card.number) / 7.0 + 0.08, saturation: 0.42, brightness: 0.55)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Text("\(card.number)")
                .font(.system(size: 160, weight: .black, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
        }
    }

    private func advanceStack() {
        guard !isAnimating, let topCard = cards.last else { return }

        isAnimating = true
        let oldTopSlot = cards.count - 1
        leaving = TransientCard(card: topCard, slot: oldTopSlot)
        teleportedCardID = topCard.id
        leaveProgress = 0

        cards.removeLast()
        cards.insert(topCard, at: 0)

        withAnimation(.easeInOut(duration: 0.36)) {
            leaveProgress = 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.62) {
            leaving = nil
            teleportedCardID = nil
            isAnimating = false
        }
    }

    private func slotPosition(_ slot: Int) -> CGSize {
        CGSize(
            width: CGFloat(slots - 1 - slot) * slotOffset.width,
            height: CGFloat(slots - 1 - slot) * slotOffset.height
        )
    }

    private func leaveOffset(for slot: Int) -> CGSize {
        let base = slotPosition(slot)
        return CGSize(
            width: base.width - leaveProgress * cardSize.width * 0.05,
            height: base.height + leaveProgress * cardSize.height * 0.05
        )
    }
}
