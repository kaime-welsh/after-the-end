package main

import rl "vendor:raylib"

GAME_WIDTH :: 480
GAME_HEIGHT :: 270

is_fullscreen: bool = false
last_window_resolution: [2]i32

toggle_fullscreen :: proc() {
	rl.ToggleBorderlessWindowed()
	if !is_fullscreen {
		last_window_resolution = {rl.GetScreenWidth(), rl.GetScreenHeight()}
		rl.SetWindowSize(rl.GetMonitorWidth(0), rl.GetMonitorHeight(0))
	} else {
		rl.SetWindowSize(last_window_resolution.x, last_window_resolution.y)
	}
	is_fullscreen = !is_fullscreen
}

main :: proc() {
	rl.SetConfigFlags({.VSYNC_HINT, .WINDOW_RESIZABLE})
	rl.InitWindow(800, 600, "After the End")
	defer rl.CloseWindow()

	r_target := rl.LoadRenderTexture(GAME_WIDTH, GAME_HEIGHT)
	defer rl.UnloadRenderTexture(r_target)
	rl.SetTextureFilter(r_target.texture, .POINT)

	rl.MaximizeWindow()
	rl.SetTargetFPS(60)
	rl.SetExitKey(.KEY_NULL)

	load_assets()

	for !gs.should_quit {
		if rl.WindowShouldClose() do gs.should_quit = true
		if rl.IsKeyPressed(.F11) do toggle_fullscreen()

		// --- MOUSE POSITION SCALING ---
		window_w := f32(rl.GetScreenWidth())
		window_h := f32(rl.GetScreenHeight())
		scale := min(window_w / GAME_WIDTH, window_h / GAME_HEIGHT)
		offset_x := (window_w - (f32(GAME_WIDTH) * scale)) * 0.5
		offset_y := (window_h - (f32(GAME_HEIGHT) * scale)) * 0.5

		rl.SetMouseOffset(i32(-offset_x), i32(-offset_y))
		rl.SetMouseScale(1.0 / scale, 1.0 / scale)

		// --- UPDATE LOOP ---
		switch gs.current_state {
		case .MAIN_MENU:
			update_main_menu()
		case .IN_GAME:
			update_game()
		}

		// --- RENDER TO TEXTURE ---
		rl.BeginTextureMode(r_target)
		rl.ClearBackground(rl.BLACK)
		switch gs.current_state {
		case .MAIN_MENU:
			draw_main_menu()
		case .IN_GAME:
			draw_game()
		}
		rl.EndTextureMode()

		rl.BeginDrawing()
		defer rl.EndDrawing()

		rl.ClearBackground(rl.BLACK)

		// -- RENDER SCALED TEXTURE ---
		render_rect := rl.Rectangle {
			offset_x,
			offset_y,
			f32(GAME_WIDTH) * scale,
			f32(GAME_HEIGHT) * scale,
		}

		rl.DrawTexturePro(
			r_target.texture,
			{0, 0, f32(r_target.texture.width), -f32(r_target.texture.height)},
			render_rect,
			{0, 0},
			0,
			rl.WHITE,
		)
		free_all(context.temp_allocator)
	}
}
