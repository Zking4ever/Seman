(function () {
  var root = document.querySelector('[data-hc-carousel]');
  if (!root) return;
  var REDUCED = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (REDUCED) document.documentElement.setAttribute('data-hc-reduced', '');

  var track = root.querySelector('[data-hc-track]');
  var slides = Array.prototype.slice.call(root.querySelectorAll('[data-hc-slide]'));
  var fill = null;
  var dotsWrap = root.querySelector('[data-hc-dots]');

  function Timers() {
    var timeouts = new Set(), intervals = new Set(), rafs = new Set();
    return {
      after: function (fn, ms) { var id = setTimeout(function () { timeouts.delete(id); fn(); }, ms); timeouts.add(id); return id; },
      every: function (fn, ms) { var id = setInterval(fn, ms); intervals.add(id); return id; },
      frame: function (fn) { var id = requestAnimationFrame(fn); rafs.add(id); return id; },
      clearAll: function () {
        timeouts.forEach(clearTimeout); intervals.forEach(clearInterval); rafs.forEach(cancelAnimationFrame);
        timeouts.clear(); intervals.clear(); rafs.clear();
      }
    };
  }

  // ---------- Slide 1: terminal ----------
  function TerminalPlayer(slide) {
    var out = slide.querySelector('[data-hc-term-out]');
    var sim = slide.querySelector('.hc-sim');
    var simVid = slide.querySelector('[data-hc-sim-vid]');
    function hideSim() {
      if (!sim) return;
      sim.style.transition = 'none'; sim.style.transform = 'translateX(103%)'; sim.style.opacity = '0';
      sim.getBoundingClientRect(); sim.style.transition = '';
      if (simVid) { try { simVid.pause(); simVid.currentTime = 0; } catch (e) {} }
    }
    function showSim() {
      if (!sim) return;
      sim.style.transform = 'translateX(0)'; sim.style.opacity = '1';
      if (simVid && !REDUCED) { try { simVid.currentTime = 0; } catch (e) {} var pr = simVid.play(); if (pr && pr.catch) pr.catch(function () {}); }
    }
    var T = Timers();
    var lines = null;
    function freshLines() { out.textContent = ''; lines = document.createElement('div'); lines.className = 'hc-term-lines'; out.appendChild(lines); return lines; }
    var script = [
      { cls: 'hc-tok-prompt', text: '❯ ' },
      { cls: 'hc-tok-user', text: 'add turn-by-turn navigation to my driver app\n' },
      { cls: 'hc-tok-comment', text: '\n# Mapbox agent · Android (Navigation SDK v3)\n' },
      { cls: 'hc-tok-ok', text: '✔ ' }, { cls: 'hc-tok-code', text: 'Added dependency to app/build.gradle.kts\n' },
      { cls: 'hc-tok-cmd', text: 'implementation("com.mapbox.navigationcore:android-ndk27:3.31.0")\n' },
      { cls: 'hc-tok-ok', text: '✔ ' }, { cls: 'hc-tok-code', text: 'Set token in res/values/mapbox_access_token.xml\n\n' },
      { cls: 'hc-tok-comment', text: '// DriverActivity.kt\n' },
      { cls: 'hc-tok-cmd', text: 'val mapboxNavigation = MapboxNavigationApp.setup(\n' },
      { cls: 'hc-tok-cmd', text: '  NavigationOptions.Builder(context).build()\n)\n' },
      { cls: 'hc-tok-cmd', text: 'mapboxNavigation.requestRoutes(routeOptions, callback)\n' },
      { cls: 'hc-tok-cmd', text: 'mapboxNavigation.startTripSession()\n' },
      { cls: 'hc-tok-ok', text: '\n✔ ' }, { cls: 'hc-tok-code', text: 'Turn-by-turn navigation ready.' }
    ];
    function renderAll() {
      freshLines();
      script.forEach(function (seg) { var s = document.createElement('span'); s.className = seg.cls; s.textContent = seg.text; lines.appendChild(s); });
      out.scrollTop = out.scrollHeight;
      showSim();
    }
    return {
      start: function () {
        hideSim();
        if (REDUCED) { renderAll(); return; }
        freshLines();
        // Typing is paced by elapsed time, so it keeps a constant duration even when the main thread is busy.
        var caret = document.createElement('span'); caret.className = 'hc-caret';
        var chars = [], running = 0;
        script.forEach(function (seg) {
          var isUser = seg.cls === 'hc-tok-user';
          for (var k = 0; k < seg.text.length; k++) {
            var ch = seg.text.charAt(k);
            running += isUser ? 19 : (ch === '\n' ? 40 : 6);
            chars.push({ cls: seg.cls, ch: ch, t: running });
          }
        });
        var idx = 0, curCls = null, span = null, startT = 0;
        function reveal(now) {
          if (!startT) startT = now;
          var elapsed = now - startT - 300;
          var scrolled = false;
          while (idx < chars.length && chars[idx].t <= elapsed) {
            var c = chars[idx];
            if (!span || c.cls !== curCls) { span = document.createElement('span'); span.className = c.cls; curCls = c.cls; lines.insertBefore(span, caret); }
            span.textContent += c.ch;
            if (c.ch === '\n') scrolled = true;
            idx++;
          }
          if (scrolled) out.scrollTop = out.scrollHeight;
          if (idx >= chars.length) {
            if (caret.parentNode) caret.parentNode.removeChild(caret);
            out.scrollTop = out.scrollHeight;
            T.after(function () { showSim(); }, 250);
            return;
          }
          T.frame(reveal);
        }
        lines.appendChild(caret);
        T.frame(reveal);
      },
      stop: function () { T.clearAll(); if (simVid) { try { simVid.pause(); } catch (e) {} } }
    };
  }

  // ---------- Slide 2: token mapper ----------
  function TokenMapPlayer(slide) {
    var streamEl = slide.querySelector('[data-hc-stream]');
    var mapContainer = slide.querySelector('[data-hc-glmap]');
    var logItems = slide.querySelector('[data-hc-log-items]');
    var T = Timers();
    function addLog(name, arg, type) {
      if (!logItems) return;
      var item = document.createElement('div');
      item.className = 'hc-log-item hc-tool--' + type;
      var dot = document.createElement('span'); dot.className = 'hc-log-dot';
      var call = document.createElement('code'); call.className = 'hc-log-call';
      var n = document.createElement('span'); n.className = 'hc-log-name'; n.textContent = name;
      var a = document.createElement('span'); a.className = 'hc-log-arg'; a.textContent = arg;
      call.appendChild(n); call.appendChild(document.createTextNode('(')); call.appendChild(a); call.appendChild(document.createTextNode(')'));
      item.appendChild(dot); item.appendChild(call);
      logItems.appendChild(item);
      T.after(function () { if (item.parentNode) item.parentNode.removeChild(item); }, 6500);
    }
    function toolFor(e) {
      if (e.type === 'place') {
        addLog('search_and_geocode', '"' + e.name + '"', 'search');
        T.after(function () { addLog('add_markers', '"' + e.name + '"', 'marker'); }, 320);
      } else if (e.type === 'route') {
        var dir = {
          walk: '"walking", "Blue Bottle" → "Ferry Building"',
          drive: '"driving", "Ferry Building" → "The Spinnaker"'
        };
        addLog('directions', dir[e.route] || e.route, 'route');
        if (e.route === 'drive') T.after(function () { addLog('fit_to_features', 'route + stops', 'camera'); }, 520);
      } else if (e.drawsRadius) {
        addLog('draw_geometry', 'circle · 380m', 'geometry');
      }
    }
    function clearLog() { if (logItems) logItems.textContent = ''; }

    var COORDS = {
      blueBottle:   [-122.4038772, 37.7973804],
      transamerica: [-122.402805, 37.795113],
      ferry:        [-122.3935985, 37.7954266],
      goldenGate:   [-122.4786, 37.8199],
      spinnaker:    [-122.478301, 37.858911]
    };
    var ROUTES = {
      walk:  { profile: 'walking', from: COORDS.blueBottle, to: COORDS.ferry },
      drive: { profile: 'driving', from: COORDS.ferry,      to: COORDS.spinnaker }
    };

    var sentence = "Coffee at Blue Bottle near Transamerica, walk to lunch at the Ferry Building, then drive across the Golden Gate Bridge to dinner at The Spinnaker.";
    var entities = [
      { match: 'Blue Bottle',        name: 'Blue Bottle Coffee', type: 'place',        coord: COORDS.blueBottle },
      { match: 'near',               name: 'near',               type: 'relationship', label: 'relation', drawsRadius: true, radiusAt: COORDS.transamerica },
      { match: 'Transamerica',       name: 'Transamerica',       type: 'place',        coord: COORDS.transamerica },
      { match: 'walk',               name: 'walk',               type: 'route',        drawsRoute: true, route: 'walk' },
      { match: 'Ferry Building',     name: 'Ferry Building',     type: 'place',        coord: COORDS.ferry },
      { match: 'drive',              name: 'drive',              type: 'route',        drawsRoute: true, route: 'drive' },
      { match: 'Golden Gate Bridge', name: 'Golden Gate Bridge', type: 'place',        coord: COORDS.goldenGate },
      { match: 'The Spinnaker',      name: 'The Spinnaker',      type: 'place',        coord: COORDS.spinnaker }
    ];

    var map = null, mapReady = false;
    function ensureMap() {
      if (map || !mapContainer || typeof loadMapbox !== 'function') return;
      loadMapbox(function () {
        if (map || !window.mapboxgl) return;
        mapboxgl.accessToken = window.MAPBOX_TOKEN;
        map = new mapboxgl.Map({
          container: mapContainer,
          style: 'mapbox://styles/mapbox/dark-v11',
          center: [-122.399, 37.796], zoom: 13.4,
          interactive: false, attributionControl: false, fadeDuration: 0
        });
        map.addControl(new mapboxgl.AttributionControl({ compact: true }), 'bottom-right');
        map.on('load', function () {
          map.addSource('near', { type: 'geojson', data: circlePolygon(entities[1].radiusAt, NEAR_RADIUS_M, 72) });
          map.addLayer({ id: 'near-fill', type: 'fill', source: 'near', paint: { 'fill-color': '#ffb454', 'fill-opacity': 0, 'fill-opacity-transition': { duration: 400 } } });
          map.addLayer({ id: 'near-line', type: 'line', source: 'near', layout: { 'line-join': 'round' }, paint: { 'line-color': '#ffca80', 'line-width': 1.5, 'line-dasharray': [2, 2], 'line-opacity': 0, 'line-opacity-transition': { duration: 400 } } });
          ['walk', 'drive'].forEach(function (id) {
            var r = ROUTES[id];
            map.addSource('route-' + id, { type: 'geojson', lineMetrics: true,
              data: { type: 'Feature', properties: {}, geometry: { type: 'LineString', coordinates: [r.from, r.to] } } });
            map.addLayer({ id: 'route-' + id, type: 'line', source: 'route-' + id,
              layout: { 'line-cap': 'round', 'line-join': 'round' },
              paint: { 'line-color': '#39d98a', 'line-width': 3.5, 'line-blur': 0.5, 'line-trim-offset': [0, 1] } });
            fetchRoute(id);
          });
          createMarkers();
          mapReady = true;
          downtownFit(0);
          if (REDUCED) showEndMap();
        });
      });
    }
    function fetchRoute(id) {
      var r = ROUTES[id];
      var url = 'https://api.mapbox.com/directions/v5/mapbox/' + r.profile + '/' +
        r.from[0] + ',' + r.from[1] + ';' + r.to[0] + ',' + r.to[1] +
        '?geometries=geojson&overview=full&access_token=' + mapboxgl.accessToken;
      fetch(url).then(function (res) { return res.json(); }).then(function (j) {
        if (map && j.routes && j.routes[0] && map.getSource('route-' + id)) {
          map.getSource('route-' + id).setData({ type: 'Feature', properties: {}, geometry: j.routes[0].geometry });
        }
      }).catch(function () {});
    }
    function createMarkers() {
      entities.forEach(function (e) {
        if (!e.coord || e.markerEl) return;
        var el = document.createElement('div'); el.className = 'hc-glpin';
        el.innerHTML = '<span class="hc-glpin-dot"></span>';
        el.title = e.name;
        e.markerEl = el;
        new mapboxgl.Marker({ element: el, anchor: 'center' }).setLngLat(e.coord).addTo(map);
      });
    }
    function bounds(coords) {
      var b = new mapboxgl.LngLatBounds();
      coords.forEach(function (c) { b.extend(c); });
      return b;
    }
    var NEAR_RADIUS_M = 380;
    function circlePolygon(center, radiusM, steps) {
      var latRad = center[1] * Math.PI / 180;
      var dLat = radiusM / 111320, dLng = radiusM / (111320 * Math.cos(latRad));
      var ring = [];
      for (var i = 0; i <= steps; i++) { var a = i / steps * 2 * Math.PI; ring.push([center[0] + dLng * Math.cos(a), center[1] + dLat * Math.sin(a)]); }
      return { type: 'Feature', properties: {}, geometry: { type: 'Polygon', coordinates: [ring] } };
    }
    function setRadius(on) {
      if (!map || !map.getLayer('near-fill')) return;
      map.setPaintProperty('near-fill', 'fill-opacity', on ? 0.14 : 0);
      map.setPaintProperty('near-line', 'line-opacity', on ? 0.9 : 0);
      if (!on && map.getSource('near')) map.getSource('near').setData(circlePolygon(entities[1].radiusAt, NEAR_RADIUS_M, 72));
    }
    function drawRadius() {
      setRadius(true);
      var center = entities[1].radiusAt, dur = 620, t0 = null;
      (function step(ts) {
        if (t0 === null) t0 = ts;
        var p = Math.max(0, Math.min(1, (ts - t0) / dur));
        var r = NEAR_RADIUS_M * (0.4 + 0.6 * p);
        if (map.getSource('near')) map.getSource('near').setData(circlePolygon(center, r, 72));
        if (p < 1) T.frame(step);
      })(performance.now());
    }
    function pad(extra) {
      var mobile = window.matchMedia && window.matchMedia('(max-width: 600px)').matches;
      return mobile
        ? { top: 168, bottom: 26 + extra, left: 24 + extra, right: 24 + extra }
        : { top: 34 + extra, bottom: 40 + extra, left: 208, right: 34 + extra };
    }
    function downtownFit(dur) {
      if (!map) return;
      map.fitBounds(bounds([COORDS.blueBottle, COORDS.transamerica, COORDS.ferry]),
        { padding: pad(14), duration: dur || 0, maxZoom: 15.5 });
    }
    function fullFit(dur) {
      if (!map) return;
      map.fitBounds(bounds([COORDS.blueBottle, COORDS.transamerica, COORDS.ferry, COORDS.goldenGate, COORDS.spinnaker]),
        { padding: pad(0), duration: dur === undefined ? 1600 : dur, maxZoom: 14 });
    }
    function setTrim(id, t) { if (map && map.getLayer('route-' + id)) map.setPaintProperty('route-' + id, 'line-trim-offset', [t, 1]); }
    function animateTrim(id, dur) {
      var t0 = null;
      (function step(ts) {
        if (t0 === null) t0 = ts;
        var p = Math.max(0, Math.min(1, (ts - t0) / dur));
        setTrim(id, p);
        if (p < 1) T.frame(step);
      })(performance.now());
    }
    function drawRoute(id) {
      animateTrim(id, 1100);
      if (id === 'drive') fullFit();
    }
    function resetMap() {
      entities.forEach(function (e) { if (e.markerEl) e.markerEl.classList.remove('is-in'); });
      setTrim('walk', 0); setTrim('drive', 0);
      setRadius(false);
      downtownFit(0);
    }
    function showEndMap() {
      entities.forEach(function (e) { if (e.markerEl) e.markerEl.classList.add('is-in'); });
      setTrim('walk', 1); setTrim('drive', 1);
      setRadius(true);
      fullFit(0);
    }

    function buildSegments() {
      var spans = [];
      entities.forEach(function (e) {
        var idx = sentence.toLowerCase().indexOf(e.match.toLowerCase());
        if (idx >= 0) spans.push({ start: idx, end: idx + e.match.length, entity: e });
      });
      spans.sort(function (a, b) { return a.start - b.start; });
      var segs = [], cursor = 0;
      spans.forEach(function (sp) {
        if (sp.start < cursor) return;
        if (sp.start > cursor) segs.push({ text: sentence.slice(cursor, sp.start), entity: null });
        segs.push({ text: sentence.slice(sp.start, sp.end), entity: sp.entity });
        cursor = sp.end;
      });
      if (cursor < sentence.length) segs.push({ text: sentence.slice(cursor), entity: null });
      return segs;
    }
    var built = false, charNodes = [], pillOfChar = [];
    function build() {
      streamEl.textContent = ''; charNodes = []; pillOfChar = [];
      buildSegments().forEach(function (seg) {
        var container = streamEl, pill = null;
        if (seg.entity) {
          pill = document.createElement('span');
          pill.className = 'hc-pill hc-pill--' + seg.entity.type;
          pill._entity = seg.entity;
          var textSpan = document.createElement('span'); textSpan.className = 'hc-pill-text';
          pill.appendChild(textSpan);
          streamEl.appendChild(pill);
          container = textSpan;
        }
        for (var i = 0; i < seg.text.length; i++) {
          var c = document.createElement('span');
          c.className = 'hc-char hc-hidden';
          c.textContent = seg.text.charAt(i);
          container.appendChild(c);
          charNodes.push(c); pillOfChar.push(pill);
        }
      });
      built = true;
    }
    function showEndText() {
      if (!built) build();
      charNodes.forEach(function (c) { c.classList.remove('hc-hidden'); });
      Array.prototype.forEach.call(streamEl.querySelectorAll('.hc-pill'), function (p) { p.classList.add('hc-pill--on'); });
    }
    function resetText() {
      if (built) charNodes.forEach(function (c) { c.classList.add('hc-hidden'); });
      Array.prototype.forEach.call(streamEl.querySelectorAll('.hc-pill'), function (p) { p.classList.remove('hc-pill--flash', 'hc-pill--on'); });
      clearLog();
    }

    return {
      start: function () {
        ensureMap();
        if (!built) build();
        if (REDUCED) { showEndText(); showEndMap(); return; }
        resetText(); resetMap();
        T.after(function () { addLog('set_camera', '"downtown SF"', 'camera'); }, 200);
        var i = 0, flashed = [];
        function tick() {
          if (i >= charNodes.length) return;
          charNodes[i].classList.remove('hc-hidden');
          var pill = pillOfChar[i];
          if (pill && flashed.indexOf(pill) === -1) {
            flashed.push(pill);
            pill.classList.add('hc-pill--on', 'hc-pill--flash');
            (function (p) { T.after(function () { p.classList.remove('hc-pill--flash'); }, 500); })(pill);
            if (pill._entity) {
              if (pill._entity.markerEl) pill._entity.markerEl.classList.add('is-in');
              if (pill._entity.drawsRoute) drawRoute(pill._entity.route);
              if (pill._entity.drawsRadius) drawRadius();
              toolFor(pill._entity);
            }
          }
          i++;
          T.after(tick, 22);
        }
        T.after(tick, 250);
      },
      stop: function () { T.clearAll(); }
    };
  }

  // ---------- Video slide ----------
  // Must match the .hc-track transition duration in the CSS embed.
  var SLIDE_MS = 500;
  function VideoPlayer(slide) {
    var video = slide.querySelector('[data-hc-video-el]');
    var pauseId = null;
    return {
      start: function () {
        if (!video) return;
        clearTimeout(pauseId);
        video.loop = true;
        if (REDUCED) return;
        try { video.currentTime = 0; } catch (e) {}
        var pr = video.play();
        if (pr && pr.catch) pr.catch(function () {});
      },
      stop: function () {
        if (!video) return;
        // Keep playing while the slide animates out, holding the last frame instead of looping back to the start.
        video.loop = false;
        clearTimeout(pauseId);
        pauseId = setTimeout(function () { try { video.pause(); } catch (e) {} }, SLIDE_MS);
      }
    };
  }

  // ---------- AI Video Mode with typed style prompts ----------
  function AiVideoPlayer(slide) {
    var video = slide.querySelector('[data-hc-video-el]');
    var textEl = slide.querySelector('[data-hc-ai-text]');
    var T = Timers();
    var pauseId = null;
    var prompts = [
      'Aerial of Paris at golden hour — cinematic, photoreal',
      'Seattle downtown, clear summer afternoon, long shadows',
      'The Roman Colosseum from above at sunset — warm golden light, photoreal',
      'Turn the city into a prehistoric jungle, dinosaurs roaming the streets'
    ];
    function playVideo() { if (!video || REDUCED) return; try { video.currentTime = 0; } catch (e) {} var pr = video.play(); if (pr && pr.catch) pr.catch(function () {}); }
    var SCENE_T = [0, 6, 10, 16];
    var typeGen = 0;
    function typeInto(full) {
      if (!textEl) return;
      var g = ++typeGen, ci = 0; textEl.textContent = '';
      (function type() { if (g !== typeGen) return; if (ci <= full.length) { textEl.textContent = full.slice(0, ci); ci++; T.after(type, 30); } })();
    }
    function sceneIndex(t) { var i = SCENE_T.length - 1; while (i > 0 && t < SCENE_T[i]) i--; return i; }
    return {
      start: function () {
        clearTimeout(pauseId);
        if (video) video.loop = true;
        playVideo();
        if (REDUCED) { if (textEl) textEl.textContent = prompts[0]; return; }
        if (textEl) textEl.textContent = '';
        var shown = -1;
        (function watch() {
          var t = (video && !isNaN(video.currentTime)) ? video.currentTime : 0;
          var idx = sceneIndex(t);
          if (idx !== shown) { shown = idx; typeInto(prompts[idx]); }
          T.frame(watch);
        })();
      },
      stop: function () {
        T.clearAll();
        if (!video) return;
        // Same as VideoPlayer: hold the last frame and prompt while the slide animates out.
        video.loop = false;
        clearTimeout(pauseId);
        pauseId = setTimeout(function () { try { video.pause(); } catch (e) {} }, SLIDE_MS);
      }
    };
  }

  // ---------- Controller ----------
  var players = slides.map(function (s) {
    var kind = s.getAttribute('data-hc-slide');
    if (kind === 'terminal') return TerminalPlayer(s);
    if (kind === 'tokenmap') return TokenMapPlayer(s);
    if (kind === 'aivideo') return AiVideoPlayer(s);
    if (kind === 'video') return VideoPlayer(s);
    return { start: function () {}, stop: function () {} };
  });
  var DWELL_BY_KIND = { terminal: 12000, tokenmap: 9500, aivideo: 20670 - SLIDE_MS, video: 10960 - SLIDE_MS };
  var DWELL_STATIC = 7000;
  var DWELL = slides.map(function (s) {
    var kind = s.getAttribute('data-hc-slide');
    if (Object.prototype.hasOwnProperty.call(DWELL_BY_KIND, kind)) return DWELL_BY_KIND[kind];
    var explicit = parseInt(s.getAttribute('data-hc-dwell'), 10);
    return explicit || DWELL_STATIC;
  });
  var index = 0, autoplay = !REDUCED, visible = true, generation = 0, advanceId = null;

  slides.forEach(function (s, i) {
    var b = document.createElement('button');
    b.className = 'hc-dot-btn'; b.setAttribute('role', 'tab'); b.setAttribute('aria-label', 'Slide ' + (i + 1));
    b.innerHTML = '<span class="hc-dot-fill"></span>';
    b.addEventListener('click', function () { autoplay = !REDUCED; go(i); });
    dotsWrap.appendChild(b);
  });
  var dots = Array.prototype.slice.call(dotsWrap.children);

  function updateDots(i) { dots.forEach(function (d, k) { d.classList.toggle('is-active', k === i); d.setAttribute('aria-selected', k === i ? 'true' : 'false'); }); }

  function armAdvance(gen, i) {
    clearTimeout(advanceId);
    dots.forEach(function (d) { var f = d.querySelector('.hc-dot-fill'); if (f) { f.style.transition = 'none'; f.style.width = '0%'; } });
    fill = dots[i] ? dots[i].querySelector('.hc-dot-fill') : null;
    if (!fill) return;
    void fill.offsetWidth;
    if (!autoplay || !visible) return;
    fill.style.transition = 'width ' + DWELL[i] + 'ms linear'; fill.style.width = '100%';
    advanceId = setTimeout(function () { if (gen === generation) go((i + 1) % slides.length); }, DWELL[i]);
  }

  function onActivate(i) {
    generation++; var gen = generation;
    players.forEach(function (p, j) { if (j !== i) p.stop(); });
    track.style.transform = 'translateX(' + (-100 * i) + '%)';
    slides.forEach(function (s, j) { s.setAttribute('aria-hidden', j === i ? 'false' : 'true'); });
    updateDots(i);
    players[i].stop(); players[i].start();
    armAdvance(gen, i);
    // Map library is only needed for the token-map slide. Start it during the slide before.
    if (slides[i + 1] && slides[i + 1].getAttribute('data-hc-slide') === 'tokenmap') {
      players[i + 1].start();
    }
  }

  function go(i) { index = i; onActivate(i); }

  var prevBtn = root.querySelector('[data-hc-prev]');
  if (prevBtn) prevBtn.addEventListener('click', function () { autoplay = !REDUCED; go((index - 1 + slides.length) % slides.length); });
  var nextBtn = root.querySelector('[data-hc-next]');
  if (nextBtn) nextBtn.addEventListener('click', function () { autoplay = !REDUCED; go((index + 1) % slides.length); });

  root.setAttribute('tabindex', '0');
  root.addEventListener('keydown', function (e) {
    if (e.key === 'ArrowLeft') { autoplay = !REDUCED; go((index - 1 + slides.length) % slides.length); }
    else if (e.key === 'ArrowRight') { autoplay = !REDUCED; go((index + 1) % slides.length); }
  });

  document.addEventListener('visibilitychange', function () {
    if (document.hidden) { clearTimeout(advanceId); }
    else if (autoplay && visible) armAdvance(++generation, index);
  });

  if ('IntersectionObserver' in window) {
    new IntersectionObserver(function (entries) {
      visible = entries[0].isIntersecting;
      if (!visible) clearTimeout(advanceId);
      else if (autoplay) armAdvance(++generation, index);
    }, { threshold: 0.25 }).observe(root);
  }

  go(0);
})();