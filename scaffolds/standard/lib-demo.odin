// Package __PACKAGE__ demonstrates a small generic container:
// parametric procs, (value, ok) returns and caller-owned memory.
package __PACKAGE__

Stack :: struct($T: typeid) {
	items: [dynamic]T,
}

// stack_make creates an empty stack. Pair with stack_destroy.
stack_make :: proc($T: typeid, allocator := context.allocator) -> Stack(T) {
	return Stack(T){items = make([dynamic]T, allocator)}
}

stack_push :: proc(s: ^Stack($T), v: T) {
	append(&s.items, v)
}

stack_pop :: proc(s: ^Stack($T)) -> (val: T, ok: bool) {
	if len(s.items) == 0 {
		return {}, false
	}
	return pop(&s.items), true
}

stack_clear :: proc(s: ^Stack($T)) {
	clear(&s.items)
}

stack_destroy :: proc(s: ^Stack($T)) {
	delete(s.items)
	s.items = nil
}
