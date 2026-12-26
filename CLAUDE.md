# 7800basic

7800basic is a BASIC-like compiler that turns `.bas` source into Atari 7800 cartridge ROMs
(`.a78`). It's derived from batari Basic (2600). The compiler and its helper tools are C;
the runtime that ends up in every ROM is 6502 assembly in `includes/`. Releases ship the tools
as WebAssembly (`*.wasm`, run with `wasmtime`) so one build runs everywhere.

Paths below are relative to the repo root (`/workspace` in the dev container).

## Layout

| Path | What it is |
|---|---|
| `7800bas.c` | compiler `main()`: reads the preprocessed source, drives two passes, writes `7800.asm`, `includes.7800`, `7800basic_variable_redefs.h`, `a78info.cfg` |
| `keywords.c` | statement dispatcher (`keywords()`): splits `&&`/`\|\|`/`else` into simpler ifs, then calls the handler for each keyword |
| `statements.c` / `.h` | the statement handlers and code generation (`let`, `if`, `next`, `mul`, `divd`, `plot*`, `set ...`, ...). Most language bugs live here |
| `preprocess.lex` | flex tokenizer run first (`7800preprocess`): normalizes spacing/operators, handles `incbasic` |
| `postprocess.c` | `7800postprocess`: assembles the final `.asm` from `includes.7800` (runtime pieces from `includes/` + generated code) |
| `optimize.lex` | `7800optimize`: peephole optimizer, used when compiling with `-O` |
| `filter.c` | `7800filter`: trims dasm's unresolved-symbol list and maps dasm errors back to the basic line |
| `7800header.c`, `7800sign.c`, `7800makecc2.c` | `.a78` header writer (reads `a78info.cfg`), BIOS signature generator, CC2 compatibility check |
| `banksetsymbols.c`, `7800rmt2asm.c`, `7800rmtfix.c`, `snip.c` | bankset symbol fixups, RMT tracker conversion, misc |
| `includes/` | runtime assembly: `std_routines.asm` (drawing, input, math, bankswitch glue), `startup.asm`, `7800basicheader.asm`/`footer.asm`, `hiscore.asm`, `pokeysound.asm`, `rmtplayer.asm`, ..., plus `7800.h`, `7800basic.h` (variable map), `macro.h` |
| `7800basic.sh` | the real build pipeline (wasm). `7800basic.native.sh` is a native variant (currently runs the compiler under valgrind) |
| `samples/` | ~38 sample programs, one per directory (`samples/NAME/NAME.bas` + `Makefile`, assets). `samples/make_test.sh` is the old size-only check |
| `tests/` | the pixy-based regression suite (see below and `tests/README.md`) |
| `docs/` | the 7800basic Guide (html/odt/pdf) and hardware references. Gitignored, may lag the code |
| `contrib/` | static libs (zlib, libpng, lzsa) for native/wasm builds; `contrib/src` has the sources and build scripts |
| `7800devkit/` | the assembly-only dev kit packaging (gitignored) |
| `makefile`, `makefile.xcmp.wasm` | native "adhoc" build; wasm cross build (needs `/opt/wasi-sdk`) |
| `external/` | not part of the project (gitignored): `external/tools/pixy` emulator + `PIXY_FOR_AGENTS.md`, agent notes in `external/docs/` |

## The compile pipeline

`7800basic.sh FILE.bas [-O]`, run in the program's directory with `bas7800dir` set:

1. `7800preprocess < FILE.bas > FILE.bas.pre`
2. `7800basic -i $bas7800dir -b FILE.bas -p FILE.bas.pre` → `7800.asm` etc. (exits 1 with `*** ERROR  line N: ...`)
3. `7800postprocess -i $bas7800dir [| 7800optimize] > FILE.bas.asm`
4. bankset ROMs only: dasm `includes/banksetskeleton.asm` → `banksetrom.bin`, then `banksetsymbols`
5. `dasm FILE.bas.asm -I includes -f3 -l FILE.bas.list.txt -s FILE.bas.symbol.txt -o FILE.bas.bin | 7800filter`
   (dasm exits 3 on unresolved symbols; the shell script ignores that)
6. `7800sign -w`, append `banksetrom.bin`, `7800header -o -f a78info.cfg`, `7800makecc2`

Every step writes fixed file names into the current directory, so compile each program in its own
directory. Generated labels are DASM locals: basic label `main` is `.main` in the asm and
`N.main` in the symbol file. Source lines appear in the asm as `;;line N;;` comments.

## Building

- Native tools from source: `make` (serial only; `make -j` races on `lex.yy.c`). Needs a C
  compiler and flex; the first build also builds `contrib/adhoc` static libs. Note the
  `7800basic` target re-runs the contrib library script on every relink, which is slow.
- The test runner builds its own native copy incrementally into `tests/build/bin` (faster, and
  doesn't touch the root binaries). Use that while iterating on the C code.
- Release wasm builds: `make -f makefile.xcmp.wasm` (wasi-sdk), packaging via `makedevkit.sh`.
- Version string: `release.dat` → `BASIC_VERSION_INFO` in `7800bas.c` (done by `makedevkit.sh`).

## Testing

```bash
python3 tests/run.py                  # everything (~1 min on 4 cores)
python3 tests/run.py -s lang          # one suite: lang, input, screen, errors, samples
python3 tests/run.py lang/for_next    # tests whose id matches
python3 tests/run.py -v -k lang/mul   # verbose, keep work dirs (tests/out/...)
python3 tests/run.py -t wasm          # test the shipped .wasm tools instead of the C sources
python3 tests/run.py -s screen -u     # (re)bless golden screenshots after checking them
python3 tests/run.py --list           # tests and the known bugs (xfail reasons)
```

Each test is a `.bas` program with `rem @...` directives (expected memory values, golden
screenshots, scripted input, expected compile errors). It's compiled, run headless in pixy, and
checked; every runtime test runs twice, without and with `-O`. Known bugs are tests marked
`@xfail <reason>`: the suite stays green, and when a fix lands the test reports XPASS so the
marker can be removed. Directive reference and workflow: `tests/README.md`. Environment setup
(pixy needs a newer glibc than Debian 12 has; wasmtime; flex): `external/docs/pixy_setup.md`.
Agent notes on pixy/harness behavior: `external/docs/testing_notes.md`.

Run the suite after any change to `statements.c`, `keywords.c`, `preprocess.lex`,
`optimize.lex`, or `includes/*.asm`. A change that should not alter behavior must keep
everything passing; a change that alters a screen needs its golden re-blessed only after
looking at `tests/out/.../actual.png` and `diff.png`.

## Conventions

- C style: `tidy.sh` runs `indent -bli0 -i4 -npsl -l120`; sources are committed with DOS line
  endings for some files (`makedevkit.sh` runs `unix2dos`). Match the surrounding code.
- Commit messages: `fix: ...`, `feature: ...`, `foundation: ...` prefixes.
- Don't push to GitHub unless asked; work in the local repo.
