package main

// __PROJECT__ demo: a text field, a draggable square and a counter button.
// Tab moves focus, Enter activates. Build with: build.bat (or ./build.sh)

import "core:fmt"
import rl "vendor:raylib"
import ogui "deps:ogui"

WINDOW_W :: 640
WINDOW_H :: 480
TITLE: cstring : "__PROJECT__ demo"
FONT_SIZE :: 20

BG     := rl.Color{30, 30, 34, 255}
BUTTON := rl.Color{52, 52, 60, 255}
HOVER  := rl.Color{70, 70, 82, 255}
ACTIVE := rl.Color{38, 80, 130, 255}
TEXT_C := rl.Color{230, 230, 230, 255}
DIM    := rl.Color{140, 140, 150, 255}
ACCENT := rl.Color{90, 160, 220, 255}

App :: struct {
	gui:      ogui.Gui,
	clicks:   int,
	field:    ogui.Text,
	field_on: bool,
	box:      ogui.Rect,
	grab_x:   f32,
	grab_y:   f32,
}

app_update :: proc(app: ^App, viewport: ogui.Rect) {
	ogui.begin(&app.gui, ogui.read_input())
	tab, backtab, act, esc := ogui.read_keys()
	ogui.keyboard(&app.gui, 0, tab, backtab, act, esc)

	field_rect := ogui.Rect{20, 20, 300, 30}
	click_rect := ogui.Rect{20, 62, 200, 36}

	// Text field focus + editing (same pattern as ogui's example/).
	if ogui.pointer_button(&app.gui, ogui.make_id("field"), field_rect, viewport) {
		app.field_on = true
	} else if app.gui.input.pressed && !ogui.contains(field_rect, app.gui.input.x, app.gui.input.y) {
		app.field_on = false
	}
	if app.field_on {
		ogui.text_insert(&app.field, transmute([]u8)ogui.poll_text())
		left, right, erase_back, erase_fwd := ogui.read_text_keys()
		if left       { ogui.text_move(&app.field, -1, false) }
		if right      { ogui.text_move(&app.field, 1, false) }
		if erase_back { ogui.text_erase(&app.field, true) }
		if erase_fwd  { ogui.text_erase(&app.field, false) }
	}
	if ogui.button(&app.gui, ogui.make_id("click"), click_rect, viewport) {
		app.clicks += 1
	}

	// Draggable square: drag reports totals, we own the position.
	d := ogui.drag(&app.gui, ogui.make_id("box"), app.box, viewport)
	if d.started {
		app.grab_x, app.grab_y = app.box.x, app.box.y
	}
	if d.active {
		app.box.x = app.grab_x + d.dx
		app.box.y = app.grab_y + d.dy
	}
	ogui.end(&app.gui)
}

app_draw :: proc(app: ^App, font: rl.Font, viewport: ogui.Rect) {
	rl.BeginDrawing()
	rl.ClearBackground(BG)
	field_rect := ogui.Rect{20, 20, 300, 30}
	click_rect := ogui.Rect{20, 62, 200, 36}
	draw_field(font, field_rect, string(app.field.buf[:app.field.length]), app.field_on, app.field.cursor)
	draw_button(font, &app.gui, ogui.make_id("click"), click_rect, fmt.tprintf("Clicked %d", app.clicks), viewport)
	box_color := ACCENT if ogui.hovered(&app.gui, ogui.make_id("box"), app.box, viewport) else HOVER
	ogui.draw_rect(app.box, box_color)
	ogui.draw_text(font, "drag me", app.box.x + 10, app.box.y + 10, FONT_SIZE, TEXT_C)
	ogui.draw_text(font, "Tab: focus   Enter: activate", 20, viewport.h - 30, FONT_SIZE, DIM)
	rl.EndDrawing()
}

draw_button :: proc(font: rl.Font, gui: ^ogui.Gui, id: ogui.Id, r: ogui.Rect, label: string, viewport: ogui.Rect) {
	bg := BUTTON
	if ogui.hovered(gui, id, r, viewport) {
		bg = HOVER
	}
	if gui.active == id {
		bg = ACTIVE
	}
	if gui.focus == id {
		ogui.draw_rect(ogui.Rect{r.x - 2, r.y - 2, r.w + 4, r.h + 4}, rl.SKYBLUE)
	}
	ogui.draw_rect(r, bg)
	size := ogui.measure_text(font, label, FONT_SIZE)
	ogui.draw_text(font, label, r.x + (r.w - size.w) / 2, r.y + (r.h - size.h) / 2, FONT_SIZE, TEXT_C)
}

draw_field :: proc(font: rl.Font, r: ogui.Rect, text: string, active: bool, cursor: int) {
	ogui.draw_rect(r, rl.BLACK)
	ogui.draw_rect_lines(r, 1, ACCENT if active else DIM)
	ogui.clip_push(ogui.inset(r, 4))
	ogui.draw_text(font, text, r.x + 6, r.y + 3, FONT_SIZE, TEXT_C)
	if active {
		before := ogui.measure_text(font, text[:cursor], FONT_SIZE)
		ogui.draw_rect(ogui.Rect{r.x + 6 + before.w, r.y + 4, 2, r.h - 8}, ACCENT)
	}
	ogui.clip_pop()
}

main :: proc() {
	rl.SetConfigFlags({.VSYNC_HINT})
	rl.InitWindow(WINDOW_W, WINDOW_H, TITLE)
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)
	font := rl.GetFontDefault()
	app := App{}
	field_buf: [256]u8
	app.field = ogui.Text{buf = field_buf[:]}
	app.box = ogui.Rect{380, 200, 140, 100}
	for !rl.WindowShouldClose() {
		defer free_all(context.temp_allocator)
		viewport := ogui.Rect{0, 0, f32(rl.GetScreenWidth()), f32(rl.GetScreenHeight())}
		app_update(&app, viewport)
		app_draw(&app, font, viewport)
	}
}
