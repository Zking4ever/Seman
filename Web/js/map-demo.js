(() => {
  const $ = (id) => document.getElementById(id);
  const route = $('route'), routeDone = $('routeDone'), user = $('user');
  const statusChip = $('demoStatus'), logEl = $('demoLog');
  const toast = $('toast'), toastTitle = $('toastTitle'), toastBody = $('toastBody');
  const checkin = $('checkin'), countEl = $('checkinCount');
  const playBtn = $('demoPlay'), resetBtn = $('demoReset');

  const LEN = route.getTotalLength();
  const SPEED = 95;            // svg units per second
  const BUFFER = 55;           // approach band in svg units (about 300 m in the real app)
  const PLAY = '\u25B6 Start walk';
  const REPLAY = '\u25B6 Replay';
  const MUTED = '<li class="muted">Press \u201cStart walk\u201d to simulate background monitoring.</li>';
  const zones = [
    { name: 'Candidate zone', cx: 310, cy: 300, r: 45, type: 'candidate', reason: 'poorly lit area' },
    { name: 'Approved zone',  cx: 600, cy: 180, r: 50, type: 'approved',  reason: 'poorly lit, reported by several women' }
  ];

  let pos = 0, last = 0, running = false, raf = 0, t0 = 0, timer = 0, timeouts = [];

  const stamp = () => {
    const s = Math.floor((performance.now() - t0) / 1000);
    return String(Math.floor(s / 60)).padStart(2, '0') + ':' + String(s % 60).padStart(2, '0');
  };
  const log = (text) => {
    if (logEl.firstChild && logEl.firstChild.classList.contains('muted')) logEl.innerHTML = '';
    const li = document.createElement('li');
    li.innerHTML = `<time>${stamp()}</time>${text}`;
    logEl.appendChild(li);
    logEl.parentElement.scrollTop = logEl.parentElement.scrollHeight;
  };
  const setStatus = (text, cls, ok) => {
    statusChip.className = 'chip' + (cls ? ' ' + cls : '');
    statusChip.innerHTML = `<i class="dot ${ok ? 'dot--ok' : ''}"></i> ${text}`;
  };
  let toastTimer;
  const showToast = (title, body, alert) => {
    toastTitle.textContent = title; toastBody.textContent = body;
    toast.classList.toggle('is-alert', !!alert);
    toast.classList.add('show');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toast.classList.remove('show'), 3800);
  };
  const later = (fn, ms) => { const id = setTimeout(fn, ms); timeouts.push(id); };

  function frame(ts) {
    if (!running) return;
    if (!last) last = ts;
    pos += SPEED * (ts - last) / 1000; last = ts;
    if (pos >= LEN) { pos = LEN; running = false; finish(); }
    const p = route.getPointAtLength(pos);
    user.setAttribute('transform', `translate(${p.x} ${p.y})`);
    drawTrail();

    for (const z of zones) {
      const d = Math.hypot(p.x - z.cx, p.y - z.cy);
      if (d <= z.r && z.state !== 'inside') { z.state = 'inside'; onEnter(z); }
      else if (d > z.r && d <= z.r + BUFFER && z.state === 'idle') { z.state = 'approach'; onApproach(z); }
      else if (d > z.r + BUFFER && z.state === 'inside') { z.state = 'done'; onExit(z); }
    }
    if (running) raf = requestAnimationFrame(frame);
  }

  function drawTrail() {
    const pts = [];
    for (let i = 0; i <= pos; i += 8) { const q = route.getPointAtLength(i); pts.push(`${q.x} ${q.y}`); }
    routeDone.setAttribute('d', pts.length ? 'M' + pts.join(' L') : '');
  }

  function onApproach(z) {
    setStatus('Approaching zone', 'is-caution');
    showToast('Approaching a zone', z.type === 'candidate'
      ? `Community-reported, unverified: ${z.reason}.`
      : `${z.reason}. Source: administrators, reviewed.`);
    log(`approach buffer crossed \u00b7 <b>${z.name}</b> \u00b7 local notice shown (works offline)`);
  }

  function onEnter(z) {
    if (z.type === 'candidate') {
      setStatus('Candidate zone', 'is-caution');
      showToast('Community-reported, unverified', 'Caution only. No check-in and no contact notice for candidate zones.');
      log(`entered <b>${z.name}</b> \u00b7 user-only caution \u00b7 contacts NOT notified`);
    } else {
      setStatus('Check-in', 'is-alert');
      log(`entered <b>${z.name}</b> \u00b7 local warning in &lt;15 s \u00b7 check-in started`);
      running = false; cancelAnimationFrame(raf);
      startCheckin();
    }
  }

  function onExit(z) {
    if (z.type === 'candidate') setStatus('Monitoring', '', true);
    log(`exited ${z.name}`);
  }

  function startCheckin() {
    let n = 10; countEl.textContent = n; checkin.hidden = false;
    timer = setInterval(() => {
      n -= 1; countEl.textContent = n;
      if (n <= 0) { clearInterval(timer); expire(); }
    }, 1000);
  }

  function expire() {
    checkin.hidden = true;
    setStatus('Alert created', 'is-alert');
    log('grace period expired \u00b7 <b>auto-alert created</b>');
    later(() => log('alert package sent to 2 contacts \u00b7 push + SMS together (demo)'), 700);
    later(() => log('waiting for acknowledgment\u2026 (demo shortens 90 s)'), 1500);
    later(() => log('no acknowledgment \u00b7 auto-calling contact 1 \u00b7 attempt logged'), 3200);
    later(() => { log('contact 1 acknowledged: <b>On my way</b> \u00b7 ladder stopped'); setStatus('Acknowledged', 'is-caution'); }, 5000);
    later(() => log('Seman only says help is coming after a contact acknowledges.'), 5600);
    later(() => { playBtn.textContent = REPLAY; }, 5600);
  }

  $('btnSafe').addEventListener('click', () => {
    clearInterval(timer); checkin.hidden = true;
    log('user tapped <b>I am safe</b> \u00b7 no alert sent');
    setStatus('Monitoring', '', true);
    running = true; last = 0; raf = requestAnimationFrame(frame);
  });
  $('btnHelp').addEventListener('click', () => { clearInterval(timer); expire(); });

  function finish() {
    log('route ended');
    setStatus('Monitoring', '', true);
    playBtn.textContent = REPLAY;
  }

  function reset() {
    running = false; cancelAnimationFrame(raf); clearInterval(timer);
    timeouts.forEach(clearTimeout); timeouts = [];
    pos = 0; last = 0; zones.forEach(z => z.state = 'idle');
    checkin.hidden = true; toast.classList.remove('show');
    user.setAttribute('transform', 'translate(60 380)');
    routeDone.setAttribute('d', '');
    logEl.innerHTML = MUTED;
    setStatus('Monitoring', '', true);
    playBtn.textContent = PLAY;
  }

  playBtn.addEventListener('click', () => {
    if (running) return;
    if (pos >= LEN || playBtn.textContent.includes('Replay')) reset();
    zones.forEach(z => { if (!z.state) z.state = 'idle'; });
    if (pos === 0) { t0 = performance.now(); log('background monitoring on \u00b7 2 zones cached \u00b7 no internet needed'); }
    running = true; last = 0; raf = requestAnimationFrame(frame);
    playBtn.textContent = '\u2026 walking';
  });
  resetBtn.addEventListener('click', reset);
  zones.forEach(z => z.state = 'idle');
})();
