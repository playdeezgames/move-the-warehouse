// The level in progress as text: version, moves, then the board, one character a cell ('+' is the guy on a
// target). Raise SAVE_VERSION if the level or the rules change.
package game

import "core:fmt"
import "core:strconv"
import "core:strings"

SAVE_VERSION :: 1
SAVE_BYTES :: SIZE * SIZE + 32
MAXIMUM_MOVES :: 1_000_000_000

// "" when no level is being played.
save_game :: proc(g: ^Game, buf: []u8) -> string {
	if g.state != .In_Play do return ""
	b := strings.builder_from_bytes(buf)
	fmt.sbprintf(&b, "%d %d ", SAVE_VERSION, g.level.moves)
	for row in g.level.cells {
		for cell in row {
			c: u8 = cell.target ? '.' : ' '
			switch cell.occupant {
			case .Wall:
				c = '#'
			case .Box:
				c = cell.target ? '*' : '$'
			case .Character:
				c = cell.target ? '+' : '@'
			case .None:
			}
			strings.write_byte(&b, c)
		}
	}
	return strings.to_string(b)
}

// Goes straight back to the level. False, and nothing changed, if anything about the save is wrong.
load_game :: proc(g: ^Game, text: string) -> bool {
	rest := text
	version, version_ok := strings.split_iterator(&rest, " ")
	moves_text, moves_ok := strings.split_iterator(&rest, " ")
	if !version_ok || !moves_ok || version != "1" || len(rest) != SIZE * SIZE do return false
	#assert(SAVE_VERSION == 1)
	l: Level
	ok: bool
	l.moves, ok = strconv.parse_int(moves_text, 10)
	if !ok || l.moves < 0 || l.moves > MAXIMUM_MOVES do return false
	for i in 0 ..< len(rest) {
		l.cells[i / SIZE][i % SIZE], ok = cell_from(rest[i])
		if !ok do return false
	}
	start: Level
	reset_level(&start)
	have, have_targets := census(&l)
	want, want_targets := census(&start)
	if have != want || have_targets != want_targets || is_winner(&l) do return false
	g.level = l
	g.state = .In_Play
	g.typed = 0
	g.terminal = {}
	show_level(g)
	return true
}

@(private)
census :: proc(l: ^Level) -> (count: [Occupant]int, targets: int) {
	for row in l.cells {
		for cell in row {
			count[cell.occupant] += 1
			if cell.target do targets += 1
		}
	}
	return
}
