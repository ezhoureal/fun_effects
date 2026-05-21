import SwiftUI

struct FunEffectsApp: App {
    var body: some Scene {
        Window("Native Flip Cards", id: "main") {
            DemoGalleryView()
                .frame(minWidth: 920, minHeight: 720)
        }
        .windowResizability(.contentSize)
    }
}

FunEffectsApp.main()

private struct DemoGalleryView: View {
    @State private var selectedDemo = Demo.cardStack

    var body: some View {
        Group {
            if selectedDemo == .spatialImage {
                ZStack(alignment: .top) {
                    SpatialImageDemoView()

                    demoPicker
                        .padding(.top, 28)
                }
            } else {
                VStack(spacing: 24) {
                    demoPicker

                    Group {
                        switch selectedDemo {
                        case .cardStack:
                            FlipCardsDemoView()
                        case .magneticWiggle:
                            MagneticWiggleDemoView()
                        case .spatialImage:
                            SpatialImageDemoView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .padding(.vertical, 28)
            }
        }
        .background(Color(red: 0.955, green: 0.941, blue: 0.906))
    }

    private var demoPicker: some View {
        VStack(spacing: 24) {
            Picker("Demo", selection: $selectedDemo) {
                ForEach(Demo.allCases) { demo in
                    Text(demo.title).tag(demo)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 420)
            .labelsHidden()
        }
    }
}

private enum Demo: String, CaseIterable, Identifiable {
    case cardStack
    case magneticWiggle
    case spatialImage

    var id: Self { self }

    var title: String {
        switch self {
        case .cardStack:
            "Card Stack"
        case .magneticWiggle:
            "Magnetic Wiggle"
        case .spatialImage:
            "Spatial Image"
        }
    }
}
