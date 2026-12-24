package __PACKAGE__

import "core:testing"

@(test)
test_add :: proc(t: ^testing.T) {
	testing.expect_value(t, add(2, 3), 5)
	testing.expect_value(t, add(-1, 1), 0)
}
