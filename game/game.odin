// The numeric menus, after MainMenu.cpp and InPlay.cpp in the original.
package game

State :: enum {
	Main_Menu,
	In_Play,
}

BACKSPACE :: 8
ENTER :: 10
MAXIMUM_INPUT :: COLUMNS - 2 // the prompt and what is typed stay on one line

Game :: struct {
	state:    State,
	level:    Level,
	terminal: Terminal,
	input:    [MAXIMUM_INPUT]u8,
	typed:    int,
}

init_game :: proc(g: ^Game) {
	g^ = {}
	show_main_menu(g)
}

// One typed character, BACKSPACE or ENTER.
type_key :: proc(g: ^Game, key: u8) {
	switch key {
	case BACKSPACE:
		if g.typed > 0 {
			g.typed -= 1
			rub_out(&g.terminal)
		}
	case ENTER:
		write_line(&g.terminal)
		command := g.typed == 1 ? g.input[0] : 0
		g.typed = 0
		if g.state == .Main_Menu do main_menu_command(g, command)
		else do in_play_command(g, command)
	case 32 ..< 127:
		if g.typed < len(g.input) {
			g.input[g.typed] = key
			g.typed += 1
			write_character(&g.terminal, key)
		}
	}
}

// What a button does: the number and Enter, in place of anything half typed.
choose :: proc(g: ^Game, key: u8) {
	for g.typed > 0 do type_key(g, BACKSPACE)
	type_key(g, key)
	type_key(g, ENTER)
}

@(private)
main_menu_command :: proc(g: ^Game, command: u8) {
	if command == '1' {
		reset_level(&g.level)
		g.state = .In_Play
		show_level(g)
	} else {
		invalid_input(g)
		show_main_menu(g)
	}
}

@(private)
in_play_command :: proc(g: ^Game, command: u8) {
	t := &g.terminal
	switch command {
	case '0':
		g.state = .Main_Menu
		show_main_menu(g)
		return
	case '1':
		move_level(&g.level)
		if is_winner(&g.level) {
			draw_level(g)
			t.color = .Gray
			write_count(t, "Total Moves", g.level.moves)
			write_line(t)
			t.color = .Green
			write_line(t, "YOU WIN!")
			g.state = .Main_Menu
			show_main_menu(g)
			return
		}
	case '2':
		rotate_level(&g.level)
	case '3':
		reset_level(&g.level)
	case:
		invalid_input(g)
	}
	show_level(g)
}

@(private)
invalid_input :: proc(g: ^Game) {
	g.terminal.color = .Red
	write_line(&g.terminal)
	write_line(&g.terminal, "Invalid input!")
}

Choice :: struct {
	key:  u8,
	text: string,
}

// The choices on offer, as they are listed.
choices :: proc(g: ^Game, buf: ^[4]Choice) -> []Choice {
	if g.state == .Main_Menu {
		buf[0] = {'1', "Start"}
		return buf[:1]
	}
	n := 0
	if can_move(&g.level) {
		buf[0] = {'1', "Move Environment Up"}
		n = 1
	}
	buf[n] = {'2', "Rotate Environment Clockwise"}
	buf[n + 1] = {'3', "Reset Environment"}
	buf[n + 2] = {'0', "Abandon Game"}
	return buf[:n + 3]
}

@(private)
show_choices :: proc(g: ^Game) {
	t := &g.terminal
	t.color = .Yellow
	buf: [4]Choice
	for choice in choices(g, &buf) {
		write_character(t, choice.key)
		write_text(t, ") ")
		write_line(t, choice.text)
	}
	write_line(t)
	t.color = .Gray
	write_character(t, '>')
}

@(private)
show_main_menu :: proc(g: ^Game) {
	write_line(&g.terminal)
	g.terminal.color = .Green
	write_line(&g.terminal, "Main Menu:")
	show_choices(g)
}

@(private)
show_level :: proc(g: ^Game) {
	draw_level(g)
	g.terminal.color = .Gray
	write_count(&g.terminal, "Moves", g.level.moves)
	write_line(&g.terminal)
	show_choices(g)
}

@(private)
draw_level :: proc(g: ^Game) {
	t := &g.terminal
	for row in g.level.cells {
		for cell in row {
			c: u8 = ' '
			switch cell.occupant {
			case .Wall:
				t.color, c = .Blue, '#'
			case .Character:
				t.color, c = .White, '@'
			case .Box:
				if cell.target do t.color, c = .Green, '*'
				else do t.color, c = .Red, '$'
			case .None:
				if cell.target do t.color, c = .Yellow, '.'
			}
			write_character(t, c)
		}
		write_line(t)
	}
}
