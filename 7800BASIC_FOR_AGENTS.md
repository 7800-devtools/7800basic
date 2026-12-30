# 7800basic for coding agents

How to write, build, and check Atari 7800 games with 7800basic when you're an agent working
from the command line. It covers the build loop, the rules that cause most failed builds, and
how to read what the compiler made. It also covers using 7800basic's runtime from assembly.

The language reference is the **7800basic Guide**: `docs/7800basic_guide.md` (the PDF and HTML
copies are built from it). Each command, `set` option and controller has a heading, so
`grep -n '^### plotsprite' docs/7800basic_guide.md` finds its section. The guide's examples
are often fragments (`[more program code here]`), so a program never needs that text.

Paths below are relative to the 7800basic directory (`$bas7800dir`).

## Build loop

```bash
export bas7800dir=/path/to/7800basic PATH="$bas7800dir:$PATH"
cd mygame                  # each program in its own directory: the build writes fixed file names
7800basic.sh mygame.bas    # add -O as the second argument for the peephole optimizer
```

The script runs the tools from `$bas7800dir` with `wasmtime` (native binaries are used if
present). On Windows it's `7800bas.bat mygame.bas`.

The build scripts exit with status 1 when compilation or assembly fails ("Compilation
failed." / "Assembly failed."), and then don't write a new `.a78`. Older copies of the scripts
always exit 0, and after an assembler error go on to write a broken ROM; with those, check
the output. Either way, the output says what went wrong:

| Output | Stage | What it means |
|---|---|---|
| `*** ERROR  line N: ...` then `Compilation failed.` | compiler | a language error at basic line N |
| `*** WARNING ...` | compiler | it built, but read it |
| `NAME.bas.asm (NNNN): error: ...` then `The likely source is line N in your basic source code:` | assembler (dasm) | usually an undefined name: a misspelled variable, label or graphic. `Unknown Mnemonic 'jmp .nowhere'` means label `nowhere` doesn't exist |
| `Fatal assembly error` | assembler | no ROM was made |
| `*** WARNING: The file size of NAME.bas.bin isn't correct.` | header | the ROM is broken (follows an assembler error) |

When the build works, `NAME.bas.report.txt` sums it up in `[section]`s of one fact per line:
`[rom]`, `[features]`, `[constants]`, `[variables]` (`xpos = a  ($00e6)`), and `[space left]`
(`main area of bank 1: 16180 bytes`). Watch the space left as the game grows; a negative
figure means that area overflowed.

Files the build leaves:

| File | Use |
|---|---|
| `NAME.bas.report.txt` | the build report: ROM format, space left per bank and DMA hole, features turned on, constants, and `dim`'d variables with their addresses. Read this first |
| `NAME.bas.a78` | the ROM, with the header emulators need: run this |
| `NAME.bas.bin` | the raw ROM, for flash carts |
| `NAME.bas.asm` | the generated assembly. Each basic line appears as a `;;line N;;` comment before its code |
| `NAME.bas.list.txt` | dasm listing: addresses and bytes for every line of the `.asm` |
| `NAME.bas.symbol.txt` | every symbol's address. Variables are plain names; basic labels are DASM locals, so `main` shows up as `N.main` |
| `7800basic_variable_redefs.h` | the feature flags this program turned on (`ROM128K = 1`, `DOUBLEWIDE = 1`, ...) |

## Source rules that break builds

- **Indentation is syntax.** Anything starting in column 0 is a label. Every command,
  including `#ifconst`/`#else`/`#endif`, `rem`, `dim` and `data`, must be indented by at
  least one space. Only labels and the `end` that closes a multi-line block (`data`, `asm`,
  `function`, `songdata`, ...) sit in column 0.
- **Keywords are lowercase**: `If` is `unknown keyword 'If'`. `set` options and their values
  aren't case-sensitive (`set romsize 128kBANKRAM` = `set ROMSIZE 128kbankram`).
- `set` commands go at the top, before other statements; `include` goes before everything.
- A program must never run off its end. The main loop is a label and a `goto` back to it.
- `if` needs `then`. Conditions can combine any number of `&&` and `||` (`&&` binds tighter),
  with parentheses for grouping and `!( ... )` to negate a group; evaluation short-circuits.
- `:` chains statements on one line. In an `if`, everything after `then` is conditional.
- Labels, variables and graphic names are case-sensitive (`dim Foo = a` then `foo = 1` is an
  assembler error).

## Data and arithmetic

- Variables are unsigned bytes that wrap (255 + 1 = 0). The free variables are `a`-`z` and
  `var0`-`var99`; `dim name = a` names one. Free RAM for arrays and tables is `$2200`-`$27FF`
  (`dim buf = $2200`). Formats ending in `RAM` add `$4000`-`$7FFF`; `BANKRAM` formats have two
  16K banks there, switched with `loadrambank bank1`/`bank2`.
- `a`-`z` are zero page. Pointers for indirect arrays (`p[[i]]`) must be two consecutive `a`-`z`
  variables.
- `temp1`-`temp9` are scratch: plot commands, some multiplication and division, and function
  calls overwrite them. Copy a result out right away. Function arguments arrive in
  `temp1`-`temp6`.
- An array index is a number or a plain variable (`buf[i]`); an expression (`buf[i+1]`) is a
  compile error, so compute it into a variable first. Many statements don't take array
  elements as arguments either: copy into a variable first, as the guide's notes say.
- `*` and `/` give 8-bit results. `a = x ** y` multiplies to 16 bits: the low byte goes to
  `a`, the high byte to `temp1`. `a = x // y` divides: the quotient goes to `a`, the
  remainder to `temp1` (the guide calls `//` modulus).
- Fractions need 8.8 fixed-point variables (`dim px = a.b`). With an 8.8 variable or a decimal
  as an operand, `+ - * /` do fixed-point math (8.8 values are signed in `*` and `/`; a byte
  target gets the whole part). The fraction survives only a single-operation statement
  (`v = v * .8`); longer expressions work in whole numbers. 8.8 `*` costs ~400-750 cycles and
  `/` ~900-1500 (`fmul88`/`fdiv88`); a byte times a decimal below 1 is ~170, powers of 2 are
  shifts. Decimals with `& | ^`, and `**`/`//` with 8.8 values, are compile errors.
- Scores are 3-byte BCD (`score0`, `score1`); assign them decimal literals (`score0 = 12345`).
- `memset buf 'c' n` and the character tools work in the `alphachars` order (default:
  space, `a`-`z`, then `.!?,"$():`). A character outside that set becomes `$FF` without a
  warning.
- `data` tables are skipped by the flow of code, so they can sit anywhere. `incbin` data isn't.
  A table can be longer than 256 bytes (for `memcpy`, `plotmap`...), but `tbl[x]` only reaches
  its first 256.
- `rand` returns 0-255. For a repeatable sequence, seed both halves of the generator:
  `rand = 77 : rand16 = 5`.

## Screen and frame structure

The usual loop: `clearscreen` (or `restorescreen`), plot sprites and characters, `drawscreen`
once per frame, `goto` back. `drawscreen` waits for the frame to finish.

```basic
 displaymode 160A
 incgraphic hero.png
 BACKGRND = $00
 P0C1 = $36 : P0C2 = $1A : P0C3 = $0F
 x = 76 : y = 80
main
 clearscreen
 if joy0left then x = x - 1
 if joy0right then x = x + 1
 plotsprite hero 0 x y
 drawscreen
 goto main
```

- Every color starts black, so nothing shows until you set `BACKGRND` and the palette
  registers (`P0C1`-`P0C3` for palette 0, up to `P7C3`). The palette is the second argument
  of `plotsprite`.
- `incgraphic` a PNG before using it. It must be an indexed PNG with no more colors than the
  display mode allows, and a width that's a multiple of the mode's character width; it's
  then referred to by its file name without `.png`.
- Text needs `characterset` before `plotchars`. With `set doublewide on`, each character is 2
  bytes, so character indexes are even.
- Too many objects per zone or per frame shows as flicker or slowdown; the build output gives
  the display objects allowed per zone.

## Banks

- `set romsize` above 48k means 16K banks. Code before the first `bank N` is bank 1. The last
  bank is always mapped (in 144k/272k/528k, bank 1 is also always mapped, at `$4000`).
- `goto label bankN` / `gosub label bankN` cross banks; `return otherbank` returns across banks.
  A plain `return` works for any caller, but `return otherbank` is a little faster for calls
  from other banks.
- `loadrombank` works only from the last bank. `loadrambank` needs a `BANKRAM` format.
- Graphics are read while the screen draws, so they must be in a bank that's mapped at that
  moment. The last bank (and bank 1 in 144k/272k/528k) always is. Graphics in a switched bank
  show correctly only while that bank stays mapped as the frame is drawn, so the code running
  during the frame must run from that bank, or have it selected with `loadrombank`.

## Checking that the game works

A clean build only means the code assembled. Run the `.a78` in an emulator, for example
[a7800](https://github.com/7800-devtools/a7800) or js7800, and look at the screen and memory.
For automated checks, pick a label the program reaches when it has done its work. Find its
address in `NAME.bas.symbol.txt` (`N.label`), stop there, and read the variables' addresses
from the same file. If you have the 7800basic source repo, `tests/run.py` and
`tests/lib/harness.lua` do exactly this with the pixy emulator, and `tests/lang/*.bas` are small
working programs for most language features.

If something misbehaves, find the statement's code in `NAME.bas.asm` under its `;;line N;;`
comment and read the generated 6502. Wrong code is usually visible there.

Known compiler bugs each have a test marked `@xfail` in the source repo (`python3
tests/run.py --list` lists them); at the moment there are none. A build that runs for more
than a few seconds has hung: kill it, and report the line that caused it.

## Inline assembly and the runtime

7800basic programs can contain assembly:

- `asm` ... `end` puts assembly at that point. Variables and `dim` names are assembler symbols
  (`lda PlayerX`). A basic label `foo` is `.foo` in the generated assembly.
- `inline file.asm` assembles a file at that point; `include file.asm` puts it in an area away
  from the code, to be called with `gosub` or as a function.

The runtime that every ROM contains is in `includes/`:

| File | What's in it |
|---|---|
| `std_routines.asm` | the NMI and frame handling, `drawscreen`, `plotsprite`, `plotcharacters`, `plotvalue`, controller reading, math helpers, bankswitch glue |
| `startup.asm` | console and runtime initialization |
| `7800basic.h` | the RAM map: every runtime variable's address, and the free areas |
| `7800.h` | hardware registers (MARIA, TIA, RIOT) |
| `7800basicheader.asm`, `7800basicfooter.asm` | ROM layout, bank setup, vectors |
| `macro.h`, `7800macro.h` | assembler macros |

The runtime is assembled conditionally: `ifconst FLAG` blocks are included only when the
program's statements and `set` options turn them on (see `7800basic_variable_redefs.h`).

**`docs/runtime_api.md`** documents each routine the generated code calls: the basic
statement it serves, its inputs and outputs, what it overwrites, and the flags it needs. It's
built from the `;;;` header above each routine (`grep -n '^;;; plotsprite' includes/*.asm`).
Most routines take their arguments in `temp1`-`temp9` rather than registers. To see exactly
how the compiler sets up a call, compile a one-line program that uses the statement and read
its `;;line N;;` block in `NAME.bas.asm`.

To write most of a game in assembly and still use 7800basic's display kernel and routines,
keep a small basic program that sets the options (`set romsize`, `displaymode`,
`incgraphic`...) and runs the frame loop, calling your code from `asm` blocks, with the code
itself pulled in by `inline`. **`samples/asmshell`** is a minimal working example. From
assembly, the `CALLPLOTSPRITE` and `CALLPLOTCHARS` macros (`includes/7800macro.h`) set up and
call the plot routines the same way the compiler does. The feature-flag table at the end of
`docs/runtime_api.md` says which `set` option or statement turns each optional part of the
runtime on. You only pay for the features you turn on.
