# Walkthrough: how the page is built and how it moves

One part per top-level section, top to bottom, as measured at 1440 px. Sizes are CSS pixels; colours are as computed. Every file named here is in this folder. How things move and behave (scrolling, page changes, the menu, hovers, clicks), step by step, is in `reference/motion/README.md`.

## 01 · nav

- **Box:** 1440×63 px, starting 0 px from the top. Background rgb(255, 255, 255), text rgb(51, 57, 67).
- **Layout:** flex row of 2, gap normal 32px, normal/normal.
- **Type:** Cera pro 400 16px/25.6px · Cera pro 400 14px/21px · Cera pro 500 16px/22.4px · Cera pro 500 12px/19.2px · Cera pro 500 15px/18.75px (family weight size/line-height, most text first).
- **Inside:** 29 buttons, 163 links, 49 drawings.
- **Look:** `reference/sections/01-nav.jpg` and its anatomy `reference/sections/01-nav.anatomy.jpg`.
- **Markup:** `reference/sections/01-nav.html`.
- **Motion:**
  - CSS `subgroupEntrance` 0.4s ease ×1 on 36 elements (e.g. `div.nav_link-bg > div.nav_dropdown-inner > div.container-large > div.nav_subgroup-grid > div.nav_dropdown-subgroup.is-products:nth-of-type(1)`, staggered: 0.3s, 0.4s, 0s, 0.5s)
  - script writes `height` on `div.nav_layout:nth-of-type(2) > div.nav_body:nth-of-type(2) > div.nav_menu-desktop:nth-of-type(1) > div.nav_dropdown-desktop:nth-of-type(1) > div#dropdown-body-j6nm6enxw:nth-of-type(1)` 8 times over 17568 ms (on load): from `0px` to `0px`
  - scripts add `.is-active`, `.is-hovered`, `.is-scrolled` to 3 elements as the page scrolls (first at scrollY 0)
- **Hover:** `a:hover` changes outline; `.button:hover` changes border-color, background; `.button.stroke:hover` changes border-color, background, color; `.nav_text-cta:hover` changes color; `.nav_link-block:hover` changes background; `.nav_lang-button:hover` changes border-color, background; `.nav_lang-option:hover` changes background; `.nav_link-block:hover` changes background; `.um-wrapper .um-btn:hover` changes background; `.um-wrapper .um-link:hover` changes color.
- **Control states:** `reference/components/01-button.jpg` (button button#languageButton: rest, hover, focus).
- **Control states:** `reference/components/02-nav-link.jpg` (nav-link a.nav_text-cta.mr-20: rest, hover, focus).

## 02 · hero

- **Box:** 1440×900 px, starting 0 px from the top. Background rgb(255, 255, 255), text rgb(51, 57, 67).
- **Layout:** flex row of 2, gap 64px 7%, normal/center.
- **Type:** Cera pro 400 16px/25.6px · Cera Pro 400 16px/25.6px · Cera pro 500 16px/21.328px · Cera Pro 700 28px/37.8px · Cera Pro 500 12px/15.6px (family weight size/line-height, most text first).
- **Inside:** 1 heading, 1 paragraph, 10 buttons, 48 links, 38 pictures, 4 drawings.
- **Look:** `reference/sections/02-hero.jpg` and its anatomy `reference/sections/02-hero.anatomy.jpg`.
- **Markup:** `reference/sections/02-hero.html`.
- **Pictures:** `reference/assets/images/059-logo-light-mode.svg`.
- **Motion:**
  - CSS `marquee-scroll-left` 112s linear infinite on 1 element (e.g. `div > div.logo-proof_component > div.logo-proof_body > div.logo-proof_frame > div.logo-proof_track`)
  - choreography: 34 elements (div) animate `transform` starting 17084–17084 ms after load together, each for about 8870 ms
  - script writes `transform` on `div.home-hero_lower:nth-of-type(2) > div.section_subsection > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -921.391px)` to `translate(-195px, -972.391px)`
  - script writes `transform` on `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(1) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(1491.73px, -920.391px)` to `translate(1576.34px, -971.391px)`
  - script writes `transform` on `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(2) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(1334.75px, -920.391px)` to `translate(1419.36px, -971.391px)`
  - script writes `transform` on `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(3) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(1180.17px, -920.391px)` to `translate(1264.78px, -971.391px)`
  - script writes `transform` on `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(4) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(915.982px, -920.391px)` to `translate(1000.59px, -971.391px)`
  - script writes `transform` on `div.logos_list-wrapper.w-dyn-list > div.logos_list.w-dyn-items > div.logos_list-item.w-dyn-item:nth-of-type(5) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(676.607px, -920.391px)` to `translate(761.215px, -971.391px)`
  - and 32 more recorded tracks (motion.json `recorded`)
  - scripts add `.is-active` to 34 elements as the page scrolls (first at scrollY 7835)
- **Hover:** `a:hover` changes outline; `.button_inner:hover` changes border-color, background; `.button_inner:hover:where(.w-variant-d48270a8-f2f2-b695-37d3-cb29f491e18d)` changes border-color, background, color; `.hc-agent:hover` changes border-color, background; `.hc-agent.is-soon:hover` changes border-color, background; `& .text-link_component:not(:has([data-arrow-hover="False"])):hover .is-icon` changes transform; `& .logos_list-item:has(a):hover` changes something; `.hc-dot-btn:hover` changes opacity.

## 03 · news

- **Box:** 1440×858 px, starting 900 px from the top. Background rgb(255, 255, 255), text rgb(51, 57, 67).
- **Layout:** flex row of 7, gap normal, normal/normal.
- **Type:** Cera pro 700 36px/46.8px · Cera pro 500 14px/14px · Cera pro 500 16px/21.328px · Cera pro 400 20px/32px · Cera pro 700 56px/70px (family weight size/line-height, most text first).
- **Inside:** 1 heading, 1 paragraph, 9 buttons, 14 links, 7 pictures, 2 drawings.
- **Look:** `reference/sections/03-news.jpg` and its anatomy `reference/sections/03-news.anatomy.jpg`.
- **Markup:** `reference/sections/03-news.html`.
- **Drawings:** `reference/assets/svg/001-icon-news.svg` (icon, 12×21, ×4).
- **Motion:**
  - choreography: 25 elements (div) animate `transform` starting 4207–17084 ms after load, about 12877 ms apart, each for about 8870 ms
  - choreography: 9 elements (div) animate `opacity` starting 4207–4207 ms after load together, each for about 5986 ms
  - script writes `transform` on `div.section_home-news:nth-of-type(2) > div.section_subsection:nth-of-type(2) > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -1365.39px)` to `translate(-195px, -1416.39px)`
  - script writes `transform` on `div#swiper-wrapper-0356fe3ad3be579b > div.swiper-slide.swiper-slide-active:nth-of-type(3) > div.grid-system_cell:nth-of-type(2) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(-334px, -1365.39px)` to `translate(-434px, -1416.39px)`
  - script writes `transform` on `div.swiper.swiper-initialized > div#swiper-wrapper-0356fe3ad3be579b > div.swiper-slide.swiper-slide-active:nth-of-type(3) > div.border-highlight_component:nth-of-type(3) > div` 112 times over 8870 ms (on load): from `translate(-335px, -1366.39px)` to `translate(-435px, -1417.39px)`
  - script writes `transform` on `div#swiper-wrapper-0356fe3ad3be579b > div.swiper-slide.swiper-slide-next:nth-of-type(4) > div.grid-system_cell:nth-of-type(2) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(-1366.07px, -1401.54px)` to `translate(-1466.07px, -1452.54px)`
  - script writes `transform` on `div.swiper.swiper-initialized > div#swiper-wrapper-0356fe3ad3be579b > div.swiper-slide.swiper-slide-next:nth-of-type(4) > div.border-highlight_component:nth-of-type(3) > div` 112 times over 8870 ms (on load): from `translate(-1295px, -1366.39px)` to `translate(-1395px, -1417.39px)`
  - script writes `transform` on `div#swiper-wrapper-0356fe3ad3be579b > div.swiper-slide:nth-of-type(5) > div.grid-system_cell:nth-of-type(2) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(-2326.07px, -1401.54px)` to `translate(-2426.07px, -1452.54px)`
  - and 28 more recorded tracks (motion.json `recorded`)
  - scripts add `.swiper-backface-hidden`, `.swiper-pagination-bullets`, `.swiper-pagination-horizontal`, `.is-active` to 21 elements as the page scrolls (first at scrollY 0)
- **Film:** `reference/motion/films/01-scripted-news.jpg` (Scripted div: 2424 moving parts (opacity, transform); it is `div.page-wrapper:nth-of-type(1) > main.main > div.section_home-news:nth-of-type(2)` in the markup; frames captioned with ms).
- **Hover:** `a:hover` changes outline; `.swiper-button:hover` changes border-color; `.swiper-controls_bullet:hover` changes border-color; `& .text-link_component:not(:has([data-arrow-hover="False"])):hover .is-icon` changes transform; `& .swiper-slide:hover` changes opacity; `.overlay-image-card_component:hover` changes something.

## 04 · div

- **Box:** 1440×1052 px, starting 1758 px from the top. Background rgb(255, 255, 255), text rgb(51, 57, 67).
- **Layout:** flex row of 4, gap normal, normal/normal.
- **Type:** Cera pro 400 20px/32px · Cera pro 500 18px/23.994px · Cera pro 700 56px/70px (family weight size/line-height, most text first).
- **Inside:** 1 heading, 1 paragraph, 1 link.
- **Look:** `reference/sections/04-div.jpg` and its anatomy `reference/sections/04-div.anatomy.jpg`.
- **Markup:** `reference/sections/04-div.html`.
- **Motion:**
  - choreography: 8 elements (div) animate `transform` starting 4207–17084 ms after load, about 12877 ms apart, each for about 8870 ms
  - choreography: 3 elements (div) animate `opacity` starting 4207–4207 ms after load together, each for about 5986 ms
  - script writes `transform` on `div.section_home-embed:nth-of-type(3) > div.section_subsection:nth-of-type(2) > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -2273.88px)` to `translate(-195px, -2324.88px)`
  - script writes `transform` on `div.section_subsection:nth-of-type(2) > div.container_component:nth-of-type(2) > div.vertical-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-143px, -2273.88px)` to `translate(-243px, -2324.88px)`
  - script writes `transform` on `div.grid-system_component > div.grid-system_layout > div.grid-system_cell > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(-142px, -2272.88px)` to `translate(-242px, -2323.88px)`
  - script writes `transform` on `div.section_subsection:nth-of-type(2) > div.container_component:nth-of-type(2) > div.vertical-rail:nth-of-type(3) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-1486px, -2273.88px)` to `translate(-1586px, -2324.88px)`
  - script writes `transform` on `div.section_home-embed:nth-of-type(3) > div.section_subsection:nth-of-type(2) > div.horizontal-rail:nth-of-type(3) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -2960.88px)` to `translate(-195px, -3011.88px)`
  - script writes `opacity` on `div.section-header_copy-group > div.section-header_footer:nth-of-type(3) > div.copy-group_footer.text-size-regular > div > div.link-group_component` 11 times over 6284 ms (on load): from `0` to `1`
  - and 5 more recorded tracks (motion.json `recorded`)
  - scripts add `.is-active` to 2 elements as the page scrolls (first at scrollY 7835)
- **Film:** `reference/motion/films/02-scripted-div.jpg` (Scripted div: 50 moving parts (transform); it is `div.page-wrapper:nth-of-type(1) > main.main > div.section_home-embed:nth-of-type(3) > div.section_subsection:nth-of-type(2)` in the markup; frames captioned with ms).
- **Hover:** `a:hover` changes outline; `& .text-link_component:not(:has([data-arrow-hover="False"])):hover .is-icon` changes transform.

## 05 · div

- **Box:** 1440×5089 px, starting 2811 px from the top. Background rgb(255, 255, 255), text rgb(51, 57, 67).
- **Layout:** flex row of 2, gap 7%, normal/center.
- **Type:** Cera pro 400 20px/32px · Cera pro 700 46px/57.5px · Cera pro 500 19px/25.327px · Cera pro 700 56px/70px (family weight size/line-height, most text first).
- **Inside:** 7 headings, 1 paragraph, 7 links, 6 pictures.
- **Look:** `reference/sections/05-div.jpg` and its anatomy `reference/sections/05-div.anatomy.jpg`.
- **Markup:** `reference/sections/05-div.html`.
- **Motion:**
  - choreography: 27 elements (div) animate `transform` starting 4207–17084 ms after load, about 12877 ms apart, each for about 6284 ms
  - choreography: 15 elements (div) animate `opacity` starting 4207–4560 ms after load, about 353 ms apart, each for about 6012 ms
  - script writes `transform` on `div:nth-of-type(1) > div.section_subsection:nth-of-type(2) > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -3351.88px)` to `translate(-195px, -3402.88px)`
  - script writes `transform` on `div.content-block_component:nth-of-type(1) > div.content-block_connector:nth-of-type(2) > div.content-block_connector-part.is-top:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-479px, -3798.09px)` to `translate(-579px, -3849.09px)`
  - script writes `transform` on `div.content-block_component:nth-of-type(1) > div.content-block_connector:nth-of-type(2) > div.content-block_connector-part.is-bottom:nth-of-type(2) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-815px, -4224.31px)` to `translate(-915px, -4275.31px)`
  - script writes `transform` on `div.content-block_component:nth-of-type(2) > div.content-block_connector:nth-of-type(2) > div.content-block_connector-part.is-top:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-815px, -4332.31px)` to `translate(-915px, -4383.31px)`
  - script writes `transform` on `div.content-block_component:nth-of-type(2) > div.content-block_connector:nth-of-type(2) > div.content-block_connector-part.is-bottom:nth-of-type(2) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-479px, -4902.31px)` to `translate(-579px, -4953.31px)`
  - script writes `transform` on `div.content-block_component:nth-of-type(3) > div.content-block_connector:nth-of-type(2) > div.content-block_connector-part.is-top:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-479px, -5010.31px)` to `translate(-579px, -5061.31px)`
  - and 36 more recorded tracks (motion.json `recorded`)
- **Hover:** `a:hover` changes outline; `& .text-link_component:not(:has([data-arrow-hover="False"])):hover .is-icon` changes transform.

## 06 · div

- **Box:** 1440×1059 px, starting 7900 px from the top. Background rgb(255, 255, 255), text rgb(51, 57, 67).
- **Layout:** flex row of 8, gap 12px, normal/center.
- **Type:** Cera pro 400 18px/28.8px · Cera pro 700 36px/46.8px · Cera pro 500 18px/23.994px · Cera pro 400 20px/32px · Cera pro 500 18px/28.8px (family weight size/line-height, most text first).
- **Inside:** 13 headings, 7 paragraphs, 6 buttons, 7 links, 6 pictures.
- **Markup:** `reference/sections/06-div.html`.
- **Motion:**
  - choreography: 8 elements (div) animate `transform` starting 17084–17084 ms after load together, each for about 8870 ms
  - script writes `transform` on `div > div.section_subsection:nth-of-type(1) > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -8050.91px)` to `translate(-195px, -8101.91px)`
  - script writes `transform` on `div.container_slot > div.pill-tabs_tabs > div.pill-tabs_pill > div.border-highlight_component:nth-of-type(2) > div` 112 times over 8870 ms (on load): from `translate(-272.656px, -8396.91px)` to `translate(-372.656px, -8447.91px)`
  - script writes `transform` on `div.pill-tabs_body:nth-of-type(2) > div.section_subsection > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -8559.7px)` to `translate(-195px, -8610.7px)`
  - script writes `transform` on `div.section_subsection > div.container_component:nth-of-type(2) > div.vertical-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-143px, -8559.7px)` to `translate(-243px, -8610.7px)`
  - script writes `transform` on `div > div.container_component > div.vertical-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-143px, -8559.7px)` to `translate(-243px, -8610.7px)`
  - script writes `transform` on `div.grid-system_component > div.grid-system_layout > div.grid-system_cell > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(-142px, -8558.7px)` to `translate(-242px, -8609.7px)`
  - and 2 more recorded tracks (motion.json `recorded`)
  - scripts add `.is-active` to 1 element as the page scrolls (first at scrollY 0)
- **Hover:** `a:hover` changes outline; `& .text-link_component:not(:has([data-arrow-hover="False"])):hover .is-icon` changes transform.

## 07 · div

- **Box:** 1440×902 px, starting 8959 px from the top. Background rgb(255, 255, 255), text rgb(51, 57, 67).
- **Layout:** grid, 2 columns (701.875px 561.5px), gap normal 6%.
- **Type:** Cera pro 700 36px/46.8px · Cera pro 500 16px/21.328px · Cera pro 400 20px/32px · Cera pro 500 14px/14px · Cera pro 500 18px/23.994px (family weight size/line-height, most text first).
- **Inside:** 1 heading, 1 paragraph, 11 buttons, 19 links, 18 pictures, 2 drawings.
- **Markup:** `reference/sections/07-div.html`.
- **Motion:**
  - CSS `shimmer` 2s ease infinite on 3 elements (e.g. `div.overlay-image-card_foreground:nth-of-type(2) > div.overlay-image-card_upper:nth-of-type(1) > div.logo_cell > div.logo_grayscale > div.icon_component::before`)
  - choreography: 21 elements (div) animate `transform` starting 17084–17084 ms after load together, each for about 8870 ms
  - script writes `transform` on `div.section_home-customer-stories:nth-of-type(6) > div.section_subsection:nth-of-type(1) > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -9109.88px)` to `translate(-195px, -9160.88px)`
  - script writes `transform` on `div.section_home-customer-stories:nth-of-type(6) > div.section_subsection:nth-of-type(2) > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -9468.36px)` to `translate(-195px, -9519.36px)`
  - script writes `transform` on `div.swiper-wrapper > div.swiper-slide.swiper-slide-active:nth-of-type(3) > div.grid-system_cell:nth-of-type(2) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(-142px, -9468.36px)` to `translate(-242px, -9519.36px)`
  - script writes `transform` on `div.swiper.swiper-initialized > div.swiper-wrapper > div.swiper-slide.swiper-slide-active:nth-of-type(3) > div.border-highlight_component:nth-of-type(3) > div` 112 times over 8870 ms (on load): from `translate(-143px, -9469.36px)` to `translate(-243px, -9520.36px)`
  - script writes `transform` on `div.swiper-wrapper > div.swiper-slide.swiper-slide-next:nth-of-type(4) > div.grid-system_cell:nth-of-type(2) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(-864.475px, -9504.51px)` to `translate(-964.475px, -9555.51px)`
  - script writes `transform` on `div.swiper.swiper-initialized > div.swiper-wrapper > div.swiper-slide.swiper-slide-next:nth-of-type(4) > div.border-highlight_component:nth-of-type(3) > div` 112 times over 8870 ms (on load): from `translate(-815px, -9469.36px)` to `translate(-915px, -9520.36px)`
  - and 15 more recorded tracks (motion.json `recorded`)
  - scripts add `.swiper-backface-hidden`, `.swiper-pagination-bullets`, `.swiper-pagination-horizontal`, `.is-active` to 5 elements as the page scrolls (first at scrollY 0)
- **Hover:** `a:hover` changes outline; `.swiper-button:hover` changes border-color; `.swiper-controls_bullet:hover` changes border-color; `& .text-link_component:not(:has([data-arrow-hover="False"])):hover .is-icon` changes transform; `& .swiper-slide:hover` changes opacity; `.overlay-image-card_component[data-initial-background-hide="True"]:hover .overlay-image-card_background` changes opacity; `.overlay-image-card_component:hover` changes something.

## 08 · div

- **Box:** 1440×3377 px, starting 9861 px from the top. Background rgb(255, 255, 255), text rgb(51, 57, 67).
- **Layout:** flex row of 2, gap 7%, normal/center.
- **Type:** Cera pro 400 20px/32px · Cera pro 700 46px/57.5px · Cera pro 500 19px/25.327px · Cera pro 700 56px/70px (family weight size/line-height, most text first).
- **Inside:** 5 headings, 4 links, 4 pictures.
- **Markup:** `reference/sections/08-div.html`.
- **Motion:**
  - choreography: 10 elements (div) animate `transform` starting 4207–17084 ms after load, about 12877 ms apart, each for about 8870 ms
  - script writes `transform` on `div:nth-of-type(1) > div.section_subsection:nth-of-type(2) > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -10370.4px)` to `translate(-195px, -10421.4px)`
  - script writes `transform` on `div.content-block_component:nth-of-type(1) > div.content-block_connector:nth-of-type(2) > div.content-block_connector-part.is-top:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-479px, -10729.4px)` to `translate(-579px, -10780.4px)`
  - script writes `transform` on `div.content-block_component:nth-of-type(1) > div.content-block_connector:nth-of-type(2) > div.content-block_connector-part.is-bottom:nth-of-type(2) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-815px, -11068.4px)` to `translate(-915px, -11119.4px)`
  - script writes `transform` on `div.content-block_component:nth-of-type(2) > div.content-block_connector:nth-of-type(2) > div.content-block_connector-part.is-top:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-815px, -11176.4px)` to `translate(-915px, -11227.4px)`
  - script writes `transform` on `div.content-block_component:nth-of-type(2) > div.content-block_connector:nth-of-type(2) > div.content-block_connector-part.is-bottom:nth-of-type(2) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-479px, -11885.1px)` to `translate(-579px, -11936.1px)`
  - script writes `transform` on `div.content-block_component:nth-of-type(3) > div.content-block_connector:nth-of-type(2) > div.content-block_connector-part.is-top:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-479px, -11993.1px)` to `translate(-579px, -12044.1px)`
  - and 5 more recorded tracks (motion.json `recorded`)
- **Hover:** `a:hover` changes outline; `& .text-link_component:not(:has([data-arrow-hover="False"])):hover .is-icon` changes transform.

## 09 · div

- **Box:** 1440×835 px, starting 13238 px from the top. Background rgb(255, 255, 255), text rgb(51, 57, 67).
- **Layout:** flex row of 3, gap normal, normal/normal.
- **Type:** Cera pro 400 16px/25.6px · Cera pro 400 20px/32px · Cera pro 700 28px/37.8px · Cera pro 500 16px/21.328px · Cera pro 700 56px/70px (family weight size/line-height, most text first).
- **Inside:** 7 headings, 12 links.
- **Markup:** `reference/sections/09-div.html`.
- **Motion:**
  - choreography: 14 elements (div) animate `transform` starting 4207–17084 ms after load, about 12877 ms apart, each for about 8870 ms
  - choreography: 4 elements (div) animate `opacity` starting 4207–4207 ms after load together, each for about 11164 ms
  - script writes `transform` on `div > div.section_subsection:nth-of-type(1) > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -13389.4px)` to `translate(-195px, -13440.4px)`
  - script writes `transform` on `div > div.section_subsection:nth-of-type(2) > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -13723.4px)` to `translate(-195px, -13774.4px)`
  - script writes `transform` on `div.section_subsection:nth-of-type(2) > div.container_component:nth-of-type(2) > div.vertical-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-143px, -13723.4px)` to `translate(-243px, -13774.4px)`
  - script writes `transform` on `div.display-contents > div.grid-system_copy-group:nth-of-type(1) > div.grid-system_cell:nth-of-type(1) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(-142px, -13722.4px)` to `translate(-242px, -13773.4px)`
  - script writes `transform` on `div.display-contents > div.grid-system_copy-group:nth-of-type(2) > div.grid-system_cell:nth-of-type(1) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(-478.25px, -13722.4px)` to `translate(-578.25px, -13773.4px)`
  - script writes `transform` on `div.display-contents > div.grid-system_copy-group:nth-of-type(3) > div.grid-system_cell:nth-of-type(1) > div.border-highlight_component:nth-of-type(4) > div` 112 times over 8870 ms (on load): from `translate(-814.5px, -13722.4px)` to `translate(-914.5px, -13773.4px)`
  - and 12 more recorded tracks (motion.json `recorded`)
- **Hover:** `a:hover` changes outline; `& .text-link_component:not(:has([data-arrow-hover="False"])):hover .is-icon` changes transform; `:has(> .link-overlay_component[data-passthrough-hover="True"]:hover) :is(a) .is-icon` changes transform.

## 10 · div

- **Box:** 1440×679 px, starting 14073 px from the top. Background rgb(255, 255, 255), text rgb(51, 57, 67).
- **Layout:** flex row of 3, gap 22.5px, center/center.
- **Type:** Cera pro 400 20px/32px · Cera pro 500 18px/23.994px · Cera pro 700 56px/70px (family weight size/line-height, most text first).
- **Inside:** 1 heading, 1 paragraph, 2 buttons, 2 links.
- **Markup:** `reference/sections/10-div.html`.
- **Motion:**
  - choreography: 12 elements (div) animate `transform` starting 4207–17084 ms after load, about 12877 ms apart, each for about 8870 ms
  - choreography: 3 elements (div) animate `opacity` starting 4207–4207 ms after load together, each for about 11051 ms
  - script writes `transform` on `div.section_cta > div.section_shell > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -14224.1px)` to `translate(-195px, -14275.1px)`
  - script writes `transform` on `div.section_padding:nth-of-type(2) > div.container_component > div.vertical-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-143px, -14224.1px)` to `translate(-243px, -14275.1px)`
  - script writes `transform` on `div.section_padding:nth-of-type(2) > div.container_component > div.vertical-rail:nth-of-type(3) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-1486px, -14224.1px)` to `translate(-1586px, -14275.1px)`
  - script writes `transform` on `div:nth-of-type(3) > div.section_subsection > div.horizontal-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -14352.1px)` to `translate(-195px, -14403.1px)`
  - script writes `transform` on `div.section_subsection > div.container_component:nth-of-type(2) > div.vertical-rail:nth-of-type(1) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-143px, -14352.1px)` to `translate(-243px, -14403.1px)`
  - script writes `transform` on `div.section_subsection > div.container_component:nth-of-type(2) > div.vertical-rail:nth-of-type(3) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-1486px, -14352.1px)` to `translate(-1586px, -14403.1px)`
  - and 9 more recorded tracks (motion.json `recorded`)
- **Hover:** `a:hover` changes outline; `.button_inner:hover` changes border-color, background; `.button_inner:hover:where(.w-variant-d48270a8-f2f2-b695-37d3-cb29f491e18d)` changes border-color, background, color.

## 11 · footer

- **Box:** 1440×770 px, starting 14752 px from the top. Background rgb(255, 255, 255), text rgb(51, 57, 67).
- **Layout:** grid, 5 columns (168.719px 477.125px 168.719px 168.719px 168.719px), gap 48px.
- **Type:** Cera pro 400 16px/25.6px · Cera pro 400 15px/21px · monospace 400 14px/22.4px · Cera pro 400 14px/20px · Cera pro 700 14px/18px (family weight size/line-height, most text first).
- **Inside:** 1 heading, 1 paragraph, 3 buttons, 68 links, 8 drawings.
- **Markup:** `reference/sections/11-footer.html`.
- **Motion:**
  - script writes `transform` on `div.page-wrapper:nth-of-type(1) > footer.footer_component > div.horizontal-rail:nth-of-type(2) > div.border-highlight_component > div` 112 times over 8870 ms (on load): from `translate(-95px, -14903.4px)` to `translate(-195px, -14954.4px)`
- **Hover:** `a:hover` changes outline; `.footer_link:hover` changes color; `.footer_link.is-main:hover` changes color; `.modal_close-button:hover` changes opacity; `.footer_social-link:hover` changes color; `.button_inner:hover` changes border-color, background; `#ot-sdk-btn.ot-sdk-show-settings:hover` changes color, background.

## 12 · onetrust-consent-sdk

- **Box:** 1440×214 px, starting 15522 px from the top. Background rgb(255, 255, 255), text rgb(51, 57, 67).
- **Layout:** flex row of 2, gap 32px, normal/normal.
- **Type:** Cera pro 400 14px/21px · Cera pro 400 16px/24px · Cera pro 400 16px/25.6px · Cera pro 500 16px/16px · Cera pro 700 16px/24px (family weight size/line-height, most text first).
- **Inside:** 8 headings, 5 paragraphs, 16 buttons, 2 links, 2 pictures, 4 drawings, 8 fields.
- **Markup:** `reference/sections/12-onetrust-consent-sdk.html`.
- **Motion:**
  - CSS `onetrust-fade-in` 0.4s ease-in-out ×1 on 2 elements (e.g. `div#onetrust-consent-sdk:nth-of-type(3) > div.onetrust-pc-dark-filter.ot-hide:nth-of-type(1)`)
  - scripts add `.ot-buttons-fw` to 1 element as the page scrolls (first at scrollY 0)
- **Hover:** `a:hover` changes outline; `#onetrust-pc-sdk .ot-pc-footer-logo a:hover` changes color; `#onetrust-pc-sdk button.ot-link-btn:hover` changes text-decoration, opacity; `#onetrust-pc-sdk a:hover` changes color, text-decoration; `#onetrust-banner-sdk :not(.ot-leg-btn-container):not(.ot-confirm-dialog-buttons) > button:not(.ot-link-btn):hover` changes color, border-color, opacity; `#onetrust-pc-sdk :not(.ot-leg-btn-container):not(.ot-confirm-dialog-buttons) > button:not(.ot-link-btn):hover` changes color, border-color, opacity; `#onetrust-pc-btn-handler:hover` changes opacity, border-color, color; `#onetrust-reject-all-handler:hover` changes opacity, border-color, color; `.ot-pc-refuse-all-handler:hover` changes opacity, border-color, color; `.save-preference-btn-handler.onetrust-close-btn-handler:hover` changes opacity, border-color, color.
