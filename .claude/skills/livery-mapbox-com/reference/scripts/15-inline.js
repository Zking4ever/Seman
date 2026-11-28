/*

Navigation Tab Hover/Click Script

This script creates a responsive navigation tab system. On desktop (1201px+), tabs activate on hover with sticky behavior. On tablet/mobile (1200px and below), tabs activate on click. When a user interacts with a .nav_tab_toggle element, it permanently adds an is-active class to that tab and displays the corresponding .nav_tab-pane content, while deactivating all other tabs. Tab pane switching uses requestAnimationFrame to prevent layout height glitches during transitions.

*/

function initializeNavigation() {

  // Query for all required elements upfront
  const navMenuDesktop = document.querySelector('.nav_menu-desktop');
  const navMenuMobile = document.querySelector('.nav_menu-mobile');

  // Check if required elements exist
  if (!navMenuDesktop || !navMenuMobile) {
    console.warn('Navigation elements (.nav_menu-desktop, .nav_menu-mobile) not found.');
    return;
  }

  const desktopTabToggles = navMenuDesktop.querySelectorAll('.nav_tab_toggle');
  const desktopTabPanes = navMenuDesktop.querySelectorAll('.nav_tab-pane');

  const mobileTabToggles = navMenuMobile.querySelectorAll('.nav_tab_toggle');
  const mobileTabPanesWrapper = navMenuMobile.querySelector('.nav_tab-panes');
  const mobileTabPanes = navMenuMobile.querySelectorAll('.nav_tab-pane');
  const mobileTabCloseButtons = navMenuMobile.querySelectorAll('.nav_tab-pane-back');

  const mediaQuery = window.matchMedia('(min-width: 1201px)');

  // Store event listeners so we can remove them
  let hoverListeners = [];
  let openClickListeners = [];
  let closeClickListeners = [];

  function handleScreenChange(mediaQuery) {
    // Remove all existing listeners first
    removeAllListeners();

    if (mediaQuery.matches) {
      // 1201px and above - Desktop behavior
      setupDesktopBehavior();
    } else {
      // 1200px and below - Mobile behavior
      setupMobileBehavior();
    }
  }

  function setupDesktopBehavior() {

    desktopTabToggles.forEach((toggle, index) => {
      const handleHover = function() {
        desktopTabToggles.forEach(t => t.classList.remove('is-active'));
        this.classList.add('is-active');
        updateDesktopTabPane(index);
      };

      toggle.addEventListener('mouseenter', handleHover);
      hoverListeners.push({ element: toggle, listener: handleHover });
    });

    // Activate first tab by default on desktop
    if (desktopTabToggles.length > 0) {
      desktopTabToggles[0].classList.add('is-active');
      updateDesktopTabPane(0);
    }
  }

  function setupMobileBehavior() {
    // Initialize mobile state
    mobileTabPanes.forEach(pane => gsap.set(pane, { autoAlpha: 0 }));
    if (mobileTabPanesWrapper) {
      gsap.set(mobileTabPanesWrapper, { display: "none" });
    }

    // Setup open click listeners
    mobileTabToggles.forEach((toggle, index) => {
      const handleOpenClick = function(e) {
        e.preventDefault();
        
        //navMenuMobile.querySelector('.nav_mobile-menu').style.overflow = 'hidden';
        navMenuMobile.style.overflow = 'hidden';
        
        gsap.set([mobileTabPanesWrapper, mobileTabPanes[index]], { display: "flex" });
        gsap.to(mobileTabPanes[index], {
          autoAlpha: 1,
          duration: 0.3,
          ease: "power1.inOut"
        });

        mobileTabToggles.forEach(t => t.classList.remove('is-active'));
        toggle.classList.add('is-active');
      };

      toggle.addEventListener('click', handleOpenClick);
      openClickListeners.push({ element: toggle, listener: handleOpenClick });
    });

    // Setup close click listeners
    mobileTabCloseButtons.forEach((button, index) => {
      const handleCloseClick = function(e) {
        //navMenuMobile.querySelector('.nav_mobile-menu').style.overflow = '';
        navMenuMobile.style.overflow = '';
      
        gsap.to(mobileTabPanes[index], {
          autoAlpha: 0,
          duration: 0.3,
          ease: "power1.inOut",
          onComplete: () => {
            gsap.set([mobileTabPanesWrapper, mobileTabPanes[index]], { display: "none" });
          }
        });
        
        mobileTabToggles[index].classList.remove('is-active');
      };

      button.addEventListener('click', handleCloseClick);
      closeClickListeners.push({ element: button, listener: handleCloseClick });
    });
  }

  function removeAllListeners() {
    // Remove hover listeners
    hoverListeners.forEach(({ element, listener }) => {
      element.removeEventListener('mouseenter', listener);
    });
    hoverListeners = [];

    // Remove open click listeners
    openClickListeners.forEach(({ element, listener }) => {
      element.removeEventListener('click', listener);
    });
    openClickListeners = [];

    // Remove close click listeners
    closeClickListeners.forEach(({ element, listener }) => {
      element.removeEventListener('click', listener);
    });
    closeClickListeners = [];

    // Clean up active states
    desktopTabToggles.forEach(toggle => {
      toggle.classList.remove('is-active');
    });
    mobileTabToggles.forEach(toggle => {
      toggle.classList.remove('is-active');
    });
  }

  function updateDesktopTabPane(index) {
    desktopTabPanes.forEach(pane => {
      pane.style.display = 'none';
    });

    if (desktopTabPanes[index]) {
      desktopTabPanes[index].style.display = 'block';
    }
  }
  
  handleScreenChange(mediaQuery);
  mediaQuery.addEventListener('change', handleScreenChange);
}

document.addEventListener('DOMContentLoaded', initializeNavigation);