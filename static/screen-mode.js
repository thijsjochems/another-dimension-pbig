/*
 * screen-mode.js — gedeelde "scherm-resolutie" toggle voor de Murder Mystery game.
 *
 * Wat het doet:
 *   - PORTRAIT (standaard): niets verandert. De pagina rendert exact zoals op het
 *     grote portrait-scherm waarvoor het ontworpen is.
 *   - LANDSCAPE: dezelfde portrait-layout wordt als geheel verkleind (scale-to-fit)
 *     zodat 'ie volledig op een breed laptop-scherm past, met donkere balken
 *     links/rechts. De layout zelf verandert NIET — alleen de schaal.
 *
 *   De keuze wordt onthouden in localStorage (per browser/scherm).
 *   De toggle-knop is verborgen en verschijnt pas na "wiebelen" met de muis,
 *   net als de andere verborgen dev-knoppen in het spel.
 *
 * Aanpassen aan jouw grote scherm:
 *   Zet DESIGN_W / DESIGN_H hieronder op de resolutie van het portrait-scherm
 *   waarvoor de game gemaakt is. Standaard 1080 x 1920 (Full HD, staand).
 */
(function () {
    'use strict';

    // ===== CONFIG — pas aan op de resolutie van je grote portrait-scherm =====
    var DESIGN_W = 1080;   // breedte grote scherm (portrait)
    var DESIGN_H = 1920;   // hoogte grote scherm (portrait)
    var STORAGE_KEY = 'screenMode';   // 'portrait' | 'landscape'

    function getMode() {
        var m = null;
        try { m = localStorage.getItem(STORAGE_KEY); } catch (e) {}
        return m === 'landscape' ? 'landscape' : 'portrait';
    }

    function saveMode(mode) {
        try { localStorage.setItem(STORAGE_KEY, mode); } catch (e) {}
    }

    // ===== Styles injecteren =====
    function injectStyles() {
        var style = document.createElement('style');
        style.id = 'sm-styles';
        style.textContent =
            'html.sm-landscape { overflow: hidden !important; width: 100%; height: 100%;' +
            '  background: var(--color-bg, #001C0F); }' +

            'body.sm-landscape {' +
            '  position: absolute !important;' +
            '  top: 0 !important; left: 0 !important;' +
            '  width: ' + DESIGN_W + 'px !important;' +
            '  height: ' + DESIGN_H + 'px !important;' +
            '  min-height: ' + DESIGN_H + 'px !important;' +
            '  max-width: none !important;' +
            '  overflow: hidden !important;' +
            '  transform-origin: top left;' +
            '}' +

            /* Logo kleiner in landscape zodat het niet in de weg zit */
            'body.sm-landscape .footer-logo {' +
            '  max-width: 220px !important;' +
            '  width: 40% !important;' +
            '  opacity: 0.5 !important;' +
            '}' +

            /* Verborgen toggle-knop (verschijnt na wiebelen) */
            '#sm-toggle {' +
            '  position: fixed; top: 12px; right: 12px;' +
            '  z-index: 2147483647;' +
            '  background: rgba(84, 252, 188, 0.1); color: #54FCBC;' +
            '  border: 1px solid #54FCBC; border-radius: 4px;' +
            '  padding: 8px 14px; font-size: 13px; line-height: 1;' +
            '  font-family: "Courier New", Courier, monospace;' +
            '  cursor: pointer; white-space: nowrap;' +
            '  opacity: 0; pointer-events: none;' +
            '  transition: opacity 0.3s ease;' +
            '  box-shadow: 0 0 10px rgba(84, 252, 188, 0.3);' +
            '}' +
            '#sm-toggle.sm-visible { opacity: 1; pointer-events: auto; }' +
            '#sm-toggle:hover { background: rgba(84, 252, 188, 0.2);' +
            '  box-shadow: 0 0 14px rgba(84, 252, 188, 0.5); }';

        (document.head || document.documentElement).appendChild(style);
    }

    // ===== Schaal berekenen (scale-to-fit, gecentreerd) =====
    function applyScale() {
        if (getMode() !== 'landscape') return;
        var vw = window.innerWidth;
        var vh = window.innerHeight;
        var s = Math.min(vw / DESIGN_W, vh / DESIGN_H);
        var x = (vw - DESIGN_W * s) / 2;
        var y = (vh - DESIGN_H * s) / 2;
        document.body.style.transform =
            'translate(' + x + 'px, ' + y + 'px) scale(' + s + ')';
    }

    // ===== Modus toepassen =====
    function applyMode(mode) {
        var landscape = mode === 'landscape';
        document.documentElement.classList.toggle('sm-landscape', landscape);
        document.body.classList.toggle('sm-landscape', landscape);
        if (landscape) {
            applyScale();
        } else {
            document.body.style.transform = '';
        }
        updateButton(mode);
    }

    function setMode(mode) {
        saveMode(mode);
        applyMode(mode);
    }

    // ===== Toggle-knop =====
    var toggleBtn = null;

    function updateButton(mode) {
        if (!toggleBtn) return;
        toggleBtn.textContent =
            mode === 'landscape' ? '📐 Scherm: Landscape' : '📐 Scherm: Portrait';
    }

    function createButton() {
        toggleBtn = document.createElement('button');
        toggleBtn.id = 'sm-toggle';
        toggleBtn.type = 'button';
        toggleBtn.addEventListener('click', function () {
            setMode(getMode() === 'landscape' ? 'portrait' : 'landscape');
            revealButton(); // zichtbaar houden na klik
        });
        // Buiten <body> hangen zodat de knop NIET mee-schaalt in landscape.
        document.documentElement.appendChild(toggleBtn);
        updateButton(getMode());
    }

    // ===== Wiebel-detectie (zelfde idee als dev-controls in game.html) =====
    var moves = [];
    var hideTimer = null;

    function revealButton() {
        if (!toggleBtn) return;
        toggleBtn.classList.add('sm-visible');
        if (hideTimer) clearTimeout(hideTimer);
        hideTimer = setTimeout(function () {
            toggleBtn.classList.remove('sm-visible');
            moves = [];
        }, 5000);
    }

    function onMouseMove() {
        var now = Date.now();
        moves.push(now);
        moves = moves.filter(function (t) { return now - t < 2000; });
        if (moves.length >= 5) {
            revealButton();
        }
    }

    // ===== Init =====
    function init() {
        injectStyles();
        createButton();
        applyMode(getMode());
        document.addEventListener('mousemove', onMouseMove);
        window.addEventListener('resize', applyScale);
        window.addEventListener('orientationchange', applyScale);
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }
})();
