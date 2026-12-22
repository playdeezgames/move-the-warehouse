// The warehouse, after Level.cpp in the original: a 30 by 30 board that moves and turns around the guy.
package game

SIZE :: 30

LEVEL := [10]string {
	"##########",
	"#       ##",
	"# $    ###",
	"#. ## . ##",
	"# ####  ##",
	"#   #   ##",
	"#$$ #. ###",
	"# # # $@##",
	"# .    ###",
	"##########",
}
LEVEL_CORNER :: 10 // the warehouse starts in the middle of the board

Occupant :: enum u8 {
	None,
	Wall,
	Box,
	Character,
}

Cell :: struct {
	target:   bool,
	occupant: Occupant,
}

Level :: struct {
	cells: [SIZE][SIZE]Cell, // row, then column
	moves: int, // turns count too
}

reset_level :: proc(l: ^Level) {
	l^ = {}
	for line, row in LEVEL {
		for i in 0 ..< len(line) {
			l.cells[LEVEL_CORNER + row][LEVEL_CORNER + i], _ = cell_from(line[i])
		}
	}
}

cell_from :: proc(c: u8) -> (cell: Cell, ok: bool) {
	switch c {
	case ' ':
		return {}, true
	case '.':
		return {target = true}, true
	case '#':
		return {occupant = .Wall}, true
	case '$':
		return {occupant = .Box}, true
	case '*':
		return {target = true, occupant = .Box}, true
	case '@':
		return {occupant = .Character}, true
	case '+':
		return {target = true, occupant = .Character}, true
	}
	return {}, false
}

// The warehouse can go up while nothing of it is on the top row.
can_move :: proc(l: ^Level) -> bool {
	for cell in l.cells[0] do if cell.occupant != .None || cell.target do return false
	return true
}

// Moves everything up one row. The guy stays where he is if the floor below him is clear, and so does a box
// he is up against, if the floor below that is clear; otherwise the warehouse carries them along.
move_level :: proc(l: ^Level) {
	if !can_move(l) do return
	l.moves += 1
	stays: [SIZE][SIZE]bool
	for row in 0 ..< SIZE - 1 {
		for column in 0 ..< SIZE {
			if l.cells[row][column].occupant != .Character do continue
			next := l.cells[row + 1][column].occupant
			if next == .None {
				stays[row][column] = true
			} else if next == .Box && row + 2 < SIZE && l.cells[row + 2][column].occupant == .None {
				stays[row][column] = true
				stays[row + 1][column] = true
			}
		}
	}
	for row in 0 ..< SIZE - 1 {
		for column in 0 ..< SIZE {
			source := l.cells[row + 1][column]
			l.cells[row][column].target = source.target
			if stays[row][column] do continue
			l.cells[row][column].occupant = stays[row + 1][column] ? .None : source.occupant
		}
	}
	l.cells[SIZE - 1] = {}
}

// A quarter turn clockwise, guy and all.
rotate_level :: proc(l: ^Level) {
	l.moves += 1
	old := l.cells
	for row in 0 ..< SIZE {
		for column in 0 ..< SIZE do l.cells[column][SIZE - 1 - row] = old[row][column]
	}
}

is_winner :: proc(l: ^Level) -> bool {
	for row in l.cells {
		for cell in row do if cell.occupant == .Box && !cell.target do return false
	}
	return true
}
