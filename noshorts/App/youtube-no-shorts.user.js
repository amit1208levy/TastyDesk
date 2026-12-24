// ==UserScript==
// @name         YouTube No Shorts
// @namespace    youtube-no-shorts
// @version      1.0.0
// @description  Hides every trace of Shorts on YouTube (desktop and mobile web)
// @match        https://www.youtube.com/*
// @match        https://m.youtube.com/*
// @run-at       document-start
// @grant        none
// @noframes
// ==/UserScript==

// Runs only on YouTube. Sends nothing, stores nothing, reads no account data.
(() => {
  'use strict';

  const LINK = 'a[href*="/shorts/"]';
  // One card: hidden when it links to a Short.
  const CARDS = [
    'ytd-rich-item-renderer', 'ytd-video-renderer', 'ytd-grid-video-renderer',
    'ytd-compact-video-renderer', 'ytd-playlist-video-renderer', 'ytd-notification-renderer',
    'yt-lockup-view-model', 'ytm-rich-item-renderer', 'ytm-video-with-context-renderer',
    'ytm-compact-video-renderer', 'ytm-playlist-video-renderer', 'ytm-notification-renderer',
  ];
  // Shelves and buttons that exist only for Shorts.
  const ALWAYS = [
    'ytd-reel-shelf-renderer', 'ytm-reel-shelf-renderer',
    'ytd-rich-shelf-renderer[is-shorts]',
    'ytd-rich-section-renderer:has(ytd-rich-shelf-renderer[is-shorts])',
    'ytm-shorts-lockup-view-model', 'ytm-shorts-lockup-view-model-v2',
    'ytm-rich-section-renderer:has(ytm-shorts-lockup-view-model)',
    `grid-shelf-view-model:has(${LINK})`,
    'ytd-guide-entry-renderer:has(a[title="Shorts"])',
    'ytd-mini-guide-entry-renderer[aria-label="Shorts"]',
    'ytd-mini-guide-entry-renderer:has(a[title="Shorts"])',
    'ytm-pivot-bar-item-renderer:has(.pivot-shorts)',
    'yt-tab-shape[tab-title="Shorts"]',
    '[data-no-shorts]',
  ];
  // One rule per selector, so one a browser rejects cannot disable the rest.
  const css = [...ALWAYS, ...CARDS.map((c) => `${c}:has(${LINK})`)]
    .map((s) => `${s}{display:none!important}`).join('\n');

  const style = document.createElement('style');
  style.textContent = css;
  const addStyle = () => {
    const root = document.head || document.documentElement;
    if (root && !style.isConnected) root.appendChild(style);
  };

  // Where a Shorts address should lead instead; null for any other address.
  const detour = (path) => {
    if (/^\/shorts(\/|$)/.test(path)) return '/';
    const channel = path.match(/^(\/(?:@[^/]+|(?:channel|c|user)\/[^/]+))\/shorts\/?$/);
    return channel ? `${channel[1]}/videos` : null;
  };
  let leaving = false;
  const checkAddress = () => {
    const to = detour(location.pathname);
    if (to && !leaving) {
      leaving = true;
      document.querySelectorAll('video').forEach((v) => v.pause());
      location.replace(to);
    }
  };

  // Tabs and filter chips carry no Shorts address, only the word itself.
  const LABELLED = 'yt-chip-cloud-chip-renderer, ytm-chip-cloud-chip-renderer, chip-shape,'
    + ' yt-tab-shape, [role="tab"], ytm-pivot-bar-item-renderer';
  const markLabels = () => {
    document.querySelectorAll(LABELLED).forEach((el) => {
      // YouTube reuses elements, so the mark must also come off.
      const isShorts = el.textContent.trim().toLowerCase() === 'shorts';
      if (isShorts !== el.hasAttribute('data-no-shorts')) el.toggleAttribute('data-no-shorts', isShorts);
    });
  };

  let queued = false;
  const update = () => {
    if (queued) return;
    queued = true;
    setTimeout(() => { queued = false; addStyle(); checkAddress(); markLabels(); }, 100);
  };

  addStyle();
  checkAddress();
  new MutationObserver(update).observe(document, { childList: true, subtree: true });
  ['yt-navigate-start', 'yt-navigate-finish', 'state-navigateend', 'popstate', 'pageshow']
    .forEach((e) => window.addEventListener(e, () => { leaving = false; checkAddress(); update(); }));
})();
