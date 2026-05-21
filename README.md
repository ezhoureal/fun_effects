# Studio Motion Demo

A small static GSAP demo inspired by the editorial layout, circular discovery cue,
featured-work rows, and scroll choreography of `375.studio`.

## Run

Open `index.html` directly, or serve the folder:

```sh
python3 -m http.server 5173
```

Then visit `http://localhost:5173`.

## Native macOS port

The CodePen flip-card interaction has also been replicated as a native SwiftUI
macOS executable.

```sh
./scripts/run-native-app.sh
```

Click anywhere in the window to cycle the image stack. The port uses SwiftUI
state and animation for the same card reordering, slide, and fade behavior that
the original demo handled with GSAP Flip.

Use the segmented control at the top of the app to switch to the magnetic
wiggle demo. Move the pointer over the circular button to pull it toward the
cursor, and click it to trigger the interruptible wiggle.

The spatial image demo reuses the same portrait card asset and maps pointer
position to 3D tilt, subtle z-axis rotation, parallax, glare, and shadow so the
flat image feels dimensional on hover.
