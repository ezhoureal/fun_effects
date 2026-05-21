import AppKit
import SwiftUI

struct Card: Identifiable, Equatable {
    let number: Int

    var id: Int { number }

    var imageURL: URL {
        URL(string: "https://assets.codepen.io/16327/portrait-number-\(number).png")!
    }
}

struct TransientCard: Identifiable {
    let id = UUID()
    let card: Card
    let slot: Int
}

@MainActor
final class CardImageStore: ObservableObject {
    @Published private var images: [Card.ID: NSImage] = [:]
    @Published private var failedCards = Set<Card.ID>()

    func load(_ cards: [Card]) {
        for card in cards where images[card.id] == nil && !failedCards.contains(card.id) {
            Task {
                do {
                    let (data, _) = try await URLSession.shared.data(from: card.imageURL)
                    guard let image = NSImage(data: data) else {
                        failedCards.insert(card.id)
                        return
                    }
                    images[card.id] = image
                } catch {
                    failedCards.insert(card.id)
                }
            }
        }
    }

    func image(for card: Card) -> NSImage? {
        images[card.id]
    }

    func didFail(_ card: Card) -> Bool {
        failedCards.contains(card.id)
    }
}

struct PointerTrackingView: NSViewRepresentable {
    let onMove: (CGPoint, CGSize) -> Void
    let onExit: () -> Void
    let onClick: () -> Void

    func makeNSView(context: Context) -> TrackingNSView {
        let view = TrackingNSView()
        view.onMove = onMove
        view.onExit = onExit
        view.onClick = onClick
        return view
    }

    func updateNSView(_ nsView: TrackingNSView, context: Context) {
        nsView.onMove = onMove
        nsView.onExit = onExit
        nsView.onClick = onClick
    }
}

final class TrackingNSView: NSView {
    var onMove: ((CGPoint, CGSize) -> Void)?
    var onExit: (() -> Void)?
    var onClick: (() -> Void)?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(
            NSTrackingArea(
                rect: bounds,
                options: [.activeAlways, .inVisibleRect, .mouseEnteredAndExited, .mouseMoved],
                owner: self
            )
        )
    }

    override func mouseMoved(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        onMove?(point, bounds.size)
    }

    override func mouseExited(with event: NSEvent) {
        onExit?()
    }

    override func mouseDown(with event: NSEvent) {
        onClick?()
    }
}
