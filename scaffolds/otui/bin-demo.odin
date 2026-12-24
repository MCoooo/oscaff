package main

// __PROJECT__ demo: styles, mouse, wheel, text input and an event readout.
// Quit with Ctrl-C or Escape. Build with: build.bat (or ./build.sh)

import "core:fmt"
import "core:unicode/utf8"
import otui "deps:otui"

Demo :: struct {
	quit:     bool,
	input:    [dynamic]rune,
	last:     [128]byte,
	last_len: int,
	mouse_x:  i32,
	mouse_y:  i32,
	wheel:    i32,
}

demo_note :: proc(d: ^Demo, format: string, args: ..any) {
	msg := fmt.bprintf(d.last[:], format, ..args)
	d.last_len = len(msg)
}

demo_update :: proc(d: ^Demo, tui: ^otui.Tui) {
	for ev in tui.events[:tui.event_count] {
		#partial switch ev.kind {
		case .Key:
			if ev.key == .Ctrl && ev.codepoint == 'C' {
				d.quit = true
			}
			if ev.key == .Escape {
				d.quit = true
			}
			if ev.key == .Backspace && len(d.input) > 0 {
				pop(&d.input)
			}
			demo_note(d, "key=%v shift=%v ctrl=%v alt=%v", ev.key, ev.shift, ev.control, ev.alt)
		case .Text:
			append(&d.input, ev.codepoint)
			demo_note(d, "text=%v", ev.codepoint)
		case .Mouse:
			d.mouse_x, d.mouse_y = ev.x, ev.y
			demo_note(d, "mouse at %d,%d", ev.x, ev.y)
		case .Wheel:
			d.wheel += ev.wheel
			demo_note(d, "wheel %d (total %d)", ev.wheel, d.wheel)
		case .Resize:
			demo_note(d, "resize %dx%d", ev.x, ev.y)
		}
	}
}

demo_draw :: proc(d: ^Demo, tui: ^otui.Tui) {
	c := &tui.canvas
	header := otui.style(0xFFFFFF, 0x24406A, {.Bold})
	plain := otui.DEFAULT_STYLE
	dim := otui.style(0x888888, 0x000000, {})

	otui.clear(c, plain)
	otui.fill(c, 0, 0, c.width, 1, ' ', header)
	otui.text(c, 2, 0, "__PROJECT__ demo - Ctrl-C quits", header)
	otui.box(c, 0, 1, c.width, c.height - 1, plain)

	otui.text(c, 2, 3, "styles:", plain)
	otui.text(c, 2, 4, "bold", otui.style(0xFFFFFF, 0x000000, {.Bold}))
	otui.text(c, 9, 4, "underline", otui.style(0xFFFFFF, 0x000000, {.Underline}))
	otui.text(c, 21, 4, "reverse", otui.style(0xFFFFFF, 0x000000, {.Reverse}))
	otui.text(c, 2, 5, "red", otui.style(0xFF5555, 0x000000, {}))
	otui.text(c, 8, 5, "green", otui.style(0x55FF55, 0x000000, {}))
	otui.text(c, 16, 5, "blue", otui.style(0x5555FF, 0x000000, {}))

	otui.text(c, 2, 7, "type here:", plain)
	buf: [1024]byte
	off := 0
	for cp in d.input {
		encoded, n := utf8.encode_rune(cp)
		if off + n > len(buf) {
			break
		}
		copy(buf[off:], encoded[:n])
		off += n
	}
	otui.text(c, 13, 7, string(buf[:off]), plain)
	otui.put(c, 13 + i32(len(d.input)), 7, ' ', otui.style(0xFFFFFF, 0xFFFFFF, {.Reverse}))

	otui.text(c, 2, 9, fmt.tprintf("mouse: %d,%d  wheel: %d", d.mouse_x, d.mouse_y, d.wheel), dim)
	otui.text(c, 2, 10, fmt.tprintf("last: %s", string(d.last[:d.last_len])), dim)
	otui.text(c, 2, 11, fmt.tprintf("size: %dx%d", c.width, c.height), dim)
}

main :: proc() {
	tui := otui.Tui{}
	if !otui.open(&tui) {
		fmt.println("Could not open terminal UI.")
		return
	}
	defer otui.close(&tui)
	demo := Demo{}
	demo.input = make([dynamic]rune)
	defer delete(demo.input)
	demo.last_len = copy(demo.last[:], "none yet")
	for !demo.quit {
		defer free_all(context.temp_allocator)
		if !otui.frame_begin(&tui, 16) {
			return
		}
		demo_update(&demo, &tui)
		demo_draw(&demo, &tui)
		if !otui.frame_end(&tui) {
			return
		}
	}
}
