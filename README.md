This is a benchmark Verso document in the Manual genre.
It displays 160 pseudorandomly selected theorems from mathlib.

## Adapting to new toolchains

`scripts/pre-build.sh` selects a pre-committed list of theorems
from the latest mathlib tag equal to or below the current lean-toolchain.
This list is somewhat stable across mathlib releases
(we select N theorems with minimal hash),
but it stops working when a listed theorem is removed from mathlib.
A new list should be added in this case by running
[the constant list workflow](../../actions/workflows/constant-list.yml)
with the desired toolchain version (e.g. `v4.33.0`).
The workflow commits the new list to `constant-lists/`.