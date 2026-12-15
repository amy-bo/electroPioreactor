#!/bin/bash
# Run render/check-walls.scad's checks; each must come out empty. OPENSCAD=/path/to/openscad to override.
cd "$(dirname "$0")" || exit 1
OS=${OPENSCAD:-openscad}; fail=0
for c in vent_outlet ports; do
  out=$("$OS" --backend=manifold -o /tmp/check-walls-$c.stl -D "check=\"$c\"" check-walls.scad 2>&1)
  if grep -q "Current top level object is empty" <<<"$out"; then echo "ok: $c"; else echo "FAIL: $c (not empty)"; fail=1; fi
done
exit $fail
