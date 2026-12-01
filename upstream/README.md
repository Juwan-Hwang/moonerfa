# Upstream reference

- Project: ERFA (Essential Routines for Fundamental Astronomy), https://github.com/liberfa/erfa
- Version pinned: ERFA 2.0.1 (SOFA 20231011), commit `1a8044c`
- License: BSD-3-Clause, see `ERFA_LICENSE`
- `functions.txt`: every upstream source unit (one per C file, excluding the test driver).

The official test driver `src/t_erfa_c.c` is translated test-by-test into
`src/t_*_wbtest.mbt`. Expected values and tolerances are copied verbatim.
