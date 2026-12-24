package main

// A tour of everyday Odin: dynamic arrays, maps, strings, arenas,
// bit sets and partial switches. Build with: build.bat (or ./build.sh)

import "core:fmt"
import "core:mem"
import "core:strings"

Direction :: enum {
	North,
	East,
	South,
	West,
}

Permission :: enum {
	Read,
	Write,
	Execute,
}
Permissions :: bit_set[Permission]

main :: proc() {
	// --- Dynamic arrays ---
	scores := make([dynamic]int)
	defer delete(scores)
	append(&scores, 10, 20, 30)
	scores[0] += 5
	fmt.println("scores:", scores[:], "len:", len(scores))

	ordered_remove(&scores, 1)
	fmt.println("after remove:", scores[:])
	assert(len(scores) == 2)

	// --- Maps ---
	ages := make(map[string]int)
	defer delete(ages)
	ages["ada"] = 36
	ages["grace"] = 85
	if age, ok := ages["ada"]; ok {
		fmt.println("ada is", age)
	}
	if _, ok := ages["alan"]; !ok {
		fmt.println("alan: not found")
	}
	for key, value in ages {
		fmt.println(" ", key, value)
	}

	// --- Strings ---
	builder := strings.builder_make()
	defer strings.builder_destroy(&builder)
	strings.write_string(&builder, "Hello, ")
	strings.write_string(&builder, "__PROJECT__")
	fmt.println(string(builder.buf[:]))

	fmt.println(fmt.tprintf("temp string: %d + %d = %d", 2, 3, 2 + 3))

	// --- Arena: batch allocation, one free ---
	arena_buf: [4096]byte
	arena: mem.Arena
	mem.arena_init(&arena, arena_buf[:])
	arena_alloc := mem.arena_allocator(&arena)
	words := make([dynamic]string, arena_alloc)
	for i in 0 ..< 3 {
		append(&words, fmt.aprintf("word-%d", i, allocator = arena_alloc))
	}
	fmt.println("arena words:", words[:])
	free_all(arena_alloc)

	// --- Bit sets and partial switches ---
	perms := Permissions{.Read, .Execute}
	fmt.println("can write?", .Write in perms)
	perms += {.Write}
	fmt.println("now can write?", .Write in perms)

	describe :: proc(d: Direction) -> string {
		#partial switch d {
		case .North:
			return "up"
		case .South:
			return "down"
		case:
			return "sideways"
		}
	}
	fmt.println("north goes", describe(.North))
	fmt.println("east goes", describe(.East))
}
