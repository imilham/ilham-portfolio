(function () {
  var widgetId = null;

  function mountTurnstile() {
    var el = document.getElementById('cf-turnstile-box');
    if (!el) return;
    var siteKey = (el.getAttribute('data-sitekey') || '').trim();
    if (!siteKey) return;
    if (el.getAttribute('data-rendered-key') === siteKey) return;

    if (window.turnstile && typeof window.turnstile.render === 'function') {
      el.innerHTML = '';
      el.setAttribute('data-rendered-key', siteKey);
      widgetId = window.turnstile.render(el, {
        sitekey: siteKey,
        theme: 'dark'
      });
    }
  }

  window.addEventListener('reset-turnstile', function () {
    if (window.turnstile && widgetId !== null) {
      try {
        window.turnstile.reset(widgetId);
      } catch (_) {}
    }
  });

  if (typeof MutationObserver !== 'undefined') {
    var observer = new MutationObserver(mountTurnstile);
    observer.observe(document.documentElement, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ['data-sitekey']
    });
  }

  window.addEventListener('load', mountTurnstile);
  setInterval(mountTurnstile, 600);
})();
