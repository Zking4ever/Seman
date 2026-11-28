(() => {
  // CHANGE THIS to your Play Store link or the APK location, e.g.
  // 'assets/seman.apk' or 'https://play.google.com/store/apps/details?id=...'
  const DOWNLOAD_URL = 'assets/seman.apk';

  const buttons = [document.getElementById('dlBtn'), document.getElementById('dlBtn2')];
  const msg = document.getElementById('dlMsg');

  const say = (text) => { msg.textContent = text; };
  const unavailable = () => say('The pilot build is not published yet. Join the pilot list on the home page and we will tell you when it is ready.');

  function start() {
    if (!DOWNLOAD_URL) return unavailable();
    // external store links: just go there
    if (/^https?:\/\//i.test(DOWNLOAD_URL)) { window.location.href = DOWNLOAD_URL; return; }
    // local file: check it exists first
    fetch(DOWNLOAD_URL, { method: 'HEAD' })
      .then((r) => {
        if (!r.ok) return unavailable();
        say('Your download is starting. Open the file when it finishes.');
        const a = document.createElement('a');
        a.href = DOWNLOAD_URL; a.download = '';
        document.body.appendChild(a); a.click(); a.remove();
      })
      .catch(unavailable);
  }

  buttons.forEach((b) => b && b.addEventListener('click', start));
})();
