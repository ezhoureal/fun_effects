import SwiftUI

struct MagneticWiggleDemoView: View {
    private let buttonSize = CGSize(width: 260, height: 112)
    private let hitSize = CGSize(width: 420, height: 300)

    @State private var magnetOffset = CGSize.zero
    @State private var highlightOffset = CGSize.zero
    @State private var rotation = 0.0
    @State private var scale = 1.0
    @State private var isHovered = false
    @State private var wiggleTask: Task<Void, Never>?

    var body: some View {
        VStack(spacing: 28) {
            Text("Magnetic Wiggle")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)

            ZStack {
                RoundedRectangle(cornerRadius: 36, style: .continuous)
                    .fill(.black.opacity(0.035))
                    .frame(width: hitSize.width, height: hitSize.height)

                magneticButton
                    .offset(magnetOffset)
                    .rotationEffect(.degrees(rotation))
                    .scaleEffect(scale)
                    .animation(.interactiveSpring(response: 0.28, dampingFraction: 0.68, blendDuration: 0.12), value: magnetOffset)
                    .animation(.interactiveSpring(response: 0.22, dampingFraction: 0.58, blendDuration: 0.1), value: scale)
                    .animation(.interactiveSpring(response: 0.22, dampingFraction: 0.54, blendDuration: 0.1), value: rotation)
                    .shadow(color: .black.opacity(isHovered ? 0.23 : 0.14), radius: isHovered ? 28 : 18, y: isHovered ? 18 : 12)

                PointerTrackingView(
                    onMove: updateMagnet(to:in:),
                    onExit: releaseMagnet,
                    onClick: triggerWiggle
                )
                .frame(width: hitSize.width, height: hitSize.height)
            }
        }
        .frame(maxWidth: .infinity)
        .onDisappear {
            wiggleTask?.cancel()
        }
    }

    private var magneticButton: some View {
        ZStack {
            Capsule(style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 1.0, green: 0.92, blue: 0.38),
                            Color(red: 1.0, green: 0.48, blue: 0.18),
                            Color(red: 0.78, green: 0.12, blue: 0.22)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Capsule(style: .continuous)
                .fill(.white.opacity(0.22))
                .frame(width: 104, height: 58)
                .blur(radius: 16)
                .offset(highlightOffset)
                .animation(.interactiveSpring(response: 0.25, dampingFraction: 0.72, blendDuration: 0.1), value: highlightOffset)

            VStack(spacing: 6) {
                Text("WIGGLE")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                Text("click / hover")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .opacity(0.7)
            }
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.22), radius: 8, y: 3)
        }
        .frame(width: buttonSize.width, height: buttonSize.height)
        .compositingGroup()
    }

    private func updateMagnet(to point: CGPoint, in size: CGSize) {
        let dx = point.x - size.width / 2
        let dy = point.y - size.height / 2
        let normalizedDistance = min(1.0, hypot(dx / size.width, dy / size.height) * 2.2)
        let attraction = isHovered ? 0.34 : 0.26

        isHovered = true
        magnetOffset = CGSize(width: dx * attraction, height: dy * attraction)
        highlightOffset = CGSize(width: dx * 0.12, height: dy * 0.12)

        if normalizedDistance < 0.55 {
            scale = 1.06
        }
    }

    private func releaseMagnet() {
        isHovered = false
        magnetOffset = .zero
        highlightOffset = .zero
        scale = 1.0
        rotation = 0
    }

    private func triggerWiggle() {
        wiggleTask?.cancel()
        wiggleTask = Task { @MainActor in
            let frames: [(rotation: Double, scale: Double, delay: UInt64)] = [
                (-9, 1.10, 55_000_000),
                (8, 0.97, 55_000_000),
                (-6, 1.06, 50_000_000),
                (4, 0.99, 45_000_000),
                (-2, 1.02, 40_000_000),
                (0, isHovered ? 1.06 : 1.0, 40_000_000)
            ]

            for frame in frames {
                if Task.isCancelled { return }
                rotation = frame.rotation
                scale = frame.scale
                try? await Task.sleep(nanoseconds: frame.delay)
            }
        }
    }
}
