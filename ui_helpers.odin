package main

import "core:math"
import "core:strings"
import rl "vendor:raylib"

// --- Constants ---
GUI_STATE_NORMAL :: 0
GUI_STATE_FOCUSED :: 1
GUI_STATE_PRESSED :: 2

SCROLLBAR_WIDTH_PROP :: 14
BACKGROUND_COLOR :: 2
BORDER_WIDTH :: 1

// --- Types ---
Button_Data :: struct {
	label:      string,
	on_click:   proc(),
	hover_time: f32,
}

Layout_Direction :: enum {
	Vertical,
	Horizontal,
}

Layout_Config :: struct {
	bounds:           rl.Rectangle,
	item_size:        rl.Vector2,
	dir:              Layout_Direction,
	gap:              f32,
	max_per_line:     int,
	enable_scrolling: bool,
	draw_background:  bool,
	anim_offset:      rl.Vector2,
}

// --- The Helper Procedure ---

gui_layout_menu :: proc(
	config: Layout_Config,
	items: []Button_Data,
	scroll_pos: ^rl.Vector2 = nil,
) {
	if len(items) == 0 do return
	f_count := f32(len(items))

	// 1. Setup Scroll Pointer
	internal_scroll := rl.Vector2{0, 0}
	s_ptr := scroll_pos if scroll_pos != nil else &internal_scroll
	if !config.enable_scrolling do s_ptr^ = {0, 0}

	// 2. Resolve Grid Structure
	cols := f32(config.max_per_line if config.max_per_line > 0 else 1)
	rows := math.ceil(f_count / cols)

	// 3. Get Border Info (for correct "item_w" calculation)
	border_w: f32 = 0
	if config.draw_background {
		border_w = f32(rl.GuiGetStyle(.LISTVIEW, BORDER_WIDTH))
	}

	// 4. Calculate Content Height (Virtual Height)
	item_h := config.item_size.y
	if item_h == 0 {
		// Stretch mode
		view_h := config.bounds.height - (2 * border_w)
		total_gap_h := config.gap * (rows - 1)
		item_h = (view_h - total_gap_h) / rows
	}
	content_h := (rows * item_h) + ((rows - 1) * config.gap)

	// 5. Determine if Vertical Scrollbar will exist
	visible_h := config.bounds.height - (2 * border_w)
	will_scroll := config.enable_scrolling && (content_h > visible_h)

	// 6. Calculate "Real" Available Width (for Buttons)
	// We need to know this to size the buttons, even if we lie to Raygui later.
	real_width := config.bounds.width - (2 * border_w)

	if will_scroll {
		s_width := f32(rl.GuiGetStyle(.SCROLLBAR, SCROLLBAR_WIDTH_PROP))
		real_width -= s_width
	}

	// 7. Calculate Item Width
	item_w := config.item_size.x
	if item_w == 0 {
		total_gap_w := config.gap * (cols - 1)
		gutter_x := abs(config.anim_offset.x)

		// Use the REAL width to size buttons
		item_w = (real_width - total_gap_w - gutter_x) / cols
		item_w = math.floor(item_w)
	}

	// 8. Draw Scroll Panel
	if config.enable_scrolling {
		// THE TRICK: We decouple the button sizing from the panel sizing.
		// We tell Raygui the content is 'real_width - 20'.
		// This makes Raygui 100% certain that no horizontal scroll is needed.
		// Since we place buttons manually using 'bx/by' below, this "Lie" doesn't hurt layout.
		dummy_content_w := real_width - 20
		content_rect := rl.Rectangle{0, 0, dummy_content_w, content_h}

		old_bg := rl.GuiGetStyle(.DEFAULT, BACKGROUND_COLOR)
		old_border := rl.GuiGetStyle(.LISTVIEW, BORDER_WIDTH)

		if !config.draw_background {
			rl.GuiSetStyle(.DEFAULT, BACKGROUND_COLOR, 0x00000000)
			rl.GuiSetStyle(.LISTVIEW, BORDER_WIDTH, 0)
		}

		_ = rl.GuiScrollPanel(config.bounds, nil, content_rect, s_ptr, nil)

		if !config.draw_background {
			rl.GuiSetStyle(.DEFAULT, BACKGROUND_COLOR, old_bg)
			rl.GuiSetStyle(.LISTVIEW, BORDER_WIDTH, old_border)
		}
	}

	// 9. Scissor & Render Loop
	rl.BeginScissorMode(
		i32(config.bounds.x),
		i32(config.bounds.y),
		i32(config.bounds.width),
		i32(config.bounds.height),
	)
	defer rl.EndScissorMode()

	v_mouse := rl.GetMousePosition()
	dt := rl.GetFrameTime()

	for &button, i in items {
		row := f32(i / int(cols))
		col := f32(i % int(cols))

		// Position: Start + Scroll + Grid Offset
		start_x := config.bounds.x + border_w + s_ptr.x
		start_y := config.bounds.y + border_w + s_ptr.y

		bx := start_x + (col * (item_w + config.gap))
		by := start_y + (row * (item_h + config.gap))

		rect := rl.Rectangle{bx, by, item_w, item_h}

		is_hover :=
			rl.CheckCollisionPointRec(v_mouse, rect) &&
			rl.CheckCollisionPointRec(v_mouse, config.bounds)
		button.hover_time = math.lerp(button.hover_time, is_hover ? 1.0 : 0.0, dt * 12.0)

		display_rect := rect
		display_rect.x += button.hover_time * config.anim_offset.x
		display_rect.y += button.hover_time * config.anim_offset.y

		if rl.CheckCollisionRecs(rect, config.bounds) {
			label_cstr := strings.clone_to_cstring(button.label, context.temp_allocator)

			if is_hover do rl.GuiSetState(GUI_STATE_FOCUSED)
			else do rl.GuiSetState(GUI_STATE_NORMAL)

			if rl.GuiButton(display_rect, label_cstr) {
				button.on_click()
			}
		}
	}
	rl.GuiSetState(GUI_STATE_NORMAL)
}
