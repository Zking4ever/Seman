# Motion and Interactions

Considered transitions, with signature motion that carries the personality: shimmer, float.

- Default to 200ms transitions (51% of measured ones).
- Ease with ease.
- Animate color, transform, opacity, filter; avoid animating layout.
- Looping motion is slow and steady (several seconds per cycle), never frantic.
- Turn every loop and decorative animation off under prefers-reduced-motion, as the site does.

## Signature motion

The animations that make this site feel like itself. Recreate the behaviour with your own elements and content; the keyframes are the measured reference.

### Shimmer

A highlight sweeps across every 2s. It starts when its state changes (opened, selected, shown), on blocks.

```css
@keyframes shimmer { 0% { background-position: -200% 0px; } 100% { background-position: 200% 0px; } }
.shimmer { animation: shimmer 2000ms ease infinite; }
```

### Float

Drifts gently up and down every 112s. It runs on its own, on blocks.

```css
@keyframes marquee-scroll-left { 0% { transform: translate3d(0%, 0px, 0px); } 100% { transform: translate3d(-100%, 0px, 0px); } }
.marquee-scroll-left { animation: marquee-scroll-left 112000ms linear infinite; }
```

### Entrance

Arrives with a fade and slide over 400ms. It starts when its state changes (opened, selected, shown).

```css
@keyframes subgroupEntrance { 0% { opacity: 0; transform: translateX(-1rem); } 100% { opacity: 1; transform: translateX(0px); } }
.subgroupEntrance { animation: subgroupEntrance 400ms ease both; }
```

## Interactions

- **Hover** changes text colour (47% of hover rules), background colour (27% of hover rules), border (20% of hover rules), shadow (13% of hover rules), opacity (11% of hover rules), underline (6% of hover rules). Things rarely move on hover; they change colour.

Animations started by people or state:

- `shimmer`: shimmer, 2000ms ease, starts when its state changes (opened, selected, shown).
- `marquee-scroll-right`: enter, 0ms ease, starts when its state changes (opened, selected, shown).
- `subgroupEntrance`: enter, 400ms ease, starts when its state changes (opened, selected, shown).

## Measurements

- Durations: 200ms (51%), 300ms (17%), 100ms (15%), 400ms (8%), 600ms (4%)
- Easings: `ease`, `cubic-bezier(0.4, 0, 0.2, 1)`, `linear`
- Animated properties: color, transform, opacity, filter, border-color, width, background-color, background

The site turns its motion off under `prefers-reduced-motion: reduce`. Do the same: every looping or decorative animation stops, and state changes happen instantly.
