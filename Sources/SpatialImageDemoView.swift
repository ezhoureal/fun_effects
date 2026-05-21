import AppKit
import SwiftUI

struct SpatialImageDemoView: View {
    @State private var image: NSImage?
    @State private var pointer = CGPoint(x: 0.5, y: 0.5)
    @State private var isHovered = false

    private var normalizedX: Double {
        (Double(pointer.x) - 0.5) * 2
    }

    private var normalizedY: Double {
        (Double(pointer.y) - 0.5) * 2
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                fallImage
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .scaleEffect(isHovered ? 1.2 : 1.0)
                    .rotation3DEffect(
                        .degrees(isHovered ? -normalizedY * 15 : 0),
                        axis: (x: 1, y: 0, z: 0),
                        perspective: 0.7
                    )
                    .rotation3DEffect(
                        .degrees(isHovered ? -normalizedX * 18 : 0),
                        axis: (x: 0, y: 1, z: 0),
                        perspective: 0.7
                    )
                    .offset(
                        x: isHovered ? normalizedX * 16 : 0,
                        y: isHovered ? normalizedY * 16 : 0
                    )
                    .animation(.interactiveSpring(response: 0.20, dampingFraction: 0.86, blendDuration: 0.04), value: pointer)
                    .animation(.easeOut(duration: 0.16), value: isHovered)

                PointerTrackingView(
                    onMove: updatePointer(to:in:),
                    onExit: resetPointer,
                    onClick: {}
                )
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
            .background(.black)
        }
        .task {
            loadImage()
        }
    }

    @ViewBuilder
    private var fallImage: some View {
        if let image {
            Image(nsImage: image)
                .resizable()
                .scaledToFill()
        } else {
            fallbackImage
        }
    }

    private var fallbackImage: some View {
        LinearGradient(
            colors: [
                Color(red: 0.10, green: 0.19, blue: 0.17),
                Color(red: 0.86, green: 0.48, blue: 0.20),
                Color(red: 0.96, green: 0.79, blue: 0.42)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func loadImage() {
        guard image == nil,
              let url = Bundle.module.url(forResource: "beautiful-fall", withExtension: "webp") else {
            return
        }

        image = NSImage(contentsOf: url)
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
