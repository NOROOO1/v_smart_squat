# Design System: Biomechanical Precision

## 1. Overview & Creative North Star
The visual identity of this system is defined by the **"The Precision Lab"**—a Creative North Star that balances the clinical rigor of biomechanical engineering with the high-performance energy of elite athletics. 

Moving away from the "app-template" look, this design system utilizes a **Technical Editorial** aesthetic. We achieve this through extreme typographic scale (huge metrics vs. micro-labels), a "Strict Flat" philosophy that eliminates the crutch of shadows and gradients, and an intentional use of negative space. The result is an interface that feels like a high-end laboratory instrument: authoritative, precise, and premium.

## 2. Colors: Tonal Architecture
In a "Zero Shadow/Zero Gradient" environment, color is your only tool for hierarchy. We use a **Layered Monochromatic Base** with **High-Chroma Functional Accents**.

### The Palette
*   **Background (Base):** `#0B0F1A` (Dark Navy) – The canvas for all views.
*   **Surface/Card:** `#141824` – Use for primary content containers.
*   **Inputs:** `#161C2A` – Slightly lighter than surface to indicate interactivity.
*   **Borders/Lines:** `#2A3045` – Used sparingly for "Ghost Borders."
*   **Primary Action:** `#185FA5` (Blue) – Focus for primary user flows.
*   **Functional States:**
    *   **Learning:** `#1D9E75` (Green)
    *   **Hypertrophy:** `#534AB7` (Purple)
    *   **Warning:** `#EF9F27` (Amber)
    *   **Danger:** `#A32D2D` (Red)

### The "No-Line" Rule
Prohibit the use of 1px solid borders for general sectioning. Boundaries must be defined solely through background color shifts. For example, a `surface-container-low` section sitting on a `surface` background creates a clear boundary through contrast rather than a line. Lines should only be used for technical "crosshair" details or when high-density data requires a "Ghost Border."

### Surface Hierarchy & Nesting
Treat the UI as a series of physical plates. 
*   **Level 0:** `#0B0F1A` (App background)
*   **Level 1:** `#141824` (Main data cards)
*   **Level 2:** `#161C2A` (Nested elements like inputs or secondary stats)
Hierarchy is achieved by placing a Level 2 element inside a Level 1 container, creating a "carved out" effect without needing depth effects.

## 3. Typography: The Editorial Scale
We use **Inter** (or SF Pro) to maintain a neutral, technical voice. The "Premium" feel comes from the contrast between the `display` and `label` tiers.

*   **Metric-First Display:** Use `display-lg` (48dp) for the core biomechanical data (e.g., Squat Depth, Velocity). These should be Medium (500) weight to dominate the screen.
*   **The Micro-Label:** Use `label-sm` (9dp - 11dp) in uppercase with light letter spacing for metadata and unit descriptors (e.g., "DEGREES", "m/s").
*   **Instructional Body:** `body-md` (14dp) for feedback and analysis descriptions.
*   **Titles:** All titles (18dp) must be weight 500. Avoid 700+ weights to prevent the UI from looking "heavy" or "cluttered."

## 4. Elevation & Depth: Tonal Layering
Since shadows and gradients are strictly forbidden, depth is created through **Tonal Layering** and **Asymmetry**.

*   **The Layering Principle:** Stack `surface-container` tiers. A `#141824` card on a `#0B0F1A` background provides a subtle, sophisticated lift.
*   **The "Ghost Border" Fallback:** If a divider is essential for accessibility, use a 1px border at 15% opacity of the `#2A3045` token. It should be barely felt, not seen.
*   **Flat Overlays:** For modal states, use a solid color overlay with 80% opacity of the Background color (`#0B0F1A`). This maintains the "Dark Mode Only" ethos while focusing the user's attention.

## 5. Components

### Buttons & Interaction
*   **Primary Action:** Background `#185FA5`, Text `#FFFFFF`, Radius `13dp`. No shadows. High contrast is the only "active" state indicator.
*   **Secondary/Outlined:** Background `Transparent`, Border `1.8dp` of `#2A3045`, Radius `13dp`.
*   **Inputs:** Background `#161C2A`, Radius `10dp`. The border should only highlight in Primary Blue when focused.

### Technical Data Cards
*   **Radius:** Always `13dp`. 
*   **Composition:** Use an asymmetrical layout. Place the large metric (48dp) in the top right and the descriptive label in the bottom left. This breaks the standard "centered" card look and feels like a custom dashboard.
*   **Dividers:** Forbid divider lines within cards. Use 16dp or 24dp vertical white space to separate data points.

### Biomechanical Icons
*   **Stroke:** Strictly `1.8dp`.
*   **Style:** Outline only. Never use filled icons unless they represent an "active" navigation state in the footer.

### Bottom Navigation
*   **Height:** Fixed `64dp`.
*   **Visual Style:** A solid `#141824` bar. Icons should be centered with a subtle `label-sm` (9dp) indicator below. No top-border; use a subtle background shift from the app base to define its position.

## 6. Do's and Don'ts

### Do:
*   **Use Asymmetry:** Place labels and values in non-traditional grid positions to create an editorial feel.
*   **Embrace High Contrast:** Use the Primary Blue against the Dark Navy to draw the eye immediately to the most important metric.
*   **Prioritize Typography:** Let the size of the numbers tell the story. A 48dp number needs no "box" around it to be important.

### Don't:
*   **No Gradients:** Do not use "subtle" gradients to "add life." The life comes from the crispness of the flat colors.
*   **No Shadows:** Even a 2% opacity shadow is a violation of the "Strict Flat" rule. Use color contrast for separation.
*   **No Rounded Corners < 10dp:** Avoid "sharp" 2dp or 4dp corners. Stick to the `13dp` and `10dp` rules to keep the UI feeling modern and approachable.
*   **No Pure White:** Use `#DFE2F2` (on-surface) for text to prevent eye strain in this "Dark Mode Only" environment.