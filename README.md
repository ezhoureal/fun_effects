# FunEffects

Small native macOS SwiftUI demos for some fun visual effects.

## Demos

- `Card Stack`: click the image stack to cycle remote portrait card images with
  SwiftUI state and animations.
- `Magnetic Wiggle`: hover over the button to pull it toward the pointer; click
  to trigger a short wiggle animation.
- `Spatial Image`: fills the window with `beautiful-fall.webp`, then applies a
  simple hover scale plus mouse-position-based 3D rotation and offset.

## Run

Build and open the macOS app bundle:

```sh
./scripts/run-native-app.sh
```

Build without launching:

```sh
swift build
```

The local image used by the spatial demo is bundled through SwiftPM from:

```text
Sources/Resources/beautiful-fall.webp
```

## Web Reference

The repo also keeps a small static web motion prototype in `index.html`,
`styles.css`, and `script.js`. It can be opened directly in a browser or served
locally:

```sh
python3 -m http.server 5173
```

Then visit `http://localhost:5173`.
