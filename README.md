# STARDRIFT

A responsive, offline-ready single-file HTML5 arcade game built with pure HTML, CSS, and JavaScript — no external libraries or dependencies.

Open [index.html](index.html) in any mobile or desktop browser to play.

## Features
- **Single-File & Offline:** Entire game, styles, inline SVG icons, favicon, and synthesized Web Audio sound effects live inside `index.html`.
- **Mobile-First Controls:** Smooth relative touch-and-drag steering anywhere on screen (keeps your thumb off the ship), double-tap or tap **Pulse** when charged, plus full keyboard support (`Arrow` / `A`–`D` keys, `Space` for Pulse, `P`/`Esc` to pause, `Enter` to start/restart).
- **Dynamic Gameplay:**
  - Collect glowing **Stars** to build combo multipliers up to **x5**.
  - Grab **Shield** (absorbs one hit) and **Magnet** (pulls nearby stars) power-ups.
  - Dodge **Asteroids**, oscillating **Drones**, telegraphed **Comets**, and shifting **Gates**.
  - Charge the **Pulse** shockwave to vaporize nearby hazards for bonus points.
  - Earn **Close Call** bonuses for grazing hazards.
- **Gradual Difficulty & Biomes:** Smoothly transitions across 5 sky themes (*Dawn Horizon*, *Solar Dusk*, *Twilight Rift*, *Aurora Sky*, *Starlight Core*) as your level increases.
- **Persistence & Performance:** Local best score and mute preference saved via `localStorage` (with safe offline fallbacks), DPR capped at `2`, and layered vector rendering without heavy GPU blur filters for smooth play on low-end and mid-range Android devices.

## Android APK
A ready-to-install, signed, offline Android APK is included at [stardrift.apk](stardrift.apk) (`~70 KB`, package `com.stardrift.game`, Android 7.0+ / API 24–35).

- **Install:** Download `stardrift.apk` on your Android phone, open it, and allow "Install unknown apps" if prompted.
- **Features:** Fullscreen immersive mode with cutout/notch support, portrait lock, hardware-accelerated WebView, local storage persistence for high scores, Android back-button pause handling, adaptive app icon, and zero internet permission required.
- **Rebuild after editing `index.html`:** Run `./build-apk.sh` (requires Android SDK 35 + build-tools 35.0.0 + JDK 17).

