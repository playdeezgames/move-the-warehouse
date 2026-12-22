# CLAUDE.md

## Project

**Sokoban (but you move the warehouse, not the guy)** is TheGrumpyGameDev's 2022 C++/SDL jam entry, ported to Odin / `js_wasm32` on December 22, 2026. The C++ source is the **reference** and is in git history at `be6ef3a`. `QUIRKS.md` lists what was kept and what changed.

## Layout

- `game/` (package `game`, no JS): `level.odin` (the warehouse), `terminal.odin` (the scrolling text screen), `game.odin` (menus and typing), `save.odin`. `game_test.odin` is `#+build !js` and holds a solution.
- `src/web/main.odin` (`#+build js`): hands the terminal and the choices to the page, takes typing and buttons, stores the save. Imports `warehouse:game` through `-collection:warehouse=.`.
- `web/index.html`: draws the font sheet tinted, input, touch buttons, `localStorage` (`move-the-warehouse:save`), footer credits and back links, and a hidden LootLocker feedback link (`LL_KEY` empty: no LootLocker game yet, the author's call). `__BUILD__` is stamped by `tools/build.sh`.
- `assets/dinobyte/`: the font sheet, unmodified, and its licence note. CC BY 4.0: the credit on the page and in the itch copy must stay.

## Commands

```bash
tools/test.sh               # native tests, wasm type check
tools/build.sh [--size]     # build/web
tools/make_shots.sh         # screenshots of the real build (headless Chrome + tools/shot.html), then the cover
tools/pages.sh              # shipping build to docs/ for GitHub Pages; never commits or pushes
tools/ship.sh [--push]      # test, size build, zip; pushes to itch ONLY with --push. shippit.sh wraps it
```

## Rules (from the vault, `/home/yermom/git/bok-of-splorr/splorr`, `Home.md` first; note `Games/Sokoban (but you move the warehouse, not the guy).md`)

- Never `git push` or ship unless the user says so ("push" is `git push`; "ship" is itch.io). One ship a day through Coxswain (`ship_today` first).
- The numeric menus, Enter included, are deliberate. Keep them, and do not describe them as a problem.
- Keep the itch address and channels (`tggd-sdldiscordjam1`).
- Changing the level, a rule or the save: raise `SAVE_VERSION`.
