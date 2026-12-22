# The 2022 build, and what the port did with it

The Odin port follows the C++ source, in git history at `be6ef3a`. On December 22, 2026 the original's own code (all but the SDL window) and the port were given the same 15,146 commands, mostly random, one win included, and every screen matched, letters and colours.

## Kept

- **Numeric menus, answered with a number and Enter**, on a scrolling 80 by 45 terminal. The author: "I do this on purpose, because it is the most accessible UI on the planet."
- **The one level**, and moves that count turns too.
- **The warehouse can bump the guy**: when the floor below him is not clear, moving the warehouse up carries him along. When it reaches the top of the board, "1) Move Environment Up" is not offered until you turn it.
- "Invalid input!" for anything else.

## Changed

- **[0) Quit] is gone** from the main menu, with its question: a browser tab closes itself.
- **The font** is DINOBYTE (the author's choice), so cells are 6 by 8 instead of 8 by 8.
- **The level in progress is kept** in the browser, and opens again where it was left.
- **Touch screens** get a button for each choice, and only the left half of the terminal, bigger.
- What is typed stops at the end of the line.
