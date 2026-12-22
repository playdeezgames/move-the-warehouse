// The scrolling 80 by 45 text screen, after Display.cpp in the original.
package game

import "core:fmt"

COLUMNS :: 80
ROWS :: 45
CELLS :: COLUMNS * ROWS

// The order of COLORS in web/index.html.
Color :: enum u8 {
	Black,
	Blue,
	Green,
	Red,
	Gray,
	Yellow,
	White,
}

Terminal :: struct {
	characters: [CELLS]u8, // 0 is blank
	colors:     [CELLS]Color,
	cursor:     int,
	color:      Color,
}

write_character :: proc(t: ^Terminal, c: u8) {
	t.characters[t.cursor] = c
	t.colors[t.cursor] = t.color
	t.cursor += 1
	if t.cursor < CELLS do return
	copy(t.characters[:], t.characters[COLUMNS:])
	copy(t.colors[:], t.colors[COLUMNS:])
	for i in CELLS - COLUMNS ..< CELLS do t.characters[i] = 0
	t.cursor -= COLUMNS
}

write_text :: proc(t: ^Terminal, text: string) {
	for i in 0 ..< len(text) do write_character(t, text[i])
}

// Fills up the line; with nothing written on it yet, that is a blank line.
write_line :: proc(t: ^Terminal, text := " ") {
	write_text(t, text)
	for t.cursor % COLUMNS != 0 do write_character(t, ' ')
}

write_count :: proc(t: ^Terminal, label: string, count: int) {
	buf: [64]u8
	write_line(t, fmt.bprintf(buf[:], "%s: %d", label, count))
}

rub_out :: proc(t: ^Terminal) {
	if t.cursor == 0 do return
	t.cursor -= 1
	t.characters[t.cursor] = 0
}
