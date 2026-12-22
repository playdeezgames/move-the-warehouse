// Browser layer: hands the terminal to the page, takes typing and buttons, keeps the level in progress.
#+build js
package main

import "base:runtime"
import "warehouse:game"

foreign import page "page"
@(default_calling_convention = "contextless")
foreign page {
	present :: proc(characters, colors: [^]u8, cursor: i32) --- // 80 by 45 cells
	clear_choices :: proc() ---
	add_choice :: proc(key: i32, text: string) ---
	store_save :: proc(text: string) --- // "" forgets it
	fetch_save :: proc(buf: [^]u8, cap: i32) -> i32 ---
}

ctx: runtime.Context
state: game.Game
buf: [game.SAVE_BYTES]u8

main :: proc() {
	ctx = context
	game.init_game(&state)
	n := clamp(int(fetch_save(raw_data(buf[:]), i32(len(buf)))), 0, len(buf))
	game.load_game(&state, string(buf[:n]))
	show()
}

@(export)
type_key :: proc "c" (key: i32) {
	context = ctx
	game.type_key(&state, u8(key))
	show()
}

@(export)
choose :: proc "c" (key: i32) {
	context = ctx
	game.choose(&state, u8(key))
	show()
}

show :: proc() {
	store_save(game.save_game(&state, buf[:]))
	clear_choices()
	list: [4]game.Choice
	for choice in game.choices(&state, &list) do add_choice(i32(choice.key), choice.text)
	present(raw_data(state.terminal.characters[:]), cast([^]u8)raw_data(state.terminal.colors[:]), i32(state.terminal.cursor))
}
