/*
Navbar Hover & Scroll Effects Script:
Manages color mode switching on desktop hover and scroll/hover state classes
for .nav_navbar. Uses is-scrolled and is-hovered classes so CSS can control
transparency, borders, and other styles.

- data-color-style="transparent" should be set in HTML and left alone by JS
- CSS example:
  .nav_navbar[data-color-style="transparent"]:not(.is-scrolled):not(.is-hovered) { background-color: transparent; }
  .nav_navbar.is-scrolled { border-bottom: 1px solid ...; }
*/
document.addEventListener('DOMContentLoaded', function () {
  var navbar = document.querySelector('.nav_navbar');

  // Media query for desktop breakpoint
  var mediaQuery = window.matchMedia('(min-width: 1201px)');

  if (!navbar) {
    console.warn('Navbar with class .nav_navbar not found');
    return;
  }

  // Store initial color mode for hover logic
  var initialMode = navbar.classList.contains('color-mode-dark') ? 'dark' : 'light';

  // State tracking
  var isHovered = false;

  // --- SCROLL STATE ---
  function handleScroll() {
    navbar.classList.toggle('is-scrolled', window.scrollY !== 0);
  }

  // --- COLOR MODE FUNCTIONS ---
  function changeColorMode(mode) {
    var currentMode = navbar.classList.contains('color-mode-dark') ? 'dark' : 'light';

    if (initialMode === 'dark' && currentMode === 'dark' && mode === 'light') {
      navbar.classList.remove('color-mode-dark');
      navbar.classList.add('color-mode-light');
    } else if (initialMode === 'dark' && currentMode === 'light' && mode === 'dark') {
      navbar.classList.remove('color-mode-light');
      navbar.classList.add('color-mode-dark');
    }
  }

  // --- HOVER HANDLERS ---
  function handleMouseEnter() {
    isHovered = true;
    changeColorMode('light');
    navbar.classList.add('is-hovered');
  }

  function handleMouseLeave() {
    isHovered = false;
    changeColorMode('dark');
    navbar.classList.remove('is-hovered');
  }

  // --- RESPONSIVE HANDLER ---
  function handleBreakpointChange() {
    if (mediaQuery.matches) {
      navbar.addEventListener('mouseenter', handleMouseEnter);
      navbar.addEventListener('mouseleave', handleMouseLeave);
    } else {
      navbar.removeEventListener('mouseenter', handleMouseEnter);
      navbar.removeEventListener('mouseleave', handleMouseLeave);

      if (isHovered) {
        isHovered = false;
        navbar.classList.remove('is-hovered');
        changeColorMode('dark');
      }
    }
  }

  // --- INITIALIZATION ---

  // Ensure default light mode if no color mode class is present
  if (!navbar.classList.contains('color-mode-dark') && !navbar.classList.contains('color-mode-light')) {
    navbar.classList.add('color-mode-light');
  }

  // Set initial scroll state
  handleScroll();
  window.addEventListener('scroll', handleScroll);

  // Initial setup and listen for breakpoint changes
  handleBreakpointChange();
  mediaQuery.addEventListener('change', handleBreakpointChange);
});