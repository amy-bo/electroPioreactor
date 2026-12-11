#!/bin/bash
# Build the V-stay 3 outside fillets once per connector into ../V-stay/fillets/<connector>.off (OFF keeps double precision:
# an STL of them breaks CGAL) and record the parameters
# they were built with in ../V-stay/fillets/fillet-keys.scad (Vial Cap.scad imports them only while those still match).
# Run after changing anything that shapes the outside. Slow (a few minutes per connector). OPENSCAD=/path/to/openscad.
cd "$(dirname "$0")" || exit 1
OS=${OPENSCAD:-openscad}; D=../V-stay/fillets; mkdir -p "$D"
keys=()
for c in banana supported-fork fork ring; do
  printf 'include <../Vial Cap.scad>\nouter_fillets_added();\necho(str("OFKEY=", of_key()));\n' > _fillets.scad
  "$OS" --backend=manifold -o "$D/$c.off" -D view=\"none\" -D connector=\"$c\" -D outer_fillet_source=\"build\" _fillets.scad > _fillets.log 2>&1 || { cat _fillets.log; exit 1; }
  k=$(sed -n 's/^ECHO: "OFKEY=\(.*\)"$/\1/p' _fillets.log)
  [ -n "$k" ] || { echo "no key for $c"; cat _fillets.log; exit 1; }
  keys+=("  [\"$c\", \"$k\"]"); echo "built $c: $(wc -c < "$D/$c.off") bytes"
done
rm -f _fillets.scad _fillets.log
{ echo '// written by render/build-fillets.sh: [connector, of_key() the STL was built with]'; echo 'fillet_keys = ['
  ( IFS=$'\n'; echo "${keys[*]}" | sed '$!s/$/,/' ); echo '];'; } > "$D/fillet-keys.scad"
