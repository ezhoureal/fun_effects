import SwiftUI

struct SpatialImageDemoView: View {
    private let card = Card(number: 4)
    private let imageSize = CGSize(width: 360, height: 540)
    private let hitSize = CGSize(width: 560, height: 680)

    @StateObject private var imageStore = CardImageStore()
    @State private var pointer = CGPoint(x: 0.5, y: 0.5)
    @State private var isHovered = false

    private var normalizedX: Double {
        (Double(pointer.x) - 0.5) * 2
    }

    private var normalizedY: Double {
        (Double(pointer.y) - 0.5) * 2
    }

    var body: some View {
        VStack(spacing: 28) {
            Text("Fake Spatial Image")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)

            ZStack {
                spatialCard
                    .frame(width: imageSize.width, height: imageSize.height)
                    .scaleEffect(isHovered ? 1.035 : 1.0)
                    .rotation3DEffect(
                        .degrees(isHovered ? -normalizedY * 13 : 0),
                        axis: (x: 1, y: 0, z: 0),
                        perspective: 0.68
                    )
                    .rotation3DEffect(
                        .degrees(isHovered ? normalizedX * 15 : 0),
                        axis: (x: 0, y: 1, z: 0),
                        perspective: 0.68
                    )
                    .rotationEffect(.degrees(isHovered ? normalizedX * 2.6 : 0))
                    .offset(
                        x: isHovered ? normalizedX * 8 : 0,
                        y: isHovered ? normalizedY * 8 : 0
                    )
                    .animation(.interactiveSpring(response: 0.24, dampingFraction: 0.82, blendDuration: 0.08), value: pointer)
                    .animation(.easeOut(duration: 0.22), value: isHovered)

                PointerTrackingView(
                    onMove: updatePointer(to:in:),
                    onExit: resetPointer,
                    onClick: {}
                )
                .frame(width: hitSize.width, height: hitSize.height)
            }
            .frame(width: hitSize.width, height: hitSize.height)
        }
        .frame(maxWidth: .infinity)
        .task {
            imageStore.load([card])
        }
    }

    private var depthBackdrop: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 44, style: .continuous)
                .fill(.black.opacity(0.035))
                .frame(width: hitSize.width, height: hitSize.height)

            ForEach(0..<3) { index in
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .stroke(.black.opacity(0.06 - Double(index) * 0.012), lineWidth: 1)
                    .frame(
                        width: imageSize.width + CGFloat(index + 1) * 28,
                        height: imageSize.height + CGFloat(index + 1) * 28
                    )
                    .offset(
                        x: isHovered ? -normalizedX * CGFloat(index + 1) * 7 : 0,
                        y: isHovered ? -normalizedY * CGFloat(index + 1) * 7 : 0
                    )
                    .animation(.interactiveSpring(response: 0.32, dampingFraction: 0.78), value: pointer)
            }
        }
    }

    private var spatialCard: some View {
        ZStack {
            cardImage
                .scaleEffect(1.07)
                .offset(
                    x: isHovered ? -normalizedX * 18 : 0,
                    y: isHovered ? -normalizedY * 18 : 0
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
    }

    @ViewBuilder
    private var cardImage: some View {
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

    private func fallbackCard(_ card: Card) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.24, green: 0.46, blue: 0.66),
                    Color(red: 0.86, green: 0.50, blue: 0.30),
                    Color(red: 0.14, green: 0.13, blue: 0.17)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Text("\(card.number)")
                .font(.system(size: 170, weight: .black, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
        }
    }

    private func updatePointer(to point: CGPoint, in size: CGSize) {
        let x = max(0, min(1, point.x / max(size.width, 1)))
        let y = max(0, min(1, point.y / max(size.height, 1)))
        pointer = CGPoint(x: x, y: y)
        isHovered = true
    }

    private func resetPointer() {
        pointer = CGPoint(x: 0.5, y: 0.5)
        isHovered = false
    }
}
