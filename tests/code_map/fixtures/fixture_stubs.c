/* The C side of Shapes.fixture_add. twice_fixture_add comes first because
   its name ends in "fixture_add" and it calls fixture_add on a line that does
   not end in `;`, so a search for the definition that matched either line
   would put the stub's node in the wrong place. */
#include <caml/mlvalues.h>

value fixture_add(value a, value b);

value twice_fixture_add(value a) {
	if (Long_val(fixture_add(a, a)) > 0)
		return Val_long(1);
	return Val_long(0);
}

value fixture_add(value a, value b) {
	return Val_long(Long_val(a) + Long_val(b));
}
