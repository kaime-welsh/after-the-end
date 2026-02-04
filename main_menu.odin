package main

import rl "vendor:raylib"

@(private = "file")
Main_Menu_State :: enum {
	NONE,
	NEW_GAME,
	CONTINUE_GAME,
	OPTIONS,
}
@(private = "file")
current_state: Main_Menu_State = .NONE
@(private = "file")
previous_state: Main_Menu_State = .NONE

@(private = "file")
main_menu_buttons := []Button_Data {
	{
		"New Game",
		proc() {
			previous_state = current_state
			// current_state = .NEW_GAME
			gs.current_state = .IN_GAME
			load_game(new_game = true)
		},
		0.0,
	},
	{"Continue", proc() {previous_state = current_state; current_state = .CONTINUE_GAME}, 0.0},
	{"Options", proc() {previous_state = current_state; current_state = .OPTIONS}, 0.0},
	{"Exit", proc() {gs.should_quit = true}, 0.0},
}

update_main_menu :: proc() {
}

draw_main_menu :: proc() {
	rl.ClearBackground({15, 15, 15, 255})

	if rl.IsKeyPressed(.ESCAPE) do current_state = previous_state

	switch current_state {
	case .NONE:
		config := Layout_Config {
			bounds           = {0, 0, 100, GAME_HEIGHT},
			item_size        = {0, 0},
			dir              = .Vertical,
			gap              = 4,
			anim_offset      = {10, 0},
			enable_scrolling = false,
		}
		gui_layout_menu(config, main_menu_buttons)
	case .NEW_GAME:
		draw_new_game()
	case .CONTINUE_GAME:
		draw_continue_game()
	case .OPTIONS:
		draw_options()
	}
}

// NOTE: This is just here to test the layout engine for now
test_buttons: [dynamic]Button_Data
test_button_scroll: [2]f32
@(private = "file")
draw_new_game :: proc() {
	clear_dynamic_array(&test_buttons)
	for i in 0 ..< 9 {
		append(&test_buttons, Button_Data {
			label = "Yeet",
			on_click = proc() {},
			hover_time = 0.0,
		})
	}

	config := Layout_Config {
		bounds           = {0, 0, GAME_WIDTH, GAME_HEIGHT},
		item_size        = {0, 100},
		dir              = .Vertical,
		gap              = 4,
		max_per_line     = 5,
		enable_scrolling = true,
	}
	gui_layout_menu(config, test_buttons[:], &test_button_scroll)
}

@(private = "file")
draw_continue_game :: proc() {}

@(private = "file")
draw_options :: proc() {}
