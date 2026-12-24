package main

// __PROJECT__: a minimal game structure — init once, then update and draw
// every frame. Move with WASD/arrows, Space pauses. Build with: build.bat

import "core:c"
import rl "vendor:raylib"

WINDOW_W :: 800
WINDOW_H :: 600
TITLE: cstring : "__PROJECT__"

Game :: struct {
	player: rl.Vector2,
	speed:  f32,
	score:  int,
	accum:  f32,
	paused: bool,
}

game_init :: proc(g: ^Game) {
	g.player = {WINDOW_W / 2, WINDOW_H / 2}
	g.speed = 240
}

game_update :: proc(g: ^Game) {
	if rl.IsKeyPressed(.SPACE) {
		g.paused = !g.paused
	}
	if g.paused {
		return
	}
	dt := rl.GetFrameTime()
	move := rl.Vector2{}
	if rl.IsKeyDown(.W) || rl.IsKeyDown(.UP)    { move.y -= 1 }
	if rl.IsKeyDown(.S) || rl.IsKeyDown(.DOWN)  { move.y += 1 }
	if rl.IsKeyDown(.A) || rl.IsKeyDown(.LEFT)  { move.x -= 1 }
	if rl.IsKeyDown(.D) || rl.IsKeyDown(.RIGHT) { move.x += 1 }
	if move.x != 0 || move.y != 0 {
		length := rl.Vector2Length(move)
		g.player.x += move.x / length * g.speed * dt
		g.player.y += move.y / length * g.speed * dt
	}
	g.player.x = clamp(g.player.x, 20, WINDOW_W - 20)
	g.player.y = clamp(g.player.y, 20, WINDOW_H - 20)
	g.accum += dt
	if g.accum >= 1 {
		g.accum -= 1
		g.score += 1
	}
}

game_draw :: proc(g: ^Game) {
	rl.BeginDrawing()
	rl.ClearBackground(rl.RAYWHITE)
	rl.DrawCircleV(g.player, 20, rl.MAROON)
	rl.DrawText(rl.TextFormat("Score: %d", c.int(g.score)), 20, 20, 24, rl.DARKGRAY)
	if g.paused {
		rl.DrawText("PAUSED (space)", WINDOW_W / 2 - 110, WINDOW_H / 2 - 12, 24, rl.BLACK)
	}
	rl.DrawFPS(WINDOW_W - 90, 10)
	rl.EndDrawing()
}

main :: proc() {
	rl.SetConfigFlags({.VSYNC_HINT})
	rl.InitWindow(WINDOW_W, WINDOW_H, TITLE)
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)
	game := Game{}
	game_init(&game)
	for !rl.WindowShouldClose() {
		game_update(&game)
		game_draw(&game)
	}
}
