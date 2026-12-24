package main

// __PROJECT__: a minimal otui app — update on events, draw every frame.
// Quit with Ctrl-C or Escape. Build with: build.bat (or ./build.sh)

import "core:fmt"
import otui "deps:otui"

App :: struct {
	quit:   bool,
	frames: int,
}

app_update :: proc(app: ^App, tui: ^otui.Tui) {
	for ev in tui.events[:tui.event_count] {
		#partial switch ev.kind {
		case .Key:
			if ev.key == .Ctrl && ev.codepoint == 'C' {
				app.quit = true
			}
			if ev.key == .Escape {
				app.quit = true
			}
		}
	}
}

app_draw :: proc(app: ^App, tui: ^otui.Tui) {
	otui.clear(&tui.canvas, otui.DEFAULT_STYLE)
	otui.box(&tui.canvas, 0, 0, tui.canvas.width, tui.canvas.height, otui.DEFAULT_STYLE)
	otui.text(&tui.canvas, 2, 2, "Hello from __PROJECT__! Ctrl-C quits.", otui.DEFAULT_STYLE)
	app.frames += 1
	otui.text(&tui.canvas, 2, 3, fmt.tprintf("frame %d", app.frames), otui.DEFAULT_STYLE)
}

main :: proc() {
	tui := otui.Tui{}
	if !otui.open(&tui) {
		fmt.println("Could not open terminal UI.")
		return
	}
	defer otui.close(&tui)
	app := App{}
	for !app.quit {
		defer free_all(context.temp_allocator)
		if !otui.frame_begin(&tui, 16) {
			return
		}
		app_update(&app, &tui)
		app_draw(&app, &tui)
		if !otui.frame_end(&tui) {
			return
		}
	}
}
