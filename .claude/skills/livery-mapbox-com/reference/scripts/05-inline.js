function injectConsentPlaceholders() {
    const blockedIframes = document.querySelectorAll(
      'iframe[data-src*="https://player.vimeo.com"]:not(.optanon-category-C0001), iframe[data-src*="https://cdn.embedly.com"]:not(.optanon-category-C0001)'
    );

    blockedIframes.forEach((iframe) => {
      const wrapper = iframe.closest('.w-iframe, .w-video');
      if (!wrapper || wrapper.dataset.placeholderInjected) return;
      wrapper.dataset.placeholderInjected = 'true';
      wrapper.style.position = 'relative';

      const placeholder = document.createElement('div');
      placeholder.className = 'manual-consent-placeholder color-mode-dark';
      placeholder.innerHTML = `
          <p>This content requires cookies in order to load.</p>
          <a href="#" onclick="OneTrust.AllowAll(); return false;">
            Enable all cookies
  </a>
        `;

      wrapper.appendChild(placeholder);
    });
  }

  function handleConsentUpdate() {
    document.querySelectorAll(
      '.w-iframe[data-placeholder-injected], .w-video[data-placeholder-injected]'
    ).forEach((wrapper) => {
      const iframe = wrapper.querySelector(
        'iframe[src*="https://player.vimeo.com"], iframe[src*="https://cdn.embedly.com"]'
      );
      if (iframe) {
        const placeholder = wrapper.querySelector('.manual-consent-placeholder');
        if (placeholder) placeholder.remove();
        wrapper.removeAttribute('data-placeholder-injected');
      }
    });
  }
  
  function OptanonWrapper() {
    // Existing Mapbox/Segment logic
    var activeGroups = (window.OnetrustActiveGroups || "").split(",");
    if (activeGroups.includes("C0002") || activeGroups.includes("C0003")) {
        if (typeof window.initializeMapboxAnalytics === "function") {
            window.initializeMapboxAnalytics({
                segmentIntegrations: {
                    All: true,
                }
            });
        }

        // PostHog: user consented
        if (window.posthog) {
            window.posthog.opt_in_capturing();
        }
    } else {
        // PostHog: user declined (or consent is pending)
        if (window.posthog) {
            window.posthog.opt_out_capturing();
        }
    }

    // Vimeo consent placeholders
    injectConsentPlaceholders();
    handleConsentUpdate();
}