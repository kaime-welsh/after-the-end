package main
import rl "vendor:raylib"

render_location :: proc(pos: [2]i32, data: Location_Data) {
	if data.is_revealed {
		rl.DrawRectangleLines(
			pos.x * 32,
			pos.y * 32,
			32,
			32,
			data.is_cleared ? rl.WHITE : (len(data.encounters) > 0 ? rl.RED : rl.LIGHTGRAY),
		)
	}
}

render_world :: proc() {
	for pos, data in gs.world.locations {
		render_location(pos, data)
	}
}
