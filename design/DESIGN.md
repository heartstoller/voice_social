# Design System Strategy: Precision Simplicity

## 1. Overview & Creative North Star
The Creative North Star for this design system is **"The Clinical Atelier."** 

This system moves away from the flat, sterile nature of modern SaaS and leans into the tactile, high-precision world of professional studio equipment and medical laboratory gear. It is an exploration of "White-on-White" depth, where the interface isn't just a screen, but a physical object carved from high-grade polymers and frosted glass.

We break the "template" look by using **intentional asymmetry** and **tonal layering**. Elements are not merely placed; they are "milled" into the interface or "floated" above it. The aesthetic relies on the tension between the organic softness of Inter and the mathematical, technical rigidity of Space Grotesk.

## 2. Color & Surface Architecture
The palette is a study in monochromatic nuance. We avoid the "starkness" of pure digital white in favor of a laboratory-grade spectrum of cool grays and crisp highlights.

### The "No-Line" Rule
**Explicit Instruction:** Designers are prohibited from using 1px solid borders to define sections. Boundaries must be established through background color shifts. A section should be defined by transitioning from `surface` (#f8f9fa) to `surface-container-low` (#f1f4f6). This creates a "molded" look rather than a "drawn" one.

### Surface Hierarchy & Nesting
Treat the UI as a physical assembly.
*   **Base Layer:** `surface` (#f8f9fa).
*   **Recessed "Wells":** Use `surface-container-high` (#e3e9ec) with a subtle `inner-shadow` to create areas where content feels "dropped into" the hardware.
*   **Elevated "Plates":** Use `surface-container-lowest` (#ffffff) to represent floating panels or interactive surfaces.

### The "Glass & Gradient" Rule
To achieve the premium "Teenage Engineering" feel, utilize Glassmorphism for floating navigation and overlays. Use `surface-container-lowest` at 70% opacity with a `20px backdrop-blur`. Main CTAs should not be flat; use a subtle linear gradient from `primary` (#00677f) to `primary-fixed-dim` (#8ae0ff) to simulate the glow of a high-end LED indicator.

## 3. Typography
The typography system is designed to look like technical documentation on a high-end monitor.

*   **Display & Headline (Space Grotesk):** These are your "Machine Specs." Use these for high-impact, technical headers. The wide apertures and geometric construction convey precision.
*   **Body & Title (Inter):** These are your "User Instructions." Inter provides the necessary legibility and human touch to balance the technicality of the headlines.
*   **Label (Space Grotesk):** Small, all-caps labels are used for data points and status indicators, mimicking the etched text found on studio hardware.

**Hierarchy Strategy:** Use extreme scale contrast. A `display-lg` headline should sit near a `label-sm` metadata point to create an editorial, high-end feel.

## 4. Elevation & Depth
In this system, depth is the primary communicator of function. We use **Tonal Layering** instead of structural lines.

*   **The Layering Principle:** Stack `surface-container-lowest` (#ffffff) cards onto a `surface-container-low` (#f1f4f6) background. This creates a "paper-on-metal" effect that is visible yet soft.
*   **Ambient Shadows:** For floating elements (like the pill navigation), use an "extra-diffused" shadow: `0px 20px 40px rgba(43, 52, 55, 0.06)`. The shadow is a tinted version of `on-surface` to ensure it feels like a natural light occlusion.
*   **The "Ghost Border":** If containment is strictly required for accessibility, use `outline-variant` (#abb3b7) at **15% opacity**. This provides a hint of an edge without breaking the "Precision Simplicity" aesthetic.
*   **Skeuomorphic Wells:** To create a "recessed" input or content area, apply a subtle inner shadow: `inset 0px 2px 4px rgba(0, 0, 0, 0.03)`.

## 5. Components

### Pill Navigation (Floating)
Navigation should be a floating "pill" shaped container. Use `surface-container-lowest` with a high backdrop-blur. Active states are indicated by a `primary` (#00677f) dot or a crisp cyan (#00D1FF) glow.

### Buttons
*   **Primary:** A "physical" button. Slightly rounded (`md` - 0.375rem). Gradient background from `primary` to `primary-dim`. 
*   **Secondary:** White-on-white. `surface-container-lowest` background with a subtle 1px "Ghost Border" and a soft outer glow on hover.
*   **Tertiary:** Pure text using `label-md` in `primary`, with no container.

### Input Fields
Inputs should look like "wells." Use `surface-container-highest` (#dbe4e7) with a subtle inner shadow. When active, the "etched" border glows with a 1px `inverse-primary` (#00cffc) stroke.

### Cards & Lists
**Strict Rule:** No dividers. Separate list items using 12px of vertical white space from the spacing scale. For cards, use background color shifts (e.g., `surface-container-low` for the card body and `surface-container-lowest` for an internal header).

### Technical Indicators (New Component)
Small, circular "LED" indicators using `inverse-primary` for "On/Active" and `surface-dim` for "Off/Inactive." These should have a `5px` soft glow (bloom) to simulate real hardware light.

## 6. Do's and Don'ts

### Do
*   **Do** use asymmetrical layouts where one column is significantly wider than the other to create an editorial feel.
*   **Do** utilize `surface-bright` for highlights to make the UI feel "backlit."
*   **Do** treat white space as a functional material. Large gutters signify premium quality.

### Don't
*   **Don't** use 100% black (#000000). Always use `on-surface` (#2b3437) for text to maintain the "laboratory" softness.
*   **Don't** use sharp corners. Stick strictly to the **0.25rem (DEFAULT)** to **0.75rem (xl)** roundedness scale to keep the "molded plastic" feel.
*   **Don't** use traditional "Drop Shadows" on buttons. Use tonal shifts or glows instead.