---
name: Warm Vanguard
colors:
  surface: '#fff8f6'
  surface-dim: '#f9d1c8'
  surface-bright: '#fff8f6'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#fff0ed'
  surface-container: '#ffe9e4'
  surface-container-high: '#ffe2db'
  surface-container-highest: '#ffdad2'
  on-surface: '#2b1611'
  on-surface-variant: '#504442'
  inverse-surface: '#432a25'
  inverse-on-surface: '#ffede9'
  outline: '#827472'
  outline-variant: '#d3c3c0'
  surface-tint: '#745853'
  primary: '#271310'
  on-primary: '#ffffff'
  primary-container: '#3e2723'
  on-primary-container: '#ae8d87'
  inverse-primary: '#e3beb8'
  secondary: '#b12d00'
  on-secondary: '#ffffff'
  secondary-container: '#fe5e2f'
  on-secondary-container: '#581200'
  tertiary: '#27130b'
  on-tertiary: '#ffffff'
  tertiary-container: '#3e271e'
  on-tertiary-container: '#ae8d81'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffdad4'
  primary-fixed-dim: '#e3beb8'
  on-primary-fixed: '#2b1613'
  on-primary-fixed-variant: '#5b403c'
  secondary-fixed: '#ffdbd1'
  secondary-fixed-dim: '#ffb5a0'
  on-secondary-fixed: '#3b0900'
  on-secondary-fixed-variant: '#872000'
  tertiary-fixed: '#ffdbce'
  tertiary-fixed-dim: '#e4beb2'
  on-tertiary-fixed: '#2b160f'
  on-tertiary-fixed-variant: '#5b4137'
  background: '#fff8f6'
  on-background: '#2b1611'
  surface-variant: '#ffdad2'
typography:
  headline-xl:
    fontFamily: Space Grotesk
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 48px
    letterSpacing: -0.03em
  headline-xl-mobile:
    fontFamily: Space Grotesk
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 38px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Space Grotesk
    fontSize: 30px
    fontWeight: '600'
    lineHeight: 36px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Space Grotesk
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 30px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Space Grotesk
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 26px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 15px
    fontWeight: '400'
    lineHeight: 22px
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
  label-lg:
    fontFamily: Space Grotesk
    fontSize: 15px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.02em
  label-md:
    fontFamily: Space Grotesk
    fontSize: 13px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.03em
  label-sm:
    fontFamily: Space Grotesk
    fontSize: 11px
    fontWeight: '700'
    lineHeight: 14px
    letterSpacing: 0.05em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-mobile: 0.75rem
  margin: 1.5rem
  margin-mobile: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2.5rem
---

## Brand & Style

This design system establishes an atmosphere of grounded reassurance, uncompromising clarity, and rapid operational agency tailored for women's personal safety. By pairing deep, decadent chocolate tones with an immaculate pure white backdrop, the UI eliminates the sterile, clinical panic of conventional safety applications in favor of an authoritative, comforting, and premium lifestyle aesthetic. The interface must communicate unwavering vigilance while remaining approachable and discreet during everyday transit.

The stylistic language blends **High-Contrast Minimalism** with **Warm Editorial Modernism**:
- Pure, uncompromised canvas whites guarantee immediate legibility in variable lighting conditions, high glare, or high-stress contexts.
- Rich cocoa and roasted espresso elements establish structure, boundaries, and visual weight, imparting warmth and dignity without sacrificing authority.
- Vital alert vectors leverage hyper-visible amber-coral tones strictly reserved for safety-critical states, SOS triggers, and live emergency telemetry.
- Micro-interactions are decisive, instantaneous, and physically affirming, offering zero cognitive friction during urgent interactions.

## Colors

The palette is engineered around high functional contrast, tactile warmth, and distinct urgency tiers.

- **Primary Canvas & Surfaces (`#FFFFFF`):** Absolute white. Used universally for backgrounds, floating functional cards, and modal sheets to maximize ambient light readability and crisp component separation.
- **Primary Chocolate (`#3E2723`):** Deep roasted cocoa bean. Serves as the principal structural color for major typography, essential icon paths, primary CTA fills, and navigation headers. Evokes grounding, confidence, and deliberate control.
- **Secondary Alert / Emergency (`#D84315`):** Hyper-vigilant burnt coral/deep amber. Held strictly in reserve for high-urgency triggers: panic activations, active route deviations, urgent notifications, and direct contact dispatchers. It must never be used casually for decorative accents.
- **Warm Cocoa Highlight (`#8D6E63`):** Mid-tone roasted taupe. Applied to secondary controls, selected chip backgrounds, progress track accents, and auxiliary textual metadata.
- **Structural Neutral (`#4E342E`):** Supporting espresso tone used for secondary body typography, subtle dividers, and inactive borders to maintain strong accessibility compliance without resorting to sterile, cool grays.

## Typography

The typographic system utilizes a deliberate pairing: **Space Grotesk** for structured, tech-forward, high-clarity headlines and labels, combined with **Plus Jakarta Sans** for warm, human, and highly legible body text.

- **Headlines & Metric Readouts (Space Grotesk):** Provides immediate structural impact and functional geometry. At large scales, its distinctive terminals convey modernity and decisive tech capability, ideal for live tracking statistics, location titles, and status reports.
- **Body & Continuous Reading (Plus Jakarta Sans):** Offers generous x-height and open counters. It softens the technological crispness of Space Grotesk, offering emotional comfort and effortless scanning under physical motion or stress.
- **Labels, Badges, & Action Prompts (Space Grotesk):** Set with deliberate positive tracking (`letterSpacing`) to prevent optical collapse when rendered over saturated chocolate or coral button states.

## Layout & Spacing

The layout model is anchored to a mobile-first, 4-column responsive grid that cleanly scales to 8 columns on tablets and 12 columns on wide surfaces. 

- **Canvas Density & Safe Zones:** Given the physical urgency of a safety app, interactive touchpoints must observe an expanded target size (minimum 48×48px) with strict isolation gaps. Margins compress slightly on smaller devices to preserve horizontal card space, but gutters maintain comfortable breathing room to prevent erroneous taps.
- **Card-Centric Modularity:** All functional content units (trusted contacts, quick alerts, breadcrumb trails, ambient status monitors) are wrapped in self-contained white cards. Layout blocks stack vertically using predictable spacing increments (`space-md` for standard proximity, `space-lg` for thematic shifts).
- **Sticky Safety Anchors:** Emergency SOS controls occupy fixed, thumb-accessible safe zones at the viewport base, detached from scrollable canvases.

## Elevation & Depth

To maintain a crisp, pure white aesthetic without muddy or dark gray shadows, depth is achieved through **warm chocolate-tinted ambient glows** and **low-contrast hair-thin boundary lines**.

- **Level 0 (Flat Ground):** Pure `#FFFFFF` base canvas.
- **Level 1 (Resting Cards & Interactive Modules):** Pure `#FFFFFF` fill supported by a 1px structural boundary in `#3E2723` at 8% opacity (`rgba(62, 39, 35, 0.08)`), combined with a gentle warm ambient shadow: `0 4px 20px -2px rgba(62, 39, 35, 0.06)`. This delineates white-on-white surfaces naturally without stark grays.
- **Level 2 (Hover, Active Trays, & Action Panels):** Enhanced elevation using `0 12px 32px -4px rgba(62, 39, 35, 0.12)`. Applied to active route guidance modals, bottom sheets, and expanded contact lists.
- **Level 3 (Urgent Modals & Emergency Overlays):** Prominent elevated state with `0 24px 48px -8px rgba(216, 67, 21, 0.22)`. Carries a distinct warm coral halo to telegraph an active emergency event or dispatch state across peripheral vision.

## Shapes

The design uses a friendly, approachable, yet modern curvature profile (`roundedness: 2`).

- **Containers & Cards:** Styled with `rounded-lg` (16px / 1rem) corners, balancing modern geometry with organic softness to evoke reassurance rather than rigid, utilitarian starkness.
- **Buttons & Chips:** Standard interactive elements utilize `rounded` (8px / 0.5rem), providing crisp, defined edges for fast recognition.
- **Primary SOS Actuators & Floating Badges:** SOS panic triggers break standard container geometry to use full pill or circular profiles (`rounded-full`), accentuating their role as immediate, instinctive physical touch targets.

## Components

### Buttons & SOS Controls
- **SOS Panic Trigger:** A circular or pill-shaped component utilizing `#D84315` as its base fill, featuring high-contrast white text (`#FFFFFF`) in `label-lg`. In primed states, it emits an animated, pulsing dual ring in `rgba(216, 67, 21, 0.25)` to indicate high alert. Hold-to-activate thresholds require a continuous 3-second radial progress fill.
- **Primary Action Buttons:** Filled with deep chocolate (`#3E2723`), with crisp `#FFFFFF` labels. Designed with a minimum height of 52px for rapid, confident tapping.
- **Secondary Actions:** White cards styled with a 1.5px border in `#8D6E63` and text set in `#3E2723`. On press, fills to `rgba(141, 110, 99, 0.1)`.

### Cards & Telemetry Displays
- **Standard Card:** Crisp pure white (`#FFFFFF`) surface, 16px corner radius, defined by a 1px border (`rgba(62, 39, 35, 0.08)`) and ambient cocoa shadow. Inside, section titles use Space Grotesk in `#3E2723`, while secondary supporting details use Plus Jakarta Sans in `#4E342E`.
- **Live Status Card:** Displays active route safety, battery level sharing, and GPS telemetry. Features a left-hand vertical accent bar (4px width) colored in `#8D6E63` for nominal tracking, switching to `#D84315` if a route anomaly is detected.

### Chips & Filters
- **Status Badges & Category Chips:** Pill-shaped, minimal containers. Unselected chips feature a pure white fill with a 1px `#8D6E63` outline and text in `#4E342E`. Selected chips switch to a solid `#3E2723` background with pure white typography.
- **Live Status Chip:** Embedded with a blinking dot indicator (green for verified safe zone, `#D84315` for alert triggered).

### Input Fields & Search Bars
- **Text Inputs:** Pure white background inset with a solid 1.5px boundary in `#8D6E63` (40% opacity). On focus, the border transitions smoothly to `#3E2723` at 100% opacity with a subtle warm glow (`0 0 0 3px rgba(62, 39, 35, 0.1)`). Placeholder text is rendered in `#8D6E63`.
- **Emergency Address Input:** Features a dedicated shortcut to instantly pin home, safe zones, or dispatch hubs.

### Lists & Contact Tiles
- **Guardian Contact Rows:** Pure white items separated by hairline rules in `rgba(62, 39, 35, 0.06)`. Each row highlights user presence status, battery telemetry of the trusted contact, and a direct 1-tap call button finished in `#3E2723`.
- **Checkboxes & Radios:** Rounded selection boxes utilizing a 2px stroke in `#3E2723`. When checked, they fill with `#3E2723` displaying a crisp white vector checkmark. Critical warning toggles employ `#D84315`.