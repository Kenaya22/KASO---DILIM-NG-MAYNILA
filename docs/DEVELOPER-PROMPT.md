# Developer Prompt — K & A Studios Loading Page, Home Page, Downloadable Build

Copy everything below the line and give it to the developer (or paste it into Claude Code / another AI coding tool).

---

## Project

**Kaso: Dilim ng Maynila** is a Filipino webtoon-style detective / spot-the-clue game by **K & A Studios**.
It's plain HTML + CSS + JavaScript with no framework and no build step. It runs on a fixed **1280×720 (16:9) landscape stage** that scales to the screen.

- Entry: `index.html` → loads `js/*.js` in order → `js/game.js` boots with `(window.ART_READY || Promise.resolve()).then(title, title)`
- Screens are rendered with `show(html)` into `#stage`; buttons use `tap(el, fn)`
- All UI text is bilingual with `L('Filipino', 'English')`
- Audio: `SFX` in `js/audio.js` (WebAudio, no audio files)
- Already has: PWA (`manifest.json`, `sw.js`), GitHub Pages workflow, `tools/build.py` (itch.io zip + single HTML file)
- Fonts in use: Anton, Bangers, Kalam, Oswald, Special Elite. Palette: dark noir `#0e0c14`, gold accents, rain overlay

Keep this style. Do not add a framework. Do not break saves (`localStorage` key `kaso-dilim-save-v1`), Developer Mode, the language switch, or offline play.

---

## TASK 1 — K & A Studios Loading Page (splash / boot screen)

Make a studio loading screen that shows **first, every time the game opens**, before the Home Page.

**Sequence (about 4–6 seconds total):**
1. **Black screen** (0.3s), then a soft rain sound fades in.
2. **K & A Studios logo reveal:**
   - The letters **"K & A"** appear large and centered (Anton or Bangers), gold `#d4a84a` with a subtle glow.
   - The **"&"** is drawn with an animated stroke (SVG `stroke-dasharray` draw-on), or flashes in like a lightning strike (white flash + "KIDLAT" style).
   - **"STUDIOS"** fades in underneath with wide letter-spacing (Oswald, small, off-white).
   - Optional tagline under it: *"Mga kuwentong Pilipino."* / *"Filipino stories."* (use `L()`).
   - One SFX hit when the logo locks in (reuse `SFX` or add a short thunder/impact sound).
3. **"Presents"** fades in → fades out.
4. **Game loading bar:**
   - Noir-style progress bar (thin gold line, or a flip-clock percentage `000% → 100%`).
   - Progress must be **real**: tie it to font loading (`document.fonts.ready`), `window.ART_READY` (illustrations from `js/artimg.js`), and the cover image. Never show 100% before the game is ready.
   - Rotating loading tips under the bar in Filipino/English, e.g. "Tip: Pindutin ang TUTOL! kapag may kasinungalingan." / "Tip: Press OBJECTION! when you catch a lie."
   - Small text at the bottom: `v1.x · © 2026 K & A Studios`.
5. When loading is done: show **"PINDUTIN PARA MAGSIMULA / TAP TO START"** (pulsing), then fade to the Home Page on tap.
   - That tap also unlocks audio (browsers need a user tap before WebAudio plays), so music can start on the Home Page.

**Rules:**
- **Skip:** tapping during the logo jumps straight to the loading bar. If the game has been opened before (save a flag), the logo part can be shortened to about 1.5s.
- Works offline (no external assets except the Google Fonts already used, with a fallback font).
- Respects `prefers-reduced-motion` (fades only, no flashing).
- Fits the 1280×720 stage at every screen size, landscape. Keep the existing rotate-phone message for portrait.
- Code: add a `splash()` function in `js/game.js` (or a new `js/splash.js` loaded before `game.js`), and change the boot line so it runs `splash()` → then `title()`.
- Add a "Studio intro / Ipakita ang intro" button to Developer Mode → scenes, so it can be replayed for testing.
- Also make a **studio logo file**: `assets/ka-studios-logo.svg` (+ a PNG export, 1024×1024 with transparent background) to use in credits, the store page and the app icon.

---

## TASK 2 — Home Page (redesign the title screen)

Redesign `title()` in `js/game.js` into a full Home Page / Main Menu. Keep every current function working.

**Layout (1280×720):**
- **Background:** `assets/cover.jpg` with slow parallax/zoom (Ken Burns), rain overlay, occasional lightning flash, flickering neon/streetlight glow. Noir-jazz music (`SFX.music('noir')`).
- **Game logo** at the top left or center: "KASO" big (Anton) + "DILIM NG MAYNILA" under it (Special Elite or Oswald), with a red/gold accent.
- **Main menu** (big, easy to tap, with tap/hover SFX):
  - **ITULOY ▶ / CONTINUE ▶** (only if there's a save, show case # and phase in small text)
  - **BAGONG LARO / NEW GAME** (keep the confirm dialog)
  - **SAVE / LOAD**
  - **MGA KASO / CASES** (chapter select, shows locked/unlocked and stars)
  - **MEDALYA / MEDALS**
  - **SETTINGS ⚙** (volume, language, Developer Mode, fullscreen)
  - **I-DOWNLOAD / DOWNLOAD** (see Task 3)
  - **CREDITS** (with the K & A Studios logo)
- **Top right:** FILIPINO / ENGLISH switch (keep it), fullscreen ⛶, sound on/off.
- **Bottom:** `© 2026 K & A Studios` · version number · "Kabanata 1–3".
- **Player stats card** (small, optional): cases solved x/9, ₱ money, medals x/13, Anino clues found.
- **Animations:** menu buttons slide in one after another after the splash; selected button gets a gold underline / "case file stamp" look.
- Gamepad/keyboard support: arrow keys + Enter, Esc = back.

---

## TASK 3 — Make the game downloadable (like HNK)

Players must be able to **download and install** the game, not only play it in the browser.

**A. In-game "I-DOWNLOAD / DOWNLOAD" button (Home Page + Settings)**
- Opens a panel with these choices:
  1. **I-install ang App (PWA)** — use the `beforeinstallprompt` event to show a real "Install" button on Android/Chrome/Edge/desktop. On iPhone, show steps: Share → Add to Home Screen. Hide the option when already installed (`display-mode: standalone`).
  2. **Android (APK)** — link to the latest `.apk` on GitHub Releases.
  3. **Windows (.exe) / Mac / Linux** — link to the desktop builds on GitHub Releases.
  4. **Offline HTML file** — link to the single `kaso-dilim-ng-maynila.html` from `tools/build.py`.
  5. **itch.io** page link.
- Download links come from one config (`js/config.js` → `DOWNLOADS = { apk, win, mac, linux, html, itch }`) so they're easy to update. Hide any link that's empty.

**B. Android APK**
- Wrap the web game with **Capacitor** (or Bubblewrap/TWA). App id: `com.kastudios.kaso`, name "Kaso: Dilim ng Maynila", landscape-locked, fullscreen/immersive, splash screen = K & A Studios logo on `#0e0c14`.
- App icons from `assets/icon-512.png` (all Android sizes, adaptive icon).
- Saves still use localStorage and must survive app updates.
- Produce a signed release APK (and AAB for Google Play). Keep the keystore **out of git** (use a GitHub Actions secret).

**C. Desktop (Windows / Mac / Linux)**
- Wrap with **Electron** or **Tauri**: window 1280×720, resizable, F11 fullscreen, no browser menu bar, app icon, offline.
- Windows: `.exe` installer (NSIS) + portable `.zip`. Mac: `.dmg`. Linux: `.AppImage`.

**D. Automatic builds (GitHub Actions)**
- New workflow `.github/workflows/release.yml`: when a tag `v*` is pushed (e.g. `v1.0.0`), build the web zip, single HTML, APK, and desktop builds, then attach them all to a **GitHub Release**.
- Keep the existing GitHub Pages deploy working.
- Bump `VERSION` in `sw.js` and the version shown in the game from one place.

**E. Download / landing web page** (`download.html` or a section on GitHub Pages)
- Hero with cover art + K & A Studios logo, short description (Filipino + English), screenshots, and big download buttons: **Play in Browser**, **Android APK**, **Windows**, **Mac**, **Linux**, **itch.io**.
- Auto-detect the visitor's device and highlight the right button.
- Mobile friendly.

---

## Done when

- [ ] Opening the game shows the K & A Studios splash → real loading bar → tap to start → new Home Page
- [ ] Splash can be skipped and can be replayed from Developer Mode
- [ ] Every old title-screen function still works (continue, new game, save/load, language, fullscreen, Developer Mode)
- [ ] Old saves load with no data lost
- [ ] Works offline after first load; `sw.js` caches every new file (bump `VERSION`)
- [ ] Download button works: PWA install, APK, desktop, HTML file, itch.io
- [ ] APK installs and runs on an Android phone in landscape; desktop build runs on Windows
- [ ] Pushing a `v*` tag creates a GitHub Release with every download file
- [ ] All new text is in Filipino and English
- [ ] README updated (new sections: Studio splash, Home Page, Downloads/Release)
- [ ] Tested on Android Chrome, iPhone Safari, and desktop Chrome at 16:9 and other screen sizes
