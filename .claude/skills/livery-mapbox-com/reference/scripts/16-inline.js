document.addEventListener('DOMContentLoaded', function () {
    const nav = document.querySelector('.nav_component');
    const navbar = nav.querySelector('.nav_navbar');
    const navToggle = nav.querySelector('.nav_menu-toggle');
    const navMobileMenu = nav.querySelector('.nav_menu-mobile');

    // Pages ship the navbar in either mode; restore whichever one it started in
    const initialMode = navbar.classList.contains('color-mode-dark') ? 'dark' : 'light';

    function setColorMode(mode) {
      navbar.classList.toggle('color-mode-dark', mode === 'dark');
      navbar.classList.toggle('color-mode-light', mode === 'light');
    }

    // Set initial state - hidden
    gsap.set(navMobileMenu, {
      autoAlpha: 0,
      display: 'none',
    });

    // Track state
    let isOpen = false;

    navToggle.addEventListener('click', () => {
      isOpen = !isOpen;
      navbar.classList.toggle('is-open', isOpen);
      setColorMode(isOpen ? 'light' : initialMode);

      if (isOpen) {
        // Open animation
        gsap.set(document.body, { overflow: 'hidden' });
        gsap.set(navMobileMenu, { display: 'flex' });
        gsap.to(navMobileMenu, {
          autoAlpha: 1,
          duration: 0.4,
          ease: 'cubic-bezier(0.25, 0.1, 0.25, 1.0)',
          overwrite: 'auto',
        });
      } else {
        // Close animation
        gsap.to(navMobileMenu, {
          autoAlpha: 0,
          duration: 0.4,
          ease: 'cubic-bezier(0.25, 0.1, 0.25, 1.0)',
          overwrite: 'auto',
          onComplete: () => {
            gsap.set(navMobileMenu, { display: 'none' });
            gsap.set(document.body, { overflow: '' });
          },
        });
      }
    });
  });