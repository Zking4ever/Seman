(function () {
  try {
    if (sessionStorage.getItem('navBannerDismissed') === 'true') {
      document.documentElement.classList.add('nav-banner-dismissed');
    }
  } catch (e) {}
})();