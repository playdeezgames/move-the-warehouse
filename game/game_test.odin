#+build !js
package game

import "core:strings"
import "core:testing"

// The shortest walk (65 steps) for the level, as warehouse moves (1) and turns (2).
SOLUTION := "222122211111121111121212221222121121122211122211222112221212221222112212112221112221211212121111212221222112122211222122212211112221222122122211"

new_game :: proc() -> ^Game {
	g := new(Game, context.temp_allocator)
	init_game(g)
	return g
}

enter :: proc(g: ^Game, text: string) {
	for i in 0 ..< len(text) do type_key(g, text[i])
	type_key(g, ENTER)
}

// The row `up` rows above the prompt.
row :: proc(g: ^Game, up: int) -> string {
	at := (g.terminal.cursor / COLUMNS - up) * COLUMNS
	line := g.terminal.characters[at:][:COLUMNS]
	for &c in line do if c == 0 do c = ' '
	return strings.trim_right_space(string(line))
}

@(test)
menus :: proc(t: ^testing.T) {
	g := new_game()
	testing.expect_value(t, row(g, 3), "Main Menu:")
	testing.expect_value(t, row(g, 2), "1) Start")
	testing.expect_value(t, row(g, 0), ">")
	for text in ([]string{"", "0", "2", "11", "1 ", "x"}) {
		enter(g, text)
		testing.expect_value(t, g.state, State.Main_Menu)
		testing.expect_value(t, row(g, 5), "Invalid input!")
	}
	enter(g, "1")
	testing.expect_value(t, g.state, State.In_Play)
	testing.expect_value(t, row(g, 7), "Moves: 0")
	testing.expect_value(t, row(g, 5), "1) Move Environment Up")
	testing.expect_value(t, row(g, 4), "2) Rotate Environment Clockwise")
	testing.expect_value(t, row(g, 3), "3) Reset Environment")
	testing.expect_value(t, row(g, 2), "0) Abandon Game")
	testing.expect_value(t, row(g, 20), "          # # # $@##")
	enter(g, "2")
	testing.expect_value(t, row(g, 7), "Moves: 1")
	enter(g, "3")
	testing.expect_value(t, row(g, 7), "Moves: 0")
	enter(g, "0")
	testing.expect_value(t, row(g, 3), "Main Menu:")
}

@(test)
typing :: proc(t: ^testing.T) {
	g := new_game()
	type_key(g, BACKSPACE) // the prompt stays
	testing.expect_value(t, row(g, 0), ">")
	type_key(g, '9')
	type_key(g, BACKSPACE)
	type_key(g, 200) // not a character of the font's plain half
	for _ in 0 ..< 200 do type_key(g, 'a')
	testing.expect_value(t, g.typed, MAXIMUM_INPUT)
	testing.expect_value(t, len(row(g, 0)), MAXIMUM_INPUT + 1)
	choose(g, '1') // a button replaces what was typed
	testing.expect_value(t, g.state, State.In_Play)
	buf: [4]Choice
	testing.expect_value(t, len(choices(g, &buf)), 4)
}

@(test)
the_level_can_be_won :: proc(t: ^testing.T) {
	g := new_game()
	enter(g, "1")
	for i in 0 ..< len(SOLUTION) {
		testing.expect_value(t, g.state, State.In_Play)
		enter(g, SOLUTION[i:][:1])
	}
	testing.expect_value(t, g.state, State.Main_Menu)
	testing.expect_value(t, row(g, 5), "YOU WIN!")
	testing.expect_value(t, row(g, 7), "Total Moves: 144")
}

@(test)
the_top_of_the_board_stops_it :: proc(t: ^testing.T) {
	g := new_game()
	enter(g, "1")
	// Up against the right wall, the guy is carried along until the warehouse reaches the top.
	for _ in 0 ..< 3 do enter(g, "2")
	n := 0
	for can_move(&g.level) {
		enter(g, "1")
		n += 1
		if n > SIZE do testing.fail_now(t, "never stopped")
	}
	buf: [4]Choice
	testing.expect_value(t, choices(g, &buf)[0].key, u8('2'))
	testing.expect(t, row(g, 5) != "1) Move Environment Up")
	moves := g.level.moves
	enter(g, "1") // not offered: nothing happens
	testing.expect_value(t, g.level.moves, moves)
}

@(test)
four_turns_are_none :: proc(t: ^testing.T) {
	l: Level
	reset_level(&l)
	start := l.cells
	for i in 1 ..= 4 {
		rotate_level(&l)
		testing.expect_value(t, l.cells == start, i == 4)
	}
}

@(test)
bad_saves_change_nothing :: proc(t: ^testing.T) {
	buf: [SAVE_BYTES]u8
	g := new_game()
	testing.expect_value(t, save_game(g, buf[:]), "")
	enter(g, "1")
	good := strings.clone(save_game(g, buf[:]), context.temp_allocator)
	h := new_game()
	swap :: proc(s, a, b: string) -> string {
		r, _ := strings.replace(s, a, b, 1, context.temp_allocator)
		return r
	}
	for bad in ([]string{"", "x", "1", "1 0", good[:len(good) - 1], swap(good, "1 0", "2 0"), swap(good, "1 0", "1 -3"), swap(good, "$", " "), swap(good, "$", "@"), swap(good, "#", "?")}) {
		testing.expect(t, !load_game(h, bad))
		testing.expect_value(t, h.state, State.Main_Menu)
	}
	testing.expect(t, load_game(h, good))
	testing.expect_value(t, row(h, 7), "Moves: 0")
}

// A long random walk: nothing is lost, the board never overflows, and every position saves and loads.
@(test)
random_play :: proc(t: ^testing.T) {
	g, h := new_game(), new_game()
	enter(g, "1")
	seed: u32 = 12345
	want, want_targets := census(&g.level)
	for _ in 0 ..< 20_000 {
		seed = seed * 1664525 + 1013904223
		choose(g, (seed >> 16) % 5 < 3 ? '1' : '2')
		if g.state != .In_Play do choose(g, '1')
		have, have_targets := census(&g.level)
		if have != want || have_targets != want_targets do testing.fail_now(t, "something fell off the board")
		buf: [SAVE_BYTES]u8
		if !load_game(h, save_game(g, buf[:])) || h.level != g.level do testing.fail_now(t, "a position did not survive its save")
	}
}
