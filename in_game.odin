package main

import "core:fmt"
import "core:math/rand"
import "core:strings"
import rl "vendor:raylib"

load_game :: proc(new_game: bool = false) {
	gs.camera.zoom = 1
	gs.camera.target = {0, 0}

	if new_game {
		// Clear existing map if one exists
		clear_map(&gs.world.locations)

		// Generate new map
		// NOTE: For now this is just junk data
		chars := "abcdefghijklmnopqrstuvwxyz!@#$%^&*()_-+"
		chars_slice := strings.split(chars, "", allocator = context.temp_allocator)
		for i in 0 ..< 3 {
			for j in 0 ..< 3 {
				rand.shuffle(chars_slice)
				loc: Location_Data
				gs.world.locations[{i32(i), i32(j)}] = loc
				loc.char = rand.choice(chars_slice)
				fmt.println(loc.char)
				loc.is_revealed = true
			}
		}
	} else {
		fmt.println("TODO: Load game from save-file")
	}
}

update_game :: proc() {}

draw_game :: proc() {
	rl.BeginMode2D(gs.camera)
	rl.ClearBackground({15, 15, 15, 255})
	render_world()
	rl.EndMode2D()
}
