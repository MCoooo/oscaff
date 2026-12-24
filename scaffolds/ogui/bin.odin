package main

// __PROJECT__: a minimal ogui app — one window, two buttons, a counter.
// Tab moves focus, Enter activates. Build with: build.bat (or ./build.sh)

import "core:fmt"
import rl "vendor:raylib"
import ogui "deps:ogui"

WINDOW_W :: 640
WINDOW_H :: 480
TITLE: cstring : "__PROJECT__"
FONT_SIZE :: 20

BG     := rl.Color{30, 30, 34, 255}
BUTTON := rl.Color{52, 52, 60, 255}
HOVER  := rl.Color{70, 70, 82, 255}
ACTIVE := rl.Color{38, 80, 130, 255}
TEXT_C := rl.Color{230, 230, 230, 255}

App :: struct {
	gui:    ogui.Gui,
	clicks: int,
}

app_frame :: proc(app: ^App, font: rl.Font) {
	viewport := ogui.Rect{0, 0, f32(rl.GetScreenWidth()), f32(rl.GetScreenHeight())}
	ogui.begin(&app.gui, ogui.read_input())
	tab, back, act, esc := ogui.read_keys()
	ogui.keyboard(&app.gui, 0, tab, back, act, esc)

	click_btn := ogui.Rect{220, 190, 200, 44}
	reset_btn := ogui.Rect{220, 244, 200, 44}
	if ogui.button(&app.gui, ogui.make_id("click"), click_btn, viewport) {
		app.clicks += 1
	}
	if ogui.button(&app.gui, ogui.make_id("reset"), reset_btn, viewport) {
		app.clicks = 0
	}
	ogui.end(&app.gui)

	rl.BeginDrawing()
	rl.ClearBackground(BG)
	draw_button(font, &app.gui, ogui.make_id("click"), click_btn, "Click me!", viewport)
	draw_button(font, &app.gui, ogui.make_id("reset"), reset_btn, "Reset", viewport)
	ogui.draw_text(font, fmt.tprintf("Clicks: %d", app.clicks), 220, 300, FONT_SIZE, TEXT_C)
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

main :: proc() {
	rl.SetConfigFlags({.VSYNC_HINT})
	rl.InitWindow(WINDOW_W, WINDOW_H, TITLE)
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)
	font := rl.GetFontDefault()
	app := App{}
	for !rl.WindowShouldClose() {
		defer free_all(context.temp_allocator)
		app_frame(&app, font)
	}
}
