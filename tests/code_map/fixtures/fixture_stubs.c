/* The C side of Shapes.fixture_add. */
#include <caml/mlvalues.h>

value fixture_add(value a, value b) {
	return Val_long(Long_val(a) + Long_val(b));
}
