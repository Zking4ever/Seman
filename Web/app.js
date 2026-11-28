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

  // 4. Interactive 3-Screen Explorer
  const screenSpecs = {
    map: {
      phoneTitle: 'Route Safety Tracker',
      phoneTag: 'Map',
      eyebrow: 'Route Monitoring',
      title: 'Map – Route Safety Tracker',
      desc: 'Help users monitor their journey and make informed decisions about route safety.',
      items: [
        'Search for a destination, safe location, or address',
        "Display the user's route on a map",
        'Identify safe corridors and potentially dangerous route sections',
        'Show nearby safe locations or havens',
        'Display route safety info & estimated travel time',
        'Provide a prominent SOS button for emergencies'
      ]
    },
    report: {
      phoneTitle: 'Area Safety Reporting',
      phoneTag: 'Report',
      eyebrow: 'Community Reporting',
      title: 'Report – Area Safety Reporting',
      desc: 'Build a community-driven safety database using reports from users.',
      items: [
        "Automatically detect the user's current location",
        'Let users classify an area as Safe, Caution, or Unsafe',
        'Select hazard categories: Poor lighting, Isolated area, Suspicious activity, Road hazards, High foot traffic',
        'Add additional information about the situation',
        'Submit the report'
      ]
    },
    config: {
      phoneTitle: 'Emergency Contacts & SOS',
      phoneTag: 'Config',
      eyebrow: 'Emergency Setup',
      title: 'Config – Emergency Contacts & SOS Configuration',
      desc: 'Allow users to prepare their emergency communication before an incident occurs.',
      items: [
        'Add and manage emergency contacts',
        'Assign primary and secondary contact priorities',
        'Call or remove contacts',
        'Configure a custom SOS message',
        'Insert dynamic info: {Current_Address}, {Battery_Level}, {Map_Link}',
        'Preview the generated emergency message and save configuration'
      ]
    }
  };

  const explorer = document.getElementById('semanExplorer');
  if (explorer) {
    const selectBtns = Array.from(explorer.querySelectorAll('[data-screen-select]'));
    const panels = Array.from(explorer.querySelectorAll('[data-phone-panel]'));
    const phoneTitle = document.getElementById('phoneHeaderTitle');
    const phoneTag = document.getElementById('phoneHeaderTag');
    const detailEyebrow = document.getElementById('detailEyebrow');
    const detailTitle = document.getElementById('detailTitle');
    const detailDesc = document.getElementById('detailDesc');
    const detailList = document.getElementById('detailList');
    const feedback = document.getElementById('explorerFeedback');

    const switchScreen = (key) => {
      const spec = screenSpecs[key];
      if (!spec) return;
      selectBtns.forEach((b) => b.classList.toggle('is-active', b.getAttribute('data-screen-select') === key));
      panels.forEach((p) => { p.style.display = p.getAttribute('data-phone-panel') === key ? 'block' : 'none'; });
      if (phoneTitle) phoneTitle.textContent = spec.phoneTitle;
      if (phoneTag) phoneTag.textContent = spec.phoneTag;
      if (detailEyebrow) detailEyebrow.textContent = spec.eyebrow;
      if (detailTitle) detailTitle.textContent = spec.title;
      if (detailDesc) detailDesc.textContent = spec.desc;
      if (detailList) {
        detailList.innerHTML = spec.items.map((item) => `<li>${item}</li>`).join('');
      }
    };

    selectBtns.forEach((btn) => {
      btn.addEventListener('click', () => switchScreen(btn.getAttribute('data-screen-select')));
    });

    // Classification radio chips
    explorer.querySelectorAll('[data-radio-group] .seman-chip').forEach((chip) => {
      chip.addEventListener('click', () => {
        const group = chip.closest('[data-radio-group]');
        group.querySelectorAll('.seman-chip').forEach((c) => c.classList.remove('is-selected'));
        chip.classList.add('is-selected');
      });
    });

    // Hazard multi-select chips
    explorer.querySelectorAll('[data-multi-group] .seman-chip').forEach((chip) => {
      chip.addEventListener('click', () => chip.classList.toggle('is-selected'));
    });

    // Dynamic SOS placeholders preview
    const smsPreview = document.getElementById('smsPreviewBox');
    const placeholderChips = Array.from(explorer.querySelectorAll('#placeholderChips .seman-chip'));
    const updateSmsPreview = () => {
      if (!smsPreview) return;
      const activeTokens = placeholderChips
        .filter((c) => c.classList.contains('is-selected'))
        .map((c) => c.getAttribute('data-token'));
      const parts = ['I need help.'];
      if (activeTokens.includes('{Current_Address}')) parts.push('Location: 142 Oakwood Ave.');
      if (activeTokens.includes('{Battery_Level}')) parts.push('Battery: 64%.');
      if (activeTokens.includes('{Map_Link}')) parts.push('Map: maps.seman.app/live');
      smsPreview.innerHTML = `<strong>SOS Preview:</strong> ${parts.join(' ')}`;
    };
    placeholderChips.forEach((chip) => {
      chip.addEventListener('click', () => {
        chip.classList.toggle('is-selected');
        updateSmsPreview();
      });
    });

    // Demo action buttons
    const sosBtn = document.getElementById('demoSosBtn');
    if (sosBtn && feedback) {
      sosBtn.addEventListener('click', () => {
        feedback.textContent = 'SOS sequence previewed: Primary contact (Maya K.) and Secondary contact (Sara T.) queued with {Current_Address}, {Battery_Level}, and {Map_Link}.';
      });
    }
    const reportBtn = document.getElementById('demoReportBtn');
    if (reportBtn && feedback) {
      reportBtn.addEventListener('click', () => {
        const cls = explorer.querySelector('[data-radio-group] .seman-chip.is-selected')?.textContent || 'Caution';
        feedback.textContent = `Safety report previewed for Oakwood Ave & 4th St (${cls}). Live submission requires backend verification service.`;
      });
    }
    const saveBtn = document.getElementById('demoSaveConfigBtn');
    if (saveBtn && feedback) {
      saveBtn.addEventListener('click', () => {
        feedback.textContent = 'SOS configuration saved locally in preview. Contact numbers remain stored on-device.';
      });
    }
  }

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

  // 6. Annotated Core Features Showcase
  const annotatedRoot = document.getElementById('semanAnnotatedFeatures');
  if (annotatedRoot) {
    const featureViews = {
      map: {
        title: 'Safety Map',
        desc: 'See what’s happening around your route before you step out. Search any destination, spot well-lit corridors, and keep help one tap away.',
        leftTop: 'Search any destination to preview safer walking paths instead of just the fastest shortcut.',
        leftBottom: 'Verified safe havens and community-reported spots appear right along your path so you always know where to pause.',
        rightTop: 'Quick map controls let you recenter, toggle safety layers, check street lighting, and adjust alerts on the fly.',
        rightBottom: 'Live route confidence and travel time sit alongside a bright SOS button that reaches your trusted circle immediately.'
      },
      report: {
        title: 'Area Report',
        desc: 'Share what you notice on the street in seconds. Every quick check-in helps neighbors choose better-lit, busier routes.',
        leftTop: 'Your current intersection is detected automatically, with a quick option to adjust the spot if you’re reporting ahead.',
        leftBottom: 'Tap simple tags like Poor Lighting, Isolated Area, or High Foot Traffic—no long forms to fill out.',
        rightTop: 'Rate the vibe of the street at a glance—Safe, Caution, or Unsafe—with clear color cues.',
        rightBottom: 'Add a brief note if needed and submit straight to the community safety map.'
      },
      config: {
        title: 'SOS & Contacts',
        desc: 'Set up your trusted circle once so your phone knows exactly who to reach—and what to say—if you ever need help.',
        leftTop: 'Pick your primary and secondary contacts so alerts reach the right people in order, with one-tap call or edit.',
        leftBottom: 'Drop live address, battery level, and map link chips directly into your message without typing.',
        rightTop: 'Add trusted family or friends anytime—contact numbers stay stored locally on your device.',
        rightBottom: 'Preview the exact SMS your contacts will receive during an emergency, whether triggered manually, by shake, or by voice.'
      }
    };

    const tabBtns = Array.from(annotatedRoot.querySelectorAll('[data-annotated-tab]'));
    const imgs = Array.from(annotatedRoot.querySelectorAll('[data-annotated-img]'));
    const titleEl = document.getElementById('annotatedTitle');
    const descEl = document.getElementById('annotatedDesc');
    const leftTopEl = document.getElementById('calloutLeftTop');
    const leftBottomEl = document.getElementById('calloutLeftBottom');
    const rightTopEl = document.getElementById('calloutRightTop');
    const rightBottomEl = document.getElementById('calloutRightBottom');

    tabBtns.forEach((btn) => {
      btn.addEventListener('click', () => {
        const key = btn.getAttribute('data-annotated-tab');
        const data = featureViews[key];
        if (!data) return;

        tabBtns.forEach((b) => {
          const active = b === btn;
          b.classList.toggle('is-active', active);
          b.setAttribute('aria-selected', String(active));
        });

        imgs.forEach((img) => {
          img.style.display = img.getAttribute('data-annotated-img') === key ? 'block' : 'none';
        });

        if (titleEl) titleEl.textContent = data.title;
        if (descEl) descEl.textContent = data.desc;
        if (leftTopEl) leftTopEl.textContent = data.leftTop;
        if (leftBottomEl) leftBottomEl.textContent = data.leftBottom;
        if (rightTopEl) rightTopEl.textContent = data.rightTop;
        if (rightBottomEl) rightBottomEl.textContent = data.rightBottom;
      });
    });
  }
})();
