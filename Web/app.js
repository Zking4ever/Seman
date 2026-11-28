(() => {
  const prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  // 1. Header scroll state
  const navbar = document.querySelector('.seman-header-bar');
  const updateScroll = () => {
    if (!navbar) return;
    if (window.scrollY > 10) {
      navbar.classList.add('is-scrolled');
    } else {
      navbar.classList.remove('is-scrolled');
    }
  };
  window.addEventListener('scroll', updateScroll, { passive: true });
  updateScroll();

  // Desktop dropdowns
  const dropdowns = Array.from(document.querySelectorAll('[data-dropdown]'));
  const closeAllDropdowns = (except = null) => {
    dropdowns.forEach((dd) => {
      if (dd === except) return;
      const btn = dd.querySelector('[data-dropdown-trigger]');
      const body = dd.querySelector('[data-dropdown-body]');
      const bg = dd.querySelector('.nav_link-bg');
      if (btn) btn.setAttribute('aria-expanded', 'false');
      if (body) {
        body.style.display = 'none';
        body.style.height = '0px';
      }
      if (bg) {
        bg.style.opacity = '0';
        bg.style.visibility = 'hidden';
      }
    });
  };

  dropdowns.forEach((dd) => {
    const btn = dd.querySelector('[data-dropdown-trigger]');
    const body = dd.querySelector('[data-dropdown-body]');
    const bg = dd.querySelector('.nav_link-bg');
    if (!btn || !body || !bg) return;

    btn.addEventListener('click', (e) => {
      e.stopPropagation();
      const isOpen = btn.getAttribute('aria-expanded') === 'true';
      closeAllDropdowns(dd);
      if (isOpen) {
        btn.setAttribute('aria-expanded', 'false');
        body.style.display = 'none';
        body.style.height = '0px';
        bg.style.opacity = '0';
        bg.style.visibility = 'hidden';
      } else {
        btn.setAttribute('aria-expanded', 'true');
        body.style.display = 'block';
        body.style.height = 'auto';
        bg.style.opacity = '1';
        bg.style.visibility = 'visible';
      }
    });
  });

  document.addEventListener('click', () => closeAllDropdowns());

  // Mobile menu toggle
  const menuBtn = document.getElementById('menu');
  const navBody = document.querySelector('.nav_body');
  if (menuBtn && navBody) {
    menuBtn.addEventListener('click', (e) => {
      e.preventDefault();
      const open = menuBtn.classList.toggle('is-open');
      menuBtn.setAttribute('aria-expanded', String(open));
      navBody.classList.toggle('is-open', open);
    });
  }

  // 2. Hero carousel
  const hcCarousel = document.querySelector('[data-hc-carousel]');
  if (hcCarousel) {
    const track = hcCarousel.querySelector('[data-hc-track]');
    const slides = Array.from(hcCarousel.querySelectorAll('[data-hc-slide]'));
    const dots = Array.from(hcCarousel.querySelectorAll('.hc-dot-btn'));
    const jumps = Array.from(hcCarousel.querySelectorAll('[data-hc-jump]'));
    let activeIdx = 0;
    let timer = null;

    const goToHeroSlide = (idx) => {
      activeIdx = (idx + slides.length) % slides.length;
      if (track) {
        track.style.transition = prefersReducedMotion ? 'none' : 'transform 0.5s ease';
        track.style.transform = `translateX(-${activeIdx * 100}%)`;
      }
      slides.forEach((s, i) => s.setAttribute('aria-hidden', String(i !== activeIdx)));
      dots.forEach((d, i) => {
        d.classList.toggle('is-active', i === activeIdx);
        const fill = d.querySelector('.hc-dot-fill');
        if (fill) fill.style.width = i === activeIdx ? '100%' : '0%';
      });
      jumps.forEach((j, i) => j.classList.toggle('is-active', i === activeIdx));
    };

    dots.forEach((dot, i) => dot.addEventListener('click', () => { goToHeroSlide(i); resetTimer(); }));
    jumps.forEach((btn) => btn.addEventListener('click', () => {
      goToHeroSlide(Number(btn.getAttribute('data-hc-jump')));
      resetTimer();
    }));

    const resetTimer = () => {
      if (timer) clearInterval(timer);
      if (!prefersReducedMotion) {
        timer = setInterval(() => goToHeroSlide(activeIdx + 1), 7000);
      }
    };
    goToHeroSlide(0);
    resetTimer();
  }

  // 3. Capabilities / News Swiper Carousel
  document.querySelectorAll('[data-seman-carousel]').forEach((carousel) => {
    const wrapper = carousel.querySelector('.swiper-wrapper');
    const slides = Array.from(carousel.querySelectorAll('.swiper-slide'));
    const bullets = Array.from(carousel.querySelectorAll('.swiper-controls_bullet'));
    const prevBtn = carousel.querySelector('.swiper-button.is-prev');
    const nextBtn = carousel.querySelector('.swiper-button.is-next');
    let current = 0;

    const update = (idx) => {
      current = (idx + slides.length) % slides.length;
      if (wrapper) {
        wrapper.style.transition = prefersReducedMotion ? 'none' : 'transform 0.6s ease';
        wrapper.style.transform = `translate3d(-${current * 100}%, 0, 0)`;
      }
      bullets.forEach((b, i) => b.classList.toggle('is-active', i === current));
    };

    if (prevBtn) prevBtn.addEventListener('click', () => update(current - 1));
    if (nextBtn) nextBtn.addEventListener('click', () => update(current + 1));
    bullets.forEach((b, i) => b.addEventListener('click', () => update(i)));
  });

  // 4. Reusable 3s Auto-Looping Showcase (countdown ring + hover-to-stop button)
  const initLoopingShowcase = (root, slideCopy, useDisplayToggle = false) => {
    if (!root) return;
    const slides = Array.from(root.querySelectorAll('[data-live-slide]'));
    const dots = Array.from(root.querySelectorAll('[data-live-dot]'));
    const loopBtn = root.querySelector('[data-loop-btn]');
    const ringEl = root.querySelector('[data-loop-ring]');
    const titleEl = root.querySelector('[data-live-title]');
    const subEl = root.querySelector('[data-live-sub]');
    const listEl = root.querySelector('#semanLiveFeatures');

    const DURATION = 3000;
    const CIRCUMFERENCE = 2 * Math.PI * 14;
    let current = 0;
    let isPaused = prefersReducedMotion;
    let cycleStart = performance.now();
    let rafId = null;

    const showSlide = (idx) => {
      current = (idx + slides.length) % slides.length;
      slides.forEach((s, i) => {
        const active = i === current;
        if (useDisplayToggle) {
          s.style.display = active ? 'block' : 'none';
        } else {
          s.classList.toggle('is-active', active);
        }
      });
      dots.forEach((d, i) => d.classList.toggle('is-active', i === current));
      const copy = slideCopy[current];
      if (copy) {
        if (titleEl) titleEl.textContent = copy.title;
        if (subEl) subEl.textContent = copy.sub;
        if (listEl && copy.items) {
          listEl.innerHTML = copy.items.map((item) => `<li>${item}</li>`).join('');
        }
      }
      cycleStart = performance.now();
    };

    const tick = (now) => {
      if (isPaused) return;
      const elapsed = now - cycleStart;
      const progress = Math.min(elapsed / DURATION, 1);
      if (ringEl) {
        ringEl.style.strokeDashoffset = String(CIRCUMFERENCE * (1 - progress));
      }
      if (elapsed >= DURATION) {
        showSlide(current + 1);
      }
      rafId = requestAnimationFrame(tick);
    };

    const updatePauseState = (paused) => {
      isPaused = paused;
      if (loopBtn) {
        loopBtn.classList.toggle('is-paused', isPaused);
        loopBtn.setAttribute('aria-label', isPaused ? 'Resume slideshow loop' : 'Stop slideshow loop');
        loopBtn.setAttribute('title', isPaused ? 'Resume slideshow' : 'Stop slideshow');
      }
      if (rafId) cancelAnimationFrame(rafId);
      if (!isPaused) {
        cycleStart = performance.now();
        rafId = requestAnimationFrame(tick);
      }
    };

    if (loopBtn) {
      loopBtn.addEventListener('click', () => updatePauseState(!isPaused));
    }

    dots.forEach((dot) => {
      dot.addEventListener('click', () => {
        showSlide(Number(dot.getAttribute('data-live-dot')));
      });
    });

    showSlide(0);
    updatePauseState(isPaused);
  };

  initLoopingShowcase(document.getElementById('semanUnifiedSlideshow'), [
    {
      title: 'Safe Havens & SOS',
      sub: 'Spot verified havens along your route and trigger SOS in one tap.'
    },
    {
      title: 'Map, Report & SOS Config',
      sub: 'Everything connected in one warm, distraction-free experience.'
    },
    {
      title: 'Safer Corridors',
      sub: 'Check route confidence and travel time before you step out.'
    }
  ], false);

  initLoopingShowcase(document.getElementById('semanLiveExplorer'), [
    {
      title: 'Route Safety Tracker',
      sub: 'Check route confidence, spot safe havens, and keep one-tap SOS ready as you walk.',
      items: [
        'Search any destination to preview safer routes',
        'See verified safe havens and reported risk zones',
        'Trigger emergency SOS in one tap'
      ]
    },
    {
      title: 'Area Safety Reporting',
      sub: 'Share street conditions in seconds so neighbors know what to expect ahead.',
      items: [
        'Auto-detects your current area with quick adjust',
        'Rate conditions as Safe, Caution, or Unsafe',
        'Tag lighting, isolation, or road hazards fast'
      ]
    },
    {
      title: 'Emergency Contacts & SOS',
      sub: 'Set up your trusted circle and custom SMS template before you ever need it.',
      items: [
        'Prioritize primary and secondary contacts locally',
        'Auto-include live location, battery, and map link',
        'Ready for manual, shake, or voice SOS'
      ]
    }
  ], true);

  // 5. Pill Tabs
  document.querySelectorAll('[data-tabs]').forEach((tabsRoot) => {
    const pill = tabsRoot.querySelector('.pill-tabs_pill');
    const highlight = tabsRoot.querySelector('.pill-tabs_pill-highlight');
    const tabs = Array.from(tabsRoot.querySelectorAll('.pill-tabs_tab'));
    const panels = Array.from(tabsRoot.querySelectorAll('.grid-tabs_tabpanel'));

    const moveHighlight = (tab) => {
      if (!pill || !highlight || !tab) return;
      const pillRect = pill.getBoundingClientRect();
      const tabRect = tab.getBoundingClientRect();
      highlight.style.width = `${tabRect.width}px`;
      highlight.style.height = `${tabRect.height}px`;
      highlight.style.left = `${tabRect.left - pillRect.left}px`;
      highlight.style.opacity = '1';
    };

    const activateTab = (tab) => {
      const targetId = tab.getAttribute('aria-controls');
      tabs.forEach((t) => {
        const isTarget = t === tab;
        t.classList.toggle('is-active', isTarget);
        t.setAttribute('aria-selected', String(isTarget));
      });
      panels.forEach((p) => {
        const isTarget = p.id === targetId;
        p.classList.toggle('is-active', isTarget);
        p.style.opacity = isTarget ? '1' : '0';
      });
      moveHighlight(tab);
    };

    tabs.forEach((tab) => tab.addEventListener('click', () => activateTab(tab)));
    const initial = tabs.find((t) => t.classList.contains('is-active')) || tabs[0];
    if (initial) {
      requestAnimationFrame(() => moveHighlight(initial));
      window.addEventListener('resize', () => {
        const current = tabs.find((t) => t.classList.contains('is-active')) || tabs[0];
        if (current) moveHighlight(current);
      });
    }
  });
})();
