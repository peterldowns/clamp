# Logo

- `logo.png`: 1200×1200, the steel clamp on a frosted glass tile, with transparent corners
- `logo-small.png`: the same at 256×256

A `meta/muse-image-2.0` edit of the steel render below, at 2048×2048, with
the grey around the tile removed in ImageMagick.

> Premium 3D app icon. A thick rounded-square slab of frosted white glass, milky and translucent with fine frosted grain, bright polished bevelled edges that catch the light and a thin crisp rim highlight. The surgical hemostat from the reference image lies on the front of the glass on its 45 degree diagonal, large, crisp and photoreal in polished steel with dark reflections, casting a soft shadow onto the frosted surface. A soft diffuse blood-red glow is lit inside the glass behind the jaws at the upper right, fading to cool white. Clean, clinical, luminous. The instrument keeps exactly its shape from the reference: one box joint with one round pivot, exactly two white-gripped finger rings at the bottom left, one short stepped ratchet crossbar, closed jaws pointing to the top right with a few tiny glossy blood-red (#d60e14) specks on the tip only. Straight-on front view, tile perfectly square to the camera with evenly rounded corners, centred, filling about 88 percent of the frame. Outside the tile: completely flat uniform mid-grey #808080 background, no shadow, no gradient. No text, no letters, no extra objects. Must read clearly as an app icon at 64 pixels.

# Renders on a clear ground

- `clamp-steel.png`: 1600×1600, polished steel with white grips and a few red specks at the tips. The teaser uses it.
- `clamp-red.png`: the same instrument with red grips and a red joint

Both are `meta/muse-image-2.0` edits at 2048×2048: the red version from the original artwork, the steel
version from the red one. The white background is removed in ImageMagick.

> **Red grips.** The same surgical hemostat in the same 45 degree diagonal pose and framing, as a photoreal 3D octane render on a pure white #ffffff empty background. Polished mirror surgical steel body with cool grey reflections and dark contrast edges; the two finger rings and the box joint coated in glossy blood red (#d60e14). Crisp studio lighting, sharp edges, strong sculpted volume. No shadow on the background, no glow, no floor, no text, no border. Exactly two finger rings, one box joint, one round pivot, one short stepped ratchet crossbar, jaws closed.

> **Steel.** The same surgical hemostat in exactly the same pose and framing, photoreal 3D octane render on a pure white #ffffff empty background. All polished surgical steel, box joint included, strong dark reflections for contrast. Both finger ring grips are satin white enamel with visible grey shading and a clearly defined steel edge line around each ring, so they read against white. On the closed jaw tips only: five or six tiny glossy red (#d60e14) blood specks and one small bead at the very point. Clean, clinical, elegant, not gory. No shadow, no floor, no text.

# Original artwork

The source for the renders is a black and red tile, generated with `meta/muse-image-2.0` through Vercel AI Gateway at
2048×2048 with the two prompts below. ImageMagick smooths the glow falloff, warms the red, adds margin and rounds the
corners.

## 1. First image (`/v1/images/generations`)

> Premium 3D rendered logo of one surgical hemostat (locking forceps clamp), photoreal octane-style render, seen from directly above, lying on an exact 45 degree diagonal: finger rings at bottom left, closed jaw tips at top right. Exact anatomy: two steel arms crossing at one box joint with one round pivot; exactly two closed oval finger rings of equal size; a short horizontal ratchet lock just in front of the rings, made of two small overlapping toothed bars, one from each shank, with three clean angular teeth; two slim matching tapered jaws closed to a fine tip. Cinematic lighting like a thriller title card: an intense blood-red light floods the instrument so most of the metal glows deep saturated red, while a narrow hard off-white key light from the upper left rakes along the top edges, leaving crisp bright steel highlights. Real sculpted volume: rounded tubular rings, thick bevelled forged steel, deep black shadows on the metal, sharp specular highlights. NOT a flat drawing, NO outline stroke, NO neon tube contour line around the object. Pure solid black #000000 empty background with only a faint tight red bloom hugging the metal. Palette strictly black, saturated blood red (#ff2015) and off-white steel (#ded9cc). Sturdy, slightly thickened logo proportions with a bold silhouette that reads at tiny icon size. Entire instrument in frame, visually centred, even margins. No text, letters, engraving, hands, people, drips, gore, floor, reflections or border. Square 1:1.

## 2. Edit of that image (`/v1/images/edits`)

> Edit this image. Keep the same surgical hemostat, same 45 degree diagonal pose, same design, same red and off-white cinematic lighting. The ratchet lock between the two shanks, just in front of the finger rings, must keep EXACTLY its current shape and construction: a short straight crossbar joining the two shanks, made of stacked parallel stepped ridges. Do not turn it into gears, saw blades or jagged teeth. Only make that crossbar bright off-white steel so it stands out, and the same thickness as the shanks. Changes: make both finger rings about 60 percent thicker, rounded solid metal; make the red much brighter and more saturated (#ff2015), glowing, including on the rings; keep bright off-white steel highlights along the upper left edges and upper jaw; remove the thin ghost contour line floating outside the silhouette, leaving only a soft red bloom. Keep the jaws slim, tapered and closed. Exactly two rings, one box joint, one round pivot. Pure black #000000 empty background, instrument centred with even margins, no text, no letters, no border.
