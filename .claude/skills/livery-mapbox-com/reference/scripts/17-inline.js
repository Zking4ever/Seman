const languages = [
  { code: 'en', name: 'English' },
  { code: 'ja', name: '日本語' }
];

let currentLangCode = 'en';
let hoverTimeout = null;

function initializeSwitcher() {
	languageSwitcher.style.display = "block";
  currentLangCode = Weglot.getCurrentLang();
  //console.log(`Weglot initialized. Current lang: ${currentLangCode}`)
  //currentLanguageSpan.textContent = getLanguageName(currentLangCode);
  currentLanguageSpan.textContent = Weglot.getCurrentLang().toUpperCase();
  buildDropdown();
}

function waitForWeglot() {
  if (window.Weglot && Weglot.initialized) {
    initializeSwitcher();
  } else if (window.Weglot) {
    Weglot.on("initialized", initializeSwitcher);
  } else {
    setTimeout(waitForWeglot, 100);
  }
}
waitForWeglot();

/*function getLanguageName(code) {
  const lang = languages.find(l => l.code === code);
  return lang ? lang.name : 'English';
}*/

const languageSwitcher = document.getElementById('languageSwitcher');
const languageButton = document.getElementById('languageButton');
const currentLanguageSpan = document.getElementById('currentLanguage');
const languageDropdown = document.getElementById('languageDropdown');

function buildDropdown() {
  languageDropdown.innerHTML = '';
  
  // Get path segments and determine available languages
  const pathSegments = window.location.pathname.split('/').filter(s => s);
  const availableLangs = languages.map(l => l.code).filter(c => c !== 'en');
  
  languages.forEach(lang => {
    const option = document.createElement('a');
    option.className = lang.code === currentLangCode 
        ? 'nav_lang-option is-active' 
        : 'nav_lang-option';
    option.textContent = lang.name;
    option.dataset.language = lang.code;

    // Clone segments and remove language code if present
    const segments = [...pathSegments];
    if (availableLangs.includes(segments[0])) segments.shift();

    // Build path: English = no prefix, other languages = language prefix
    let path = lang.code === 'en' ? '/' : `/${lang.code}/`;
    path += segments.join('/');

    // Create full URL
    const url = new URL(path, window.location.origin);
    url.search = window.location.search;
    url.hash = window.location.hash;

    option.href = url.toString();
    
    languageDropdown.appendChild(option);
  });
}

/* Click handler to open the dropdown */
languageButton.addEventListener('click', function(e) {
  const isOpen = languageButton.classList.contains('is-active');
  if (isOpen) {
    closeDropdown();
  } else {
    openDropdown();
  }
});

/* Click handler to close the dropdown */
document.addEventListener('click', function(e) {
  if (!languageSwitcher.contains(e.target)) {
    closeDropdown();
  }
});

/* Escape key handler to close the dropdown */
document.addEventListener('keydown', function(e) {
  if (e.key === 'Escape') {
    closeDropdown();
  }
});

// Only add hover events on non-touch devices
if (!('ontouchstart' in window)) {
  languageSwitcher.addEventListener('mouseenter', function() {
    clearTimeout(hoverTimeout);
    hoverTimeout = setTimeout(() => {
      openDropdown();
    }, 50);
  });

  languageSwitcher.addEventListener('mouseleave', function() {
    clearTimeout(hoverTimeout);
    hoverTimeout = setTimeout(() => {
      closeDropdown();
    }, 50);
  });
}

function openDropdown() {
  languageButton.classList.add('is-active');
  languageDropdown.classList.add('is-visible');
}

function closeDropdown() {
  languageButton.classList.remove('is-active');
  languageDropdown.classList.remove('is-visible');
}