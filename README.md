# Sokoban (but you move the warehouse, not the guy)

One level of Sokoban, but the guy stays put and you move and turn the whole warehouse around him. TheGrumpyGameDev's entry for the SDL Enthusiasts 1K members GameJam (C++ and SDL, February 2022), rebuilt in Odin and WebAssembly in December 2026 by Claude Code, an AI agent, at the author's direction.

itch.io: https://thegrumpygamedev.itch.io/tggd-sdldiscordjam1

Type a number and press Enter. Put every `$` on a `.`.

```
tools/test.sh      # tests
tools/build.sh     # build/web
python3 -m http.server -d build/web 8101
```

Font: DINOBYTE by mby, https://mby.itch.io/dinobyte, CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/), unmodified, tinted when drawn. What was kept and what changed: `QUIRKS.md`. The C++ source is in git history at `be6ef3a` (`TGGD_sdldiscordjam1/`).
