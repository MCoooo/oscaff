package main

// __PROJECT__ demo: balls, gravity, mouse spawning and palette cycling.
// Click to spawn, R to reset, Space to pause. Build with: build.bat

import "core:c"
import rl "vendor:raylib"

WINDOW_W :: 800
WINDOW_H :: 600
TITLE: cstring : "__PROJECT__ demo"
GRAVITY :: 900
MAX_BALLS :: 256

PALETTE := [?]rl.Color{rl.RED, rl.ORANGE, rl.GOLD, rl.GREEN, rl.BLUE, rl.PURPLE}

Ball :: struct {
	pos:    rl.Vector2,
	vel:    rl.Vector2,
	radius: f32,
	color:  rl.Color,
}

Demo :: struct {
	balls:  [dynamic]Ball,
	paused: bool,
}

demo_init :: proc(d: ^Demo) {
	d.balls = make([dynamic]Ball)
}

demo_destroy :: proc(d: ^Demo) {
	delete(d.balls)
}

demo_spawn :: proc(d: ^Demo, at: rl.Vector2) {
	if len(d.balls) >= MAX_BALLS {
		return
	}
	append(&d.balls, Ball{
		pos    = at,
		vel    = {f32(rl.GetRandomValue(-200, 200)), f32(rl.GetRandomValue(-300, -100))},
		radius = f32(rl.GetRandomValue(8, 28)),
		color  = PALETTE[len(d.balls) % len(PALETTE)],
	})
}

demo_update :: proc(d: ^Demo) {
	if rl.IsKeyPressed(.SPACE) {
		d.paused = !d.paused
	}
	if rl.IsKeyPressed(.R) {
		clear(&d.balls)
	}
	if rl.IsMouseButtonPressed(.LEFT) {
		demo_spawn(d, rl.GetMousePosition())
	}
	if d.paused {
		return
	}
	dt := rl.GetFrameTime()
	for &b in d.balls {
		b.vel.y += GRAVITY * dt
		b.pos.x += b.vel.x * dt
		b.pos.y += b.vel.y * dt
		if b.pos.x < b.radius {
			b.pos.x = b.radius
			b.vel.x = -b.vel.x
		} else if b.pos.x > WINDOW_W - b.radius {
			b.pos.x = WINDOW_W - b.radius
			b.vel.x = -b.vel.x
		}
		if b.pos.y > WINDOW_H - b.radius {
			b.pos.y = WINDOW_H - b.radius
			b.vel.y = -b.vel.y * 0.9
		}
	}
}

demo_draw :: proc(d: ^Demo) {
	rl.BeginDrawing()
	rl.ClearBackground(rl.RAYWHITE)
	for b in d.balls {
		rl.DrawCircleV(b.pos, b.radius, b.color)
	}
	rl.DrawText(rl.TextFormat("Balls: %d (click to spawn, R resets)", c.int(len(d.balls))), 20, 20, 20, rl.DARKGRAY)
	if d.paused {
		rl.DrawText("PAUSED", WINDOW_W / 2 - 60, 20, 24, rl.RED)
	}
	rl.DrawFPS(WINDOW_W - 90, 10)
	rl.EndDrawing()
}

main :: proc() {
	rl.SetConfigFlags({.VSYNC_HINT})
	rl.InitWindow(WINDOW_W, WINDOW_H, TITLE)
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)
	demo := Demo{}
	demo_init(&demo)
	defer demo_destroy(&demo)
	for !rl.WindowShouldClose() {
		demo_update(&demo)
		demo_draw(&demo)
	}
}
