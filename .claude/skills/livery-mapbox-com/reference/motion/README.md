# How it moves, step by step

Every animation and behaviour found on the page, as recipes: what starts it, which element, which property from what to what, for how long, on which curve, in what order. Times are from the moment the trigger happens. Build them one at a time and check each against its film (frames captioned with their time, or with the scroll position).

Measured at 1440 px on www.mapbox.com. Values in `code` are exactly as the browser reported them.

## The page's motion language

- **Curves:** `ease` (43×), `linear` (2×), `ease-in-out` (2×), `ease-out` (1×).
- **Durations:** 400 ms, 600 ms, 1000 ms, 2000 ms, 7000 ms, 112000 ms.

## When the page scrolls

### 1. Classes and attributes the scroll switches

- `div.page-wrapper:nth-of-type(1) > div.nav_component:nth-of-type(2) > nav.nav_navbar.color-mode-light` classes `+is-scrolled`, 18 ms after the scroll.
- **In the code:** `reference/scripts/16-inline.js` line 2 (`nav_component`); `reference/scripts/14-inline.js` line 4 (`nav_navbar`); `reference/scripts/16-inline.js` line 3 (`nav_navbar`).

## Moving scenes (filmed)

### 2. Scripted div: 2424 moving parts (opacity, transform)

- **Film:** `reference/motion/films/01-scripted-news.jpg` (captions are ms).
- **Element:** `div.page-wrapper:nth-of-type(1) > main.main > div.section_home-news:nth-of-type(2)` in section `03-news`.
- **In the code:** `reference/scripts/03-otautoblock.js` at character 90667 (`main`: `r":null},{"Tag":"https://www.mapbox.com/developers#main","CategoryId":["C0002"],"Vendor":null},{"Tag":"https://player.vi`); `reference/scripts/13-otbannersdk.js` at character 252879 (`main`: `).show(),S("#onetrust-pc-sdk #close-pc-btn-handler.main").show(),S("#onetrust-pc-sdk "+T.P_Vendor_List).addClass("ot-hid`).

### 3. Scripted div: 50 moving parts (transform)

- **Film:** `reference/motion/films/02-scripted-div.jpg` (captions are ms).
- **Element:** `div.page-wrapper:nth-of-type(1) > main.main > div.section_home-embed:nth-of-type(3) > div.section_subsection:nth-of-type(2)` in section `04-div`.

### 4. The phone menu (`a#menu` at 390 px)

- **In order:**
  1. 8 ms: `fieldset` `disabled` set to ``
  1. 49 ms: `div.home-hero_lower:nth-of-type(2) > div.section_subsection > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` `transform` `(unset)` → `translate(-9999px, -9999px)`
  1. 49 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(1) > div.border-highlight_component:nth-of-type(4) > div` `transform` `(unset)` → `translate(-9999px, -9999px)`
  1. 49 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(2) > div.border-highlight_component:nth-of-type(4) > div` `transform` `(unset)` → `translate(-9999px, -9999px)`
  1. 49 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(3) > div.border-highlight_component:nth-of-type(4) > div` `transform` `(unset)` → `translate(-9999px, -9999px)`
  1. 49 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(4) > div.border-highlight_component:nth-of-type(4) > div` `transform` `(unset)` → `translate(-9999px, -9999px)`
  1. 49 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(5) > div.border-highlight_component:nth-of-type(4) > div` `transform` `(unset)` → `translate(-9999px, -9999px)`
  1. 49 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(6) > div.border-highlight_component:nth-of-type(4) > div` `transform` `(unset)` → `translate(-9999px, -9999px)`
  1. 49 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(7) > div.border-highlight_component:nth-of-type(2) > div` `transform` `(unset)` → `translate(-9999px, -9999px)`
  1. 49 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(8) > div.border-highlight_component:nth-of-type(2) > div` `transform` `(unset)` → `translate(-9999px, -9999px)`
- **Animations that ran:**
  - 0 ms: `div > div > button.hc-dot-btn.is-active > span.hc-dot-fill` CSS transition on `width`, 7000 ms, `linear` (width: 0% → 100%)
  - 665 ms: `div.logo_showcase > div.logo_cell > div.logo_grayscale > div.icon_component` CSS transition on `opacity`, 1000 ms, `ease-out` (opacity: 1 → 0)
  - 667 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-active > div.grid-system_cell` CSS transition on `transform`, 600 ms, `ease` (transform: scale(0.85) → none)
  - 667 ms: `button#tab-0-0 > div.pill-tabs_tab-heading` CSS transition on `color`, 400 ms, `ease` (color: rgb(86, 97, 113) → rgb(14, 16, 18))
  - 667 ms: `div#swiper-wrapper-d2afda8f34cb86df > div.swiper-slide.swiper-slide-active > div.grid-system_cell` CSS transition on `transform`, 600 ms, `ease` (transform: scale(0.85) → none)
  - 667 ms: `div.w-dyn-items > div.w-dyn-item > div.overlay-image-card_component > div.overlay-image-card_background` CSS transition on `opacity`, 400 ms, `ease` (opacity: 0 → 1)
- **Film:** `reference/motion/menu.jpg`.

## Hovering (what scripts do; CSS hover rules are in styles.css)

### 5. Hovering `div.hc-cta-row`

- 18 ms: `div.page-wrapper:nth-of-type(1) > div.nav_component:nth-of-type(2) > nav.nav_navbar.color-mode-light` classes `-is-hovered`
- 71 ms: `div.home-hero_lower:nth-of-type(2) > div.section_subsection > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` `transform` `translate(209px, -515.391px)` → `translate(595px, -350.391px)` (25 steps)
- 71 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(9) > div.border-highlight_component:nth-of-type(2) > div` `transform` `translate(237.665px, -514.391px)` → `translate(623.665px, -349.391px)` (25 steps)
- 71 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(10) > div.border-highlight_component:nth-of-type(2) > div` `transform` `translate(-10.5222px, -514.391px)` → `translate(375.478px, -349.391px)` (25 steps)
- 71 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(11) > div.border-highlight_component:nth-of-type(4) > div` `transform` `translate(-320.303px, -514.391px)` → `translate(65.6965px, -349.391px)` (25 steps)
- 71 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(12) > div.border-highlight_component:nth-of-type(2) > div` `transform` `translate(-554.882px, -514.391px)` → `translate(-168.882px, -349.391px)` (25 steps)
- 18245 ms: `div.section_home-news > div.section_subsection > div.horizontal-rail > div.border-highlight_component` CSS transition on `opacity`, 1000 ms, `ease` (opacity: 1 → 0)
- 18245 ms: `div#swiper-wrapper-a3c994e662df1892 > div.swiper-slide.swiper-slide-prev > div.grid-system_cell > div.border-highlight_component` CSS transition on `opacity`, 1000 ms, `ease` (opacity: 1 → 0)
- 18245 ms: `div#swiper-wrapper-a3c994e662df1892 > div.swiper-slide.swiper-slide-prev > div.border-highlight_component` CSS transition on `opacity`, 1000 ms, `ease` (opacity: 1 → 0)
- 18245 ms: `div#swiper-wrapper-a3c994e662df1892 > div.swiper-slide.swiper-slide-active > div.grid-system_cell > div.border-highlight_component` CSS transition on `opacity`, 1000 ms, `ease` (opacity: 1 → 0)
- 18245 ms: `div#swiper-wrapper-a3c994e662df1892 > div.swiper-slide.swiper-slide-active > div.border-highlight_component` CSS transition on `opacity`, 1000 ms, `ease` (opacity: 1 → 0)
- 18245 ms: `div#swiper-wrapper-a3c994e662df1892 > div.swiper-slide.swiper-slide-next > div.grid-system_cell > div.border-highlight_component` CSS transition on `opacity`, 1000 ms, `ease` (opacity: 1 → 0)
- 18245 ms: `div#swiper-wrapper-a3c994e662df1892 > div.swiper-slide.swiper-slide-next > div.border-highlight_component` CSS transition on `opacity`, 1000 ms, `ease` (opacity: 1 → 0)
- 18245 ms: `div > div.swiper-carousel_component > div.swiper-carousel_upper > div.border-highlight_component` CSS transition on `opacity`, 1000 ms, `ease` (opacity: 1 → 0)
- 18428 ms: `div > div > button.hc-dot-btn.is-active > span.hc-dot-fill` CSS transition on `width`, 7000 ms, `linear` (width: 0% → 100%)
- **Film:** `reference/motion/hovers/01-div-hc-cta-row.jpg`.
- **In the code:** `reference/scripts/16-inline.js` line 2 (`nav_component`); `reference/scripts/14-inline.js` line 4 (`nav_navbar`); `reference/scripts/16-inline.js` line 3 (`nav_navbar`).

### 6. Hovering `a.hc-agent.w-inline-block`

- 10 ms: `div.page-wrapper:nth-of-type(1) > div.nav_component:nth-of-type(2) > nav.nav_navbar.color-mode-light` classes `-is-hovered`
- 46 ms: `div.home-hero_lower:nth-of-type(2) > div.section_subsection > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` `transform` `translate(220px, -536.391px)` → `translate(664px, -333.391px)` (28 steps)
- 46 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(9) > div.border-highlight_component:nth-of-type(2) > div` `transform` `translate(340.146px, -535.391px)` → `translate(784.146px, -332.391px)` (28 steps)
- 46 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(10) > div.border-highlight_component:nth-of-type(2) > div` `transform` `translate(91.9583px, -535.391px)` → `translate(535.958px, -332.391px)` (28 steps)
- 46 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(11) > div.border-highlight_component:nth-of-type(4) > div` `transform` `translate(-217.823px, -535.391px)` → `translate(226.177px, -332.391px)` (28 steps)
- 46 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(12) > div.border-highlight_component:nth-of-type(2) > div` `transform` `translate(-452.401px, -535.391px)` → `translate(-8.40112px, -332.391px)` (28 steps)
- 18437 ms: `div > div > button.hc-dot-btn.is-active > span.hc-dot-fill` CSS transition on `width`, 7000 ms, `linear` (width: 0% → 100%)
- 21570 ms: `div > div.hc-cta-row > div.hc-agents > a.hc-agent.w-inline-block` CSS transition on `backgroundColor`, 200 ms, `ease` (backgroundColor: rgb(247, 249, 252) → rgb(239, 247, 255))
- 21570 ms: `div > div.hc-cta-row > div.hc-agents > a.hc-agent.w-inline-block` CSS transition on `borderBottomColor`, 200 ms, `ease` (borderBottomColor: rgb(213, 218, 226) → rgb(0, 122, 252))
- 21571 ms: `div > div.hc-cta-row > div.hc-agents > a.hc-agent.w-inline-block` CSS transition on `borderLeftColor`, 200 ms, `ease` (borderLeftColor: rgb(213, 218, 226) → rgb(0, 122, 252))
- 21571 ms: `div > div.hc-cta-row > div.hc-agents > a.hc-agent.w-inline-block` CSS transition on `borderRightColor`, 200 ms, `ease` (borderRightColor: rgb(213, 218, 226) → rgb(0, 122, 252))
- 21571 ms: `div > div.hc-cta-row > div.hc-agents > a.hc-agent.w-inline-block` CSS transition on `borderTopColor`, 200 ms, `ease` (borderTopColor: rgb(213, 218, 226) → rgb(0, 122, 252))
- **Film:** `reference/motion/hovers/02-a-hc-agent-w-inline-bloc.jpg`.
- **In the code:** `reference/scripts/16-inline.js` line 2 (`nav_component`); `reference/scripts/14-inline.js` line 4 (`nav_navbar`); `reference/scripts/16-inline.js` line 3 (`nav_navbar`).

### 7. Hovering `button.hc-agent`

- 2 ms: `div.home-hero_lower:nth-of-type(2) > div.section_subsection > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` `transform` `translate(316px, -506.391px)` → `translate(1018px, -340.391px)` (24 steps)
- 2 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(9) > div.border-highlight_component:nth-of-type(2) > div` `transform` `translate(528.721px, -505.391px)` → `translate(1230.72px, -339.391px)` (24 steps)
- 2 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(10) > div.border-highlight_component:nth-of-type(2) > div` `transform` `translate(280.533px, -505.391px)` → `translate(982.533px, -339.391px)` (24 steps)
- 2 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(11) > div.border-highlight_component:nth-of-type(4) > div` `transform` `translate(-29.2478px, -505.391px)` → `translate(672.752px, -339.391px)` (24 steps)
- 2 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(12) > div.border-highlight_component:nth-of-type(2) > div` `transform` `translate(-263.826px, -505.391px)` → `translate(438.174px, -339.391px)` (24 steps)
- 2 ms: `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(13) > div.border-highlight_component:nth-of-type(4) > div` `transform` `translate(-504.81px, -505.391px)` → `translate(197.19px, -339.391px)` (24 steps)
- 18447 ms: `div > div > button.hc-dot-btn.is-active > span.hc-dot-fill` CSS transition on `width`, 7000 ms, `linear` (width: 0% → 100%)
- 24447 ms: `div > div.hc-cta-row > div.hc-agents > button.hc-agent` CSS transition on `backgroundColor`, 200 ms, `ease` (backgroundColor: rgb(247, 249, 252) → rgb(239, 247, 255))
- 24447 ms: `div > div.hc-cta-row > div.hc-agents > button.hc-agent` CSS transition on `borderBottomColor`, 200 ms, `ease` (borderBottomColor: rgb(213, 218, 226) → rgb(0, 122, 252))
- 24447 ms: `div > div.hc-cta-row > div.hc-agents > button.hc-agent` CSS transition on `borderLeftColor`, 200 ms, `ease` (borderLeftColor: rgb(213, 218, 226) → rgb(0, 122, 252))
- 24447 ms: `div > div.hc-cta-row > div.hc-agents > button.hc-agent` CSS transition on `borderRightColor`, 200 ms, `ease` (borderRightColor: rgb(213, 218, 226) → rgb(0, 122, 252))
- 24447 ms: `div > div.hc-cta-row > div.hc-agents > button.hc-agent` CSS transition on `borderTopColor`, 200 ms, `ease` (borderTopColor: rgb(213, 218, 226) → rgb(0, 122, 252))
- **Film:** `reference/motion/hovers/03-button-hc-agent.jpg`.

## Clicking (accordions, tabs, switches, carousels)

### 8. Clicking `go to slide 1` opens

- 11 ms: `div.page-wrapper:nth-of-type(1) > div.modal_component:nth-of-type(3)` classes `-is-open`
- 11 ms: `div.page-wrapper:nth-of-type(1) > div.modal_component:nth-of-type(3)` `aria-expanded` set to `false`
- 11 ms: `body` `overflow` `hidden` → `(unset)`
- 87 ms: `main.main > div.section_home-news:nth-of-type(2) > div.section_subsection:nth-of-type(2) > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component` classes `+is-active`
- 87 ms: `div.section_home-news:nth-of-type(2) > div.section_subsection:nth-of-type(2) > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` `transform` `translate(-9999px, -9999px)` → `translate(396px, 149.609px)` (3 steps)
- 87 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-active:nth-of-type(3) > div.grid-system_cell:nth-of-type(2) > div.border-highlight_component:nth-of-type(4)` classes `+is-active`
- 87 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-active:nth-of-type(3) > div.grid-system_cell:nth-of-type(2) > div.border-highlight_component:nth-of-type(4) > div` `transform` `translate(-9999px, -9999px)` → `translate(157px, 149.609px)` (3 steps)
- 87 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-active:nth-of-type(3) > div.border-highlight_component:nth-of-type(3)` classes `+is-active`
- 10983 ms: `div.page-wrapper > div.modal_component > div.modal_background.is-dark` CSS transition on `opacity`, 250 ms, `ease` (opacity: 1 → 0)
- 10983 ms: `div.page-wrapper > div.modal_component > div.modal_background.is-dark` CSS transition on `visibility`, 250 ms, `ease` (visibility: visible → hidden)
- 10983 ms: `div.page-wrapper > div.modal_component > div.modal_foreground` CSS transition on `opacity`, 250 ms, `ease` (opacity: 1 → 0)
- 10983 ms: `div.page-wrapper > div.modal_component > div.modal_foreground` CSS transition on `visibility`, 250 ms, `ease` (visibility: visible → hidden)
- 11159 ms: `div.section_home-news > div.section_subsection > div.horizontal-rail > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 11159 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-prev > div.grid-system_cell > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 11159 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-prev > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 11159 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-active > div.grid-system_cell > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 11159 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-active > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 11161 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-next > div.grid-system_cell > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 11161 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-next > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 11161 ms: `div > div.swiper-carousel_component > div.swiper-carousel_upper > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- **Clicking again** puts it back the same way.
- **Before and after:** `reference/motion/clicks/01-go-to-slide-1.jpg`.

### 9. Clicking `previous slide` moves the carousel

- 14 ms: `div#swiper-wrapper-9a7522e7b5d25c2c` `transition-duration` set to `0ms`
- 14 ms: `div#swiper-wrapper-9a7522e7b5d25c2c` `transition-delay` set to `0ms`
- 14 ms: `div#swiper-wrapper-9a7522e7b5d25c2c` `transform` `translate3d(-1920px, 0px, 0px)` → `translate3d(-960px, 0px, 0px)`
- 14 ms: `div.container_component > div.container_slot > div.swiper_controls > div.swiper-controls_pagination.swiper-pagination-clickable:nth-of-type(1) > button.swiper-controls_bullet:nth-of-type(1)` classes `-is-active`
- 14 ms: `div.container_component > div.container_slot > div.swiper_controls > div.swiper-controls_pagination.swiper-pagination-clickable:nth-of-type(1) > button.swiper-controls_bullet.is-active:nth-of-type(7)` classes `+is-active`
- 14 ms: `div.container_component > div.container_slot > div.swiper_controls > div.swiper-controls_pagination.swiper-pagination-clickable:nth-of-type(1) > button.swiper-controls_bullet:nth-of-type(1)` `role` set to `button`
- 14 ms: `div.container_component > div.container_slot > div.swiper_controls > div.swiper-controls_pagination.swiper-pagination-clickable:nth-of-type(1) > button.swiper-controls_bullet:nth-of-type(1)` `aria-label` set to `Go to slide 1`
- 14 ms: `div.container_component > div.container_slot > div.swiper_controls > div.swiper-controls_pagination.swiper-pagination-clickable:nth-of-type(1) > button.swiper-controls_bullet:nth-of-type(1)` `aria-current` set to ``
- 18014 ms: `div.section_home-news > div.section_subsection > div.horizontal-rail > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 18014 ms: `div#swiper-wrapper-9a7522e7b5d25c2c` CSS transition on `transform`, 600 ms, `ease` (transform: translate3d(-1920px, 0px, 0px) → translate3d(-960px, 0px, 0px))
- 18014 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-active > div.grid-system_cell` CSS transition on `transform`, 600 ms, `ease` (transform: scale(0.85) → none)
- 18014 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-active > div.grid-system_cell > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 18014 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-active > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 18014 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-next > div.grid-system_cell` CSS transition on `transform`, 600 ms, `ease` (transform: none → scale(0.85))
- 18014 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-next > div.grid-system_cell > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 18014 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-next > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 18014 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide > div.grid-system_cell > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 18014 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 18014 ms: `div > div.swiper-carousel_component > div.swiper-carousel_upper > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 18014 ms: `div.container_slot > div.swiper_controls > div.swiper-controls_pagination.swiper-pagination-clickable > button.swiper-controls_bullet` CSS transition on `borderBottomColor`, 200 ms, `ease` (borderBottomColor: rgb(51, 57, 67) → rgb(200, 206, 216))
- **Clicking again** puts it back the same way.
- **Before and after:** `reference/motion/clicks/02-previous-slide.jpg`.

### 10. Clicking `next slide` moves the carousel

- 17 ms: `div#swiper-wrapper-9a7522e7b5d25c2c` `transition-duration` set to `0ms`
- 17 ms: `div#swiper-wrapper-9a7522e7b5d25c2c` `transition-delay` set to `0ms`
- 17 ms: `div#swiper-wrapper-9a7522e7b5d25c2c` `transform` `translate3d(-960px, 0px, 0px)` → `translate3d(-1920px, 0px, 0px)`
- 17 ms: `div.container_component > div.container_slot > div.swiper_controls > div.swiper-controls_pagination.swiper-pagination-clickable:nth-of-type(1) > button.swiper-controls_bullet:nth-of-type(6)` classes `-is-active`
- 17 ms: `div.container_component > div.container_slot > div.swiper_controls > div.swiper-controls_pagination.swiper-pagination-clickable:nth-of-type(1) > button.swiper-controls_bullet.is-active:nth-of-type(7)` classes `+is-active`
- 17 ms: `div.container_component > div.container_slot > div.swiper_controls > div.swiper-controls_pagination.swiper-pagination-clickable:nth-of-type(1) > button.swiper-controls_bullet:nth-of-type(1)` `role` set to `button`
- 17 ms: `div.container_component > div.container_slot > div.swiper_controls > div.swiper-controls_pagination.swiper-pagination-clickable:nth-of-type(1) > button.swiper-controls_bullet:nth-of-type(1)` `aria-label` set to `Go to slide 1`
- 17 ms: `div.container_component > div.container_slot > div.swiper_controls > div.swiper-controls_pagination.swiper-pagination-clickable:nth-of-type(1) > button.swiper-controls_bullet:nth-of-type(2)` `role` set to `button`
- 22400 ms: `div.section_home-news > div.section_subsection > div.horizontal-rail > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 22400 ms: `div#swiper-wrapper-9a7522e7b5d25c2c` CSS transition on `transform`, 600 ms, `ease` (transform: translate3d(-960px, 0px, 0px) → translate3d(-1920px, 0px, 0px))
- 22400 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide > div.grid-system_cell > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 22400 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 22400 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-prev > div.grid-system_cell` CSS transition on `transform`, 600 ms, `ease` (transform: none → scale(0.85))
- 22400 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-prev > div.grid-system_cell > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 22400 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-prev > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 22400 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-active > div.grid-system_cell` CSS transition on `transform`, 600 ms, `ease` (transform: scale(0.85) → none)
- 22400 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-active > div.grid-system_cell > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 22400 ms: `div#swiper-wrapper-9a7522e7b5d25c2c > div.swiper-slide.swiper-slide-active > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 22400 ms: `div > div.swiper-carousel_component > div.swiper-carousel_upper > div.border-highlight_component.is-active` CSS transition on `opacity`, 150 ms, `ease` (opacity: 0 → 1)
- 22400 ms: `div.container_slot > div.swiper_controls > div.swiper-controls_pagination.swiper-pagination-clickable > button.swiper-controls_bullet` CSS transition on `borderBottomColor`, 200 ms, `ease` (borderBottomColor: rgb(51, 57, 67) → rgb(200, 206, 216))
- **Clicking again** puts it back the same way.
- **Before and after:** `reference/motion/clicks/03-next-slide.jpg`.

## Following the pointer

### 11. `div.home-hero_lower:nth-of-type(2) > div.section_subsection > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component.is-active > div` answers to the pointer

- `transform` `translate(-9999px, -9999px)` → `translate(492px, 65.6094px)` over 67 frames, easing 0.123 a frame.

### 12. `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(9) > div.border-highlight_component.is-active:nth-of-type(2) > div` answers to the pointer

- `transform` `translate(-9999px, -9999px)` → `translate(401.795px, 66.6094px)` over 67 frames, easing 0.123 a frame.

### 13. `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(10) > div.border-highlight_component.is-active:nth-of-type(2) > div` answers to the pointer

- `transform` `translate(-9999px, -9999px)` → `translate(153.608px, 66.6094px)` over 67 frames, easing 0.123 a frame.

### 14. `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(11) > div.border-highlight_component.is-active:nth-of-type(4) > div` answers to the pointer

- `transform` `translate(-9999px, -9999px)` → `translate(-156.174px, 66.6094px)` over 67 frames, easing 0.123 a frame.

### 15. `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(12) > div.border-highlight_component.is-active:nth-of-type(2) > div` answers to the pointer

- `transform` `translate(-9999px, -9999px)` → `translate(-390.752px, 66.6094px)` over 67 frames, easing 0.123 a frame.

### 16. `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(13) > div.border-highlight_component.is-active:nth-of-type(4) > div` answers to the pointer

- `transform` `translate(-9999px, -9999px)` → `translate(-631.736px, 66.6094px)` over 67 frames, easing 0.123 a frame.

## CSS animations (rules and @keyframes in styles.css)

- `div.nav_link-bg > div.nav_dropdown-inner > div.container-large > div.nav_subgroup-grid > div.nav_dropdown-subgroup.is-products:nth-of-type(1)`: `subgroupEntrance` 0.4s `ease`, delay 0.3s.
- `div.nav_link-bg > div.nav_dropdown-inner > div.container-large > div.nav_subgroup-grid > div.nav_tab-panes:nth-of-type(2)`: `subgroupEntrance` 0.4s `ease`, delay 0.4s.
- `div.nav_tab-panes:nth-of-type(2) > div.nav_tab-pane.is-1:nth-of-type(1) > div.nav_tab-pane-body:nth-of-type(2) > div.nav_subgroup-grid > div.nav_dropdown-subgroup`: `subgroupEntrance` 0.4s `ease`.
- `div.nav_tab-panes:nth-of-type(2) > div.nav_tab-pane.is-2:nth-of-type(2) > div.nav_tab-pane-body:nth-of-type(2) > div.nav_subgroup-grid > div.nav_dropdown-subgroup`: `subgroupEntrance` 0.4s `ease`.
- `div.nav_tab-panes:nth-of-type(2) > div.nav_tab-pane.is-3:nth-of-type(3) > div.nav_tab-pane-body:nth-of-type(2) > div.nav_subgroup-grid > div.nav_dropdown-subgroup`: `subgroupEntrance` 0.4s `ease`.
- `div.nav_tab-panes:nth-of-type(2) > div.nav_tab-pane.is-4:nth-of-type(4) > div.nav_tab-pane-body:nth-of-type(2) > div.nav_subgroup-grid > div.nav_dropdown-subgroup`: `subgroupEntrance` 0.4s `ease`.
- `div.nav_tab-panes:nth-of-type(2) > div.nav_tab-pane.is-5:nth-of-type(5) > div.nav_tab-pane-body:nth-of-type(2) > div.nav_subgroup-grid > div.nav_dropdown-subgroup`: `subgroupEntrance` 0.4s `ease`.
- `div.nav_tab-panes:nth-of-type(2) > div.nav_tab-pane.is-6:nth-of-type(6) > div.nav_tab-pane-body:nth-of-type(2) > div.nav_subgroup-grid > div.nav_dropdown-subgroup`: `subgroupEntrance` 0.4s `ease`.
- `div.nav_link-bg > div.nav_dropdown-inner > div.container-large > div.nav_subgroup-grid > div.nav_dropdown-subgroup`: `subgroupEntrance` 0.4s `ease`, delay 0.3s.
- `div.nav_link-bg > div.nav_dropdown-inner > div.container-large > div.nav_subgroup-grid > div.nav_dropdown-subgroup.is-documentation:nth-of-type(1)`: `subgroupEntrance` 0.4s `ease`, delay 0.3s.
- `div.nav_link-bg > div.nav_dropdown-inner > div.container-large > div.nav_subgroup-grid > div.nav_dropdown-subgroup:nth-of-type(2)`: `subgroupEntrance` 0.4s `ease`, delay 0.4s.
- `div.nav_link-bg > div.nav_dropdown-inner > div.container-large > div.nav_subgroup-grid > div.nav_dropdown-subgroup:nth-of-type(3)`: `subgroupEntrance` 0.4s `ease`, delay 0.5s.

## The page's own code

The scripts the page ran are in `reference/scripts/` (20 files), so you can read exactly how each effect is made. Don't paste them in whole: rebuild each effect in the project's own code, following the recipe and the source together.

Not tried: navigation: cdpSession.send: Protocol error (Page.captureScreenshot): Not attached to an active page.
