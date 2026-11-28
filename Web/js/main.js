(() => {
  // sticky nav background
  const nav = document.getElementById('nav');
  const onScroll = () => nav.classList.toggle('scrolled', window.scrollY > 24);
  onScroll();
  window.addEventListener('scroll', onScroll, { passive: true });

  // mobile menu
  const toggle = document.getElementById('navToggle');
  const links = document.getElementById('navLinks');
  toggle.addEventListener('click', () => {
    const open = links.classList.toggle('open');
    toggle.setAttribute('aria-expanded', open);
  });
  links.querySelectorAll('a').forEach(a => a.addEventListener('click', () => {
    links.classList.remove('open');
    toggle.setAttribute('aria-expanded', false);
  }));

  // reveal on scroll
  const io = new IntersectionObserver((entries) => {
    entries.forEach(e => { if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); } });
  }, { threshold: 0.12 });
  document.querySelectorAll('.reveal').forEach(el => io.observe(el));

  // waitlist (front-end only: connect to Supabase or a form service later)
  const btn = document.getElementById('joinBtn');
  const input = document.getElementById('joinEmail');
  const msg = document.getElementById('joinMsg');
  btn.addEventListener('click', () => {
    const v = input.value.trim();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v)) {
      msg.textContent = 'Please enter a valid email address.';
      msg.style.color = '#ffc9a8';
      return;
    }
    // TODO: send `v` to your backend. Nothing is stored in this demo.
    msg.textContent = 'Thanks! This demo does not store your email yet.';
    msg.style.color = '#b7f7cf';
    input.value = '';
  });
})();
