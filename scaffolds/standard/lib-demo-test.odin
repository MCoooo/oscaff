package __PACKAGE__

import "core:testing"

@(test)
test_stack_int :: proc(t: ^testing.T) {
	s := stack_make(int, context.allocator)
	defer stack_destroy(&s)
	stack_push(&s, 1)
	stack_push(&s, 2)
	v, ok := stack_pop(&s)
	testing.expect(t, ok)
	testing.expect_value(t, v, 2)
	testing.expect_value(t, len(s.items), 1)
}

@(test)
test_stack_empty :: proc(t: ^testing.T) {
	s := stack_make(string, context.allocator)
	defer stack_destroy(&s)
	_, ok := stack_pop(&s)
	testing.expect(t, !ok)
}
