(() => {
  const STORAGE_KEY = 'three-swift-doc-language';
  const JS_LANGUAGES = new Set(['js', 'javascript', 'mjs']);
  const SWIFT_LANGUAGES = new Set(['swift']);
  const CODE_BLOCK_SELECTOR = '.theme-code-block';
  const HIDDEN_CLASS = 'three-pair-hidden';
  const pairs = [];
  let currentLanguage = 'js';

  try {
    const stored = window.localStorage.getItem(STORAGE_KEY);
    if (stored === 'swift' || stored === 'js') currentLanguage = stored;
  } catch {
    // Storage can be unavailable in private or embedded contexts.
  }

  function languageOf(block) {
    const pre = block.matches && block.matches('pre') ? block : block.querySelector('pre');
    if (!pre) return null;
    const candidates = [pre, pre.querySelector('code')];
    for (const element of candidates) {
      if (!element) continue;
      const value =
        typeof element.className === 'string'
          ? element.className
          : element.getAttribute('class') || '';
      const match = value.match(/language-([A-Za-z0-9_-]+)/);
      if (match) return match[1].toLowerCase();
    }
    return null;
  }

  function isCodeBlock(element) {
    return Boolean(element && element.matches && element.matches(CODE_BLOCK_SELECTOR));
  }

  function nextCodeBlock(element) {
    let sibling = element.nextElementSibling;
    while (sibling) {
      if (isCodeBlock(sibling)) return sibling;
      const tag = sibling.tagName;
      if (tag === 'SCRIPT' || tag === 'STYLE' || tag === 'LINK' || tag === 'TEMPLATE') {
        sibling = sibling.nextElementSibling;
        continue;
      }
      return null;
    }
    return null;
  }

  function applyLanguage(language) {
    currentLanguage = language;
    for (const pair of pairs) {
      const jsSelected = language === 'js';
      pair.jsBlock.classList.toggle(HIDDEN_CLASS, !jsSelected);
      pair.swiftBlock.classList.toggle(HIDDEN_CLASS, jsSelected);
      for (const button of pair.buttons) {
        const selected = button.dataset.threeLanguage === language;
        button.setAttribute('aria-selected', selected ? 'true' : 'false');
        button.classList.toggle('three-pair-button-selected', selected);
      }
    }
  }

  function selectLanguage(language, persist) {
    applyLanguage(language);
    if (persist) {
      try {
        window.localStorage.setItem(STORAGE_KEY, language);
      } catch {
        // Ignore storage failures.
      }
    }
  }

  function buildToolbar(jsBlock, swiftBlock) {
    const toolbar = document.createElement('div');
    toolbar.className = 'three-pair-toolbar';
    toolbar.setAttribute('data-three-pair-toolbar', '');

    const switcher = document.createElement('div');
    switcher.className = 'three-pair-switch';
    switcher.setAttribute('role', 'tablist');
    switcher.setAttribute('aria-label', 'Example language');

    const entries = [
      {language: 'js', label: 'Three.js'},
      {language: 'swift', label: 'Three.swift'},
    ];
    const buttons = [];
    for (const entry of entries) {
      const button = document.createElement('button');
      button.type = 'button';
      button.className = 'three-pair-button';
      button.dataset.threeLanguage = entry.language;
      button.setAttribute('role', 'tab');
      button.setAttribute('aria-selected', 'false');
      button.textContent = entry.label;
      button.addEventListener('click', () => selectLanguage(entry.language, true));
      buttons.push(button);
      switcher.appendChild(button);
    }
    toolbar.appendChild(switcher);

    jsBlock.parentNode.insertBefore(toolbar, jsBlock);
    jsBlock.dataset.threePair = 'js';
    swiftBlock.dataset.threePair = 'swift';
    jsBlock.dataset.threeUnpaired = 'false';

    pairs.push({jsBlock, swiftBlock, toolbar, buttons});
  }

  function enhance(root) {
    const blocks = Array.from(root.querySelectorAll(CODE_BLOCK_SELECTOR));
    let added = 0;
    for (let index = 0; index < blocks.length; index += 1) {
      const jsBlock = blocks[index];
      if (jsBlock.dataset.threePair) continue;
      const language = languageOf(jsBlock);
      if (!JS_LANGUAGES.has(language)) continue;
      const swiftBlock = nextCodeBlock(jsBlock);
      if (!swiftBlock || swiftBlock.dataset.threePair) continue;
      if (!SWIFT_LANGUAGES.has(languageOf(swiftBlock))) continue;
      buildToolbar(jsBlock, swiftBlock);
      added += 1;
    }
    if (added > 0 || pairs.length > 0) applyLanguage(currentLanguage);
    return added;
  }

  let scheduled = false;
  function scheduleEnhance() {
    if (scheduled) return;
    scheduled = true;
    window.requestAnimationFrame(() => {
      scheduled = false;
      enhance(document);
    });
  }

  function start() {
    enhance(document);
    if (typeof MutationObserver !== 'undefined') {
      const observer = new MutationObserver((mutations) => {
        for (const mutation of mutations) {
          if (mutation.type === 'childList' && (mutation.addedNodes.length || mutation.removedNodes.length)) {
            scheduleEnhance();
            return;
          }
        }
      });
      observer.observe(document.body, {childList: true, subtree: true});
    }
    window.addEventListener('storage', (event) => {
      if (event.key !== STORAGE_KEY) return;
      if (event.newValue === 'js' || event.newValue === 'swift') {
        applyLanguage(event.newValue);
      }
    });
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', start, {once: true});
  } else {
    start();
  }
})();
