# 7800basic regression tests

Each test is a small 7800basic program. `run.py` compiles it with the toolchain built from the
current sources, runs the ROM headless in the [pixy](../external/tools/PIXY_FOR_AGENTS.md)
emulator, and checks what the program did: memory contents, screenshots, compiler output.

```bash
python3 tests/run.py                  # all suites
python3 tests/run.py -s lang -s input # some suites
python3 tests/run.py lang/for_next lang/mul*   # by id (substring or glob)
python3 tests/run.py -v               # every result, with ROM space left per test
python3 tests/run.py -k ...           # keep work dirs of passing tests too (tests/out/SUITE/NAME[.O])
python3 tests/run.py -t wasm          # use the shipped *.wasm tools instead of building from C
python3 tests/run.py -u -s screen     # write/refresh golden screenshots (and the size baseline)
python3 tests/run.py --save-roms      # before a refactor: save a hash of every ROM ...
python3 tests/run.py --same-roms      # ... after it: fail any test whose ROM changed
python3 tests/run.py --lint -v        # also run pixy's hardware-misuse checks and show findings
python3 tests/run.py --list           # every test, with xfail reasons
```

Requirements: Python 3 (standard library only), a C compiler and `flex` (native toolchain),
`wasmtime` (for `dasm.wasm`; or set `DASM=/path/to/dasm`), and `pixy` in `PATH` (or `PIXY=`).

## Suites

| Suite | Directory | What it checks |
|---|---|---|
| `lang` | `tests/lang/` | language semantics: arithmetic, bits, arrays, fixed point, BCD, if/for/gosub/functions, data, memory ops, macros, bankswitching, cart RAM and banked RAM, ROM formats |
| `input` | `tests/input/` | joystick directions, one/two-button fire, console switches, driven by scripted input |
| `screen` | `tests/screen/` | rendering, against golden screenshots in `tests/golden/screen/` |
| `errors` | `tests/errors/` | compiler diagnostics: programs that must fail with a given message |
| `samples` | `samples/*/` | every sample compiles (with its Makefile's flags), runs 300 frames without crashing, and matches `tests/golden/samples/NAME.png`. Per-sample settings: `tests/samples.cfg` |

Every runtime test runs twice, plain and with the `-O` optimizer (shown as `[O]`); both builds
must give the same results and the same screenshot. Results: `PASS`, `FAIL`, `XFAIL` (a known
bug, still failing), `XPASS` (marked as a known bug but now passing: remove the `@xfail`),
`SKIP`. The exit code is 1 on any FAIL or XPASS.

## Writing a test

Put `NAME.bas` in a suite directory. The program runs until it reaches the label `testdone`;
memory is checked at that moment. End a test like this:

```basic
 rem @desc what this test covers
 rem @expect a = 12
 a = 5 + 7
testdone
 goto testdone
```

For screenshot tests loop on `drawscreen` instead (`testdone` / ` drawscreen` / ` goto testdone`).
Files in `tests/assets/` (fonts, sprites, tiles) are copied next to every test, plus the
contents of a directory named after the test, if there is one (e.g. `tests/lang/incbasic/`).

### Directives

All directives are `rem` lines anywhere in the program.

| Directive | Meaning |
|---|---|
| `@desc TEXT` | one-line description (shown by `--list`) |
| `@expect LOC OP VALUE` | byte at LOC compared with VALUE. OP is `=`, `!=`, `<`, `<=`, `>`, `>=` (unsigned) |
| `@expect LOC = V0 V1 V2 ...` | consecutive bytes starting at LOC |
| `@expect INT.FRAC = 1.25` | 8.8 fixed point: integer byte at INT, fraction byte at FRAC (both locations) |
| `@screenshot` | compare the screen 2 frames after `testdone` with `tests/golden/SUITE/NAME.png` |
| `@settle N` | frames to run after `testdone` before the screenshot (default 2) |
| `@timeout N` | frames to wait for `testdone` (default 600) |
| `@session FRAMES SWCHA SWCHB BUTTONS` | scripted input, one line per stretch of frames (values in hex, as in pixy sessions) |
| `@opt both\|on\|off` | which builds to test (default both) |
| `@compile-error REGEX` | compilation must fail and its output match REGEX (a crashing compiler never counts) |
| `@compile-output REGEX` | a successful compile's output must match REGEX |
| `@report REGEX` | the build report `NAME.bas.report.txt` must match REGEX (multi-line mode; native toolchain only) |
| `@no-run` | compile only |
| `@cart REGEX` | pixy's `Cartridge Loaded:` line must match (mapper, RAM, size) |
| `@donebank N` | bankswitched ROMs: hook `testdone` only in pixy bank N (ROM offset / bank size; 7800basic bank 1 is pixy bank 0) |
| `@allow-suspect` | don't fail on pixy `SUSPECT` reports (BRK, RTS to a strange place, ...) |
| `@xfail REASON` | known bug: expected to fail, with the reason |
| `@skip REASON` | don't run |

`LOC` is a symbol from the program's symbol file (`a`, `var12`, `score0`, any `dim`'d name), a
`$hex` address, with an optional `[index]` or `+offset` (`buf[3]`, `$2200+16`). Values take
`12`, `$0C`, `%1100`, `-1` and `'c'`.

Results the program can't express directly (a remainder in `temp1`, a flag) should be copied
into a variable right away; `temp1`-`temp9` get reused by later statements.

In the `@session` BUTTONS column: 1 = P0 right button, 4 = P0 left button, 2/8 = the same for P1
(two-button mode). In one-button mode, 1 is the stick's fire. SWCHA: P0 right/left/down/up are
bits 7/6/5/4, P1 bits 3-0, 0 = pressed. SWCHB: bit 0 reset, 1 select, 3 pause (0 = held), bits
6/7 difficulty (1 = A). Pixy's first 7800 frame takes no input, and the program starts a few
frames in, so put a stretch of idle frames first.

### Known bugs

When a test exposes a bug, keep the passing checks in the main test and move the failing
case into its own file with `@xfail` and a reason that says what goes wrong. When the bug is
fixed the test turns `XPASS`; delete the `@xfail` line (and fold the test back in if it's
small). Test the documented or clearly intended behavior, not the current output.

### ROM size baseline

`tests/sizes.txt` records, for every test that builds, the space and capacity figures its build
reports: ROM left per area, bank and DMA hole, the 7800basic reserved area, graphics blocks,
display objects per zone, stack depth, and module RAM use. A test fails when a figure gets
worse (less left, or more "used"), so a change that makes the runtime or the generated code
bigger shows up even if everything still works. If the growth is intended, record it with `-u`;
the run prints every figure that changed, and the diff of `tests/sizes.txt` goes in the commit.
Smaller is never a failure, but the summary says when the baseline could be tightened with
`-u`. Sizes are checked only with the native toolchain (`-t wasm` is a different compiler build).

For changes that shouldn't change any ROM at all (refactoring, comments, docs in the `.asm`),
run `--save-roms` before the change and `--same-roms` after it. The hashes go to
`tests/out/rom_snapshot.txt`, which isn't committed.

### Golden screenshots

A screenshot test with no golden fails and leaves `tests/out/SUITE/NAME/actual.png`. Look at
it, then bless it with `-u`. When a screenshot differs, `diff.png` in the work dir marks the
changed pixels in magenta over a darkened copy of the new frame. Only re-bless after deciding
the new picture is right.

## Files

| Path | |
|---|---|
| `run.py` | the runner: builds tools, compiles (mirrors `7800basic.sh`), runs pixy, checks |
| `lib/harness.lua` | the pixy side: hooks `testdone`, dumps memory, reports crashes/timeouts, screenshots |
| `samples.cfg` | per-sample overrides (frames, compile-only, ...) |
| `sizes.txt` | ROM space/capacity baseline, written by `-u` |
| `assets/` | graphics shared by tests |
| `golden/` | blessed screenshots |
| `build/`, `out/` | native tools and per-test work dirs (gitignored) |

Work dirs of failing tests stay in `tests/out/SUITE/NAME[.O]/`: `compile.log`, the `.asm`,
`.list.txt` and `.symbol.txt`, `spec.lua`, `pixy.log` (with pixy's crash report and
instruction history if the program crashed), `actual.png`/`diff.png`.
