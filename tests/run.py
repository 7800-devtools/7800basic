#!/usr/bin/env python3
"""7800basic regression test runner.

Compiles each test program with the 7800basic toolchain, runs the ROM headless
in the pixy emulator, and checks memory, screenshots and compiler output
against expectations written into the test source as "rem @directive" lines.
See tests/README.md for the directive reference.

Only the Python standard library is needed. External tools: a C compiler and
flex (native toolchain), wasmtime (dasm.wasm, or --toolchain wasm), and pixy.
"""

import argparse
import concurrent.futures
import fnmatch
import hashlib
import os
import re
import shutil
import struct
import subprocess
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TESTS = ROOT / "tests"
BUILD = TESTS / "build"
OUT = TESTS / "out"
GOLDEN = TESTS / "golden"
ASSETS = TESTS / "assets"
HARNESS_LUA = TESTS / "lib" / "harness.lua"
SAMPLES = ROOT / "samples"
SAMPLES_CFG = TESTS / "samples.cfg"
SIZES = TESTS / "sizes.txt"            # ROM space/capacity baseline (committed)
ROM_SNAPSHOT = OUT / "rom_snapshot.txt"  # ROM hashes saved by --save-roms (local)
PIXY = os.environ.get("PIXY", "pixy")

SUITES = ["lang", "input", "screen", "errors"]

DEFAULT_TIMEOUT = 600      # frames to wait for the testdone label
DEFAULT_SAMPLE_FRAMES = 300
COMPILE_STEP_TIMEOUT = 10  # seconds per toolchain step (--step-timeout); the largest samples take ~2s in all

# ---------------------------------------------------------------------------
# small utilities


def die(msg):
    print("run.py: " + msg, file=sys.stderr)
    sys.exit(2)


def parse_int(text):
    """Parse a 7800basic-style number: 12, $0C, %1100, -1."""
    t = text.strip()
    neg = t.startswith("-")
    if neg:
        t = t[1:]
    if t.startswith("$"):
        v = int(t[1:], 16)
    elif t.startswith("0x"):
        v = int(t[2:], 16)
    elif t.startswith("%"):
        v = int(t[1:], 2)
    elif len(t) == 3 and t[0] == t[2] == "'":
        v = ord(t[1])
    else:
        v = int(t, 10)
    return -v if neg else v


def rmtree_inside(path, parent):
    """Remove a directory tree, refusing anything outside `parent`."""
    path = Path(path).resolve()
    parent = Path(parent).resolve()
    if parent not in path.parents:
        raise RuntimeError("refusing to remove %s (outside %s)" % (path, parent))
    if path.exists():
        shutil.rmtree(path)


# ---------------------------------------------------------------------------
# PNG read/write (8-bit RGB/RGBA, non-interlaced: what pixy writes)


def png_read(path):
    data = Path(path).read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("%s: not a PNG" % path)
    pos, idat, w = 8, b"", None
    while pos < len(data):
        n, kind = struct.unpack(">I4s", data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + n]
        if kind == b"IHDR":
            w, h, depth, ctype, _, _, interlace = struct.unpack(">IIBBBBB", body)
            if depth != 8 or ctype not in (2, 6) or interlace:
                raise ValueError("%s: unsupported PNG format" % path)
            bpp = 3 if ctype == 2 else 4
        elif kind == b"IDAT":
            idat += body
        pos += 12 + n
    raw = zlib.decompress(idat)
    stride = w * bpp
    rows, prev, i = [], bytearray(stride), 0
    for _ in range(h):
        ftype = raw[i]
        line = bytearray(raw[i + 1:i + 1 + stride])
        i += 1 + stride
        for x in range(stride):
            a = line[x - bpp] if x >= bpp else 0
            b = prev[x]
            c = prev[x - bpp] if x >= bpp else 0
            if ftype == 1:
                line[x] = (line[x] + a) & 255
            elif ftype == 2:
                line[x] = (line[x] + b) & 255
            elif ftype == 3:
                line[x] = (line[x] + ((a + b) >> 1)) & 255
            elif ftype == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pred = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                line[x] = (line[x] + pred) & 255
        prev = line
        rows.append(bytes(line) if bpp == 3 else bytes(v for j, v in enumerate(line) if j % 4 != 3))
    return w, h, rows


def png_write(path, w, h, rows):
    def chunk(kind, body):
        c = struct.pack(">I", len(body)) + kind + body
        return c + struct.pack(">I", zlib.crc32(kind + body) & 0xFFFFFFFF)
    raw = b"".join(b"\x00" + r for r in rows)
    Path(path).write_bytes(b"\x89PNG\r\n\x1a\n" +
                           chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) +
                           chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def png_compare(golden, actual, diff_out=None):
    """Return None when identical, else a short description (and write a diff image)."""
    gw, gh, grows = png_read(golden)
    aw, ah, arows = png_read(actual)
    if (gw, gh) != (aw, ah):
        return "size %dx%d, golden is %dx%d" % (aw, ah, gw, gh)
    count, box = 0, None
    diff_rows = []
    for y in range(gh):
        g, a = grows[y], arows[y]
        if g == a:
            diff_rows.append(bytes(v // 4 for v in a))
            continue
        out = bytearray(v // 4 for v in a)
        for x in range(gw):
            if g[x * 3:x * 3 + 3] != a[x * 3:x * 3 + 3]:
                count += 1
                out[x * 3:x * 3 + 3] = b"\xff\x00\xff"
                box = (min(box[0], x), min(box[1], y), max(box[2], x), max(box[3], y)) if box else (x, y, x, y)
        diff_rows.append(bytes(out))
    if not count:
        return None
    if diff_out:
        png_write(diff_out, gw, gh, diff_rows)
    return "%d pixels differ in box (%d,%d)-(%d,%d)" % ((count,) + box)


# ---------------------------------------------------------------------------
# toolchain


NATIVE_TOOLS = {
    # name: (sources that trigger a rebuild, build recipe key)
    "7800basic": ["7800bas.c", "statements.c", "keywords.c", "minitar.c",
                  "statements.h", "keywords.h", "atarivox.h", "minitar.h"],
    "7800preprocess": ["preprocess.lex"],
    "7800optimize": ["optimize.lex"],
    "7800postprocess": ["postprocess.c"],
    "7800filter": ["filter.c"],
    "7800header": ["7800header.c"],
    "7800sign": ["7800sign.c"],
    "7800makecc2": ["7800makecc2.c"],
    "banksetsymbols": ["banksetsymbols.c"],
}


def build_native(verbose=False):
    """Build the native toolchain from the current sources into tests/build/bin."""
    bindir = BUILD / "bin"
    bindir.mkdir(parents=True, exist_ok=True)
    libdir = ROOT / "contrib" / "adhoc"
    if not (libdir / "lib" / "libpng.a").exists() or not (libdir / "lib" / "liblzsa.a").exists():
        print("building static libraries (zlib, libpng, lzsa) into contrib/adhoc ...")
        r = subprocess.run(["sh", "./make_libraries_adhoc_static.sh"], cwd=ROOT / "contrib" / "src",
                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        if r.returncode or not (libdir / "lib" / "libpng.a").exists():
            print(r.stdout[-4000:])
            die("building contrib libraries failed")
    cc = os.environ.get("CC", "cc")
    for tool, deps in NATIVE_TOOLS.items():
        exe = bindir / tool
        newest = max((ROOT / d).stat().st_mtime for d in deps)
        if exe.exists() and exe.stat().st_mtime >= newest:
            continue
        if tool == "7800basic":
            cmds = [[cc, "-o", str(exe), "7800bas.c", "statements.c", "keywords.c", "minitar.c",
                     "-L" + str(libdir / "lib"), "-I" + str(libdir / "include"),
                     "-lpng", "-lz", "-lm", "-llzsa"]]
        elif tool in ("7800preprocess", "7800optimize"):
            lexc = BUILD / (tool + ".lex.c")
            flags = ["-t"] + (["-i"] if tool == "7800optimize" else [])
            with open(lexc, "w") as f, open(ROOT / deps[0]) as src:
                r = subprocess.run(["flex"] + flags, stdin=src, stdout=f, stderr=subprocess.PIPE, text=True)
            if r.returncode:
                die("flex failed for %s:\n%s" % (tool, r.stderr))
            cmds = [[cc, "-o", str(exe), str(lexc)]]
        else:
            cmds = [[cc, "-o", str(exe), deps[0]]]
        print("building %s" % tool)
        for cmd in cmds:
            r = subprocess.run(cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
            if r.returncode:
                print(r.stdout)
                die("building %s failed" % tool)
            if verbose and r.stdout.strip():
                print(r.stdout)


class Toolchain:
    """Runs the 7800basic tools, either native (tests/build/bin) or the shipped .wasm files."""

    def __init__(self, kind):
        self.kind = kind
        self.wasmtime = shutil.which("wasmtime")
        dasm = os.environ.get("DASM")
        self.dasm = [dasm] if dasm else None
        if not self.dasm:
            if not self.wasmtime:
                die("wasmtime not found (needed for dasm.wasm); or set DASM=/path/to/native/dasm")
        if kind == "wasm" and not self.wasmtime:
            die("--toolchain wasm needs wasmtime in PATH")

    def argv(self, tool, args):
        if tool == "dasm" and self.dasm:
            return self.dasm + args
        if tool == "dasm" or self.kind == "wasm":
            return [self.wasmtime, "run", "--dir=.", "--dir=" + str(ROOT), str(ROOT / (tool + ".wasm"))] + args
        return [str(BUILD / "bin" / tool)] + args

    def version(self):
        r = subprocess.run(self.argv("7800basic", ["-v"]), cwd=ROOT, stdout=subprocess.PIPE,
                           stderr=subprocess.STDOUT, text=True)
        return r.stdout.strip().splitlines()[-1] if r.stdout.strip() else "?"


class CompileResult:
    def __init__(self):
        self.ok = False
        self.stage = None       # stage that failed
        self.log = []           # list of (stage, output)
        self.rom = None
        self.sym = None
        self.crashed = None     # set when a tool died from a signal

    def text(self):
        return "".join("==== %s\n%s\n" % (s, o) for s, o in self.log)


def compile_bas(tc, wd, bas, optimize, sign=True):
    """Mirror 7800basic.sh: preprocess, compile, postprocess(+optimize), assemble, sign, header.

    Keep this in step with 7800basic.sh when the pipeline changes."""
    res = CompileResult()
    wd = Path(wd)
    inc = str(ROOT)

    def step(stage, tool, args, stdin=None, stdout_file=None):
        fin = open(wd / stdin, "rb") if stdin else subprocess.DEVNULL
        fout = open(wd / stdout_file, "wb") if stdout_file else subprocess.PIPE
        try:
            r = subprocess.run(tc.argv(tool, args), cwd=wd, stdin=fin, stdout=fout,
                               stderr=subprocess.PIPE, timeout=COMPILE_STEP_TIMEOUT)
        except subprocess.TimeoutExpired:
            res.log.append((stage, "timed out after %ds (hung?)" % COMPILE_STEP_TIMEOUT))
            res.stage = stage
            return None
        finally:
            if stdin:
                fin.close()
            if stdout_file:
                fout.close()
        out = (r.stdout or b"").decode("latin-1") + r.stderr.decode("latin-1")
        if r.returncode < 0 or r.returncode >= 128:
            res.crashed = "%s crashed (%s)" % (stage, ("signal %d" % -r.returncode) if r.returncode < 0
                                               else "exit code %d" % r.returncode)
            out += "\n" + res.crashed
        res.log.append((stage, out))
        if r.returncode:
            res.stage = stage
            return None
        return out

    if step("preprocess", "7800preprocess", [], stdin=bas, stdout_file=bas + ".pre") is None:
        return res
    if step("7800basic", "7800basic", ["-i", inc, "-b", bas, "-p", bas + ".pre"]) is None:
        return res
    if step("postprocess", "7800postprocess", ["-i", inc],
            stdout_file=(bas + ".unopt.asm") if optimize else (bas + ".asm")) is None:
        return res
    if optimize:
        if step("optimize", "7800optimize", [], stdin=bas + ".unopt.asm", stdout_file=bas + ".asm") is None:
            return res
    if (wd / "banksetrom.asm").exists():
        if step("dasm-bankset", "dasm", [str(ROOT / "includes" / "banksetskeleton.asm"), "-I" + inc + "/includes",
                                         "-f3", "-lbanksetrom.list.txt", "-p20", "-sbanksetrom.symbol.txt",
                                         "-obanksetrom.bin"]) is None:
            return res
        if step("banksetsymbols", "banksetsymbols", []) is None:
            return res
    dasm_out = step("dasm", "dasm", [bas + ".asm", "-I" + inc + "/includes", "-f3", "-l" + bas + ".list.txt",
                                     "-p20", "-s" + bas + ".symbol.txt", "-o" + bas + ".bin"])
    # run the dasm output through 7800filter, as 7800basic.sh does: it adds the basic-line
    # hints to errors, and finishes the build report
    try:
        r = subprocess.run(tc.argv("7800filter", ["-r", bas]), cwd=wd, input=res.log[-1][1].encode("latin-1"),
                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=30)
        res.log[-1] = ("dasm", r.stdout.decode("latin-1"))
    except subprocess.TimeoutExpired:
        pass
    if dasm_out is None:
        return res
    if not (wd / (bas + ".bin")).exists():
        res.stage = "dasm"
        return res
    # signing brute-forces the BIOS signature (~0.5s); pixy doesn't run the BIOS, so the
    # unit-style suites skip it (the samples suite and --sign still exercise 7800sign)
    if sign and step("7800sign", "7800sign", ["-w", bas + ".bin"]) is None:
        return res
    if (wd / "banksetrom.asm").exists():
        with open(wd / (bas + ".bin"), "ab") as f:
            f.write((wd / "banksetrom.bin").read_bytes())
    if step("7800header", "7800header", ["-o", "-f", "a78info.cfg", bas + ".bin"]) is None:
        return res
    step("7800makecc2", "7800makecc2", [bas + ".bin"])
    res.rom = wd / (bas + ".a78")
    res.sym = wd / (bas + ".symbol.txt")
    res.ok = res.rom.exists()
    if not res.ok:
        res.stage = "7800header"
    return res


def read_symbols(path):
    """DASM symbol file -> {name: value}. Local labels ("3.main") are also entered as "main"."""
    syms, locals_seen = {}, {}
    for line in Path(path).read_text(errors="replace").splitlines()[1:]:
        parts = line.split()
        if len(parts) < 2 or "????" in line:
            continue
        try:
            val = int(parts[1], 16)
        except ValueError:
            continue
        name = parts[0]
        syms[name] = val
        m = re.match(r"^\d+\.(.+)$", name)
        if m:
            locals_seen.setdefault(m.group(1), set()).add(val)
    for name, vals in locals_seen.items():
        if name not in syms and len(vals) == 1:
            syms[name] = vals.pop()
    return syms


# ---------------------------------------------------------------------------
# test descriptions


DIRECTIVE = re.compile(r"^\s*rem\s+@([\w-]+)\s*(.*?)\s*$", re.I)
LOC = re.compile(r"^(?P<base>\$[0-9A-Fa-f]+|[A-Za-z_][A-Za-z0-9_]*)"
                 r"(?:\[(?P<idx>[^\]]+)\]|\+(?P<off>[$%]?[0-9A-Fa-f]+))?$")


class Expect:
    """One memory assertion: @expect LOC OP VALUE, LOC = B0 B1 ..., or INT.FRAC = 1.5."""

    def __init__(self, line, text):
        self.line, self.text = line, text
        m = re.match(r"^(\S+)\s*(==|=|!=|<>|<=|>=|<|>)\s*(.+)$", text)
        if not m:
            raise ValueError("bad @expect: %s" % text)
        lhs, op, rhs = m.groups()
        self.op = {"==": "=", "<>": "!="}.get(op, op)
        fm = re.match(r"^([A-Za-z_]\w*)\.([A-Za-z_]\w*)$", lhs)
        if fm:  # 8.8 fixed point: two separate locations
            if self.op != "=":
                raise ValueError("fixed point @expect only supports '='")
            v = float(rhs)
            whole = int(v // 1)
            frac = int(round((v - whole) * 256))
            if frac == 256:
                whole, frac = whole + 1, 0
            self.locs = [self._loc(fm.group(1)), self._loc(fm.group(2))]
            self.values = [whole & 255, frac & 255]
            return
        self.locs = [self._loc(lhs)]
        vals = rhs.split()
        if len(vals) > 1 and self.op != "=":
            raise ValueError("multi-byte @expect only supports '='")
        self.values = [parse_int(v) & 255 for v in vals]
        self.width = len(vals)

    @staticmethod
    def _loc(text):
        m = LOC.match(text)
        if not m:
            raise ValueError("bad location: %s" % text)
        off = m.group("idx") or m.group("off")
        return (m.group("base"), parse_int(off) if off else 0)

    def reads(self, syms):
        """[(addr, length)] to dump from the machine."""
        out = []
        for i, (base, off) in enumerate(self.locs):
            if base.startswith("$"):
                addr = int(base[1:], 16)
            elif base in syms:
                addr = syms[base]
            else:
                low = {k.lower(): v for k, v in syms.items()}
                if base.lower() not in low:
                    raise KeyError(base)
                addr = low[base.lower()]
            n = len(self.values) if len(self.locs) == 1 else 1
            out.append((addr + off, n))
        return out

    def check(self, actual):
        """actual: list of bytes, one entry per location (concatenated). Returns error text or None."""
        if self.op == "=":
            if actual == self.values:
                return None
        else:
            a, e = actual[0], self.values[0]
            if {"!=": a != e, "<": a < e, "<=": a <= e, ">": a > e, ">=": a >= e}[self.op]:
                return None
        fmt = lambda bs: " ".join("%d($%02X)" % (b, b) for b in bs)
        return "line %d: @expect %s -- got %s" % (self.line, self.text, fmt(actual))


class TestCase:
    def __init__(self, suite, path):
        self.suite = suite
        self.path = Path(path)
        self.name = self.path.stem
        self.id = "%s/%s" % (suite, self.name)
        self.desc = ""
        self.expects = []
        self.screenshot = False
        self.settle = None
        self.timeout = DEFAULT_TIMEOUT
        self.opt = "both"
        self.session = []
        self.compile_error = None
        self.compile_output = []
        self.report = []
        self.no_run = False
        self.cart = []
        self.skip = None
        self.xfail = None
        self.allow_suspect = False
        self.done_bank = None
        self.run_frames = None     # samples: run a fixed number of frames instead of waiting for testdone
        self.copy_dir = None       # samples: copy this whole directory into the work dir
        self.golden = GOLDEN / suite / (self.name + ".png")
        self.errors = []
        if self.path.suffix == ".bas":
            self._parse()

    def _parse(self):
        for n, line in enumerate(self.path.read_text(errors="replace").splitlines(), 1):
            m = DIRECTIVE.match(line)
            if not m:
                continue
            key, arg = m.group(1).lower(), m.group(2)
            try:
                if key == "desc":
                    self.desc = arg
                elif key == "expect":
                    self.expects.append(Expect(n, arg))
                elif key == "screenshot":
                    self.screenshot = True
                elif key == "settle":
                    self.settle = int(arg)
                elif key == "timeout":
                    self.timeout = int(arg)
                elif key == "opt":
                    if arg not in ("both", "on", "off"):
                        raise ValueError("@opt takes both, on or off")
                    self.opt = arg
                elif key == "session":
                    f = arg.split()
                    if len(f) != 4:
                        raise ValueError("@session takes: frames swcha swchb buttons")
                    # frame count is decimal; swcha/swchb/buttons are hex, as in pixy session files
                    self.session.append((int(f[0]),) + tuple(int(x.lstrip("$"), 16) for x in f[1:]))
                elif key == "compile-error":
                    self.compile_error = re.compile(arg or ".", re.I | re.M)
                elif key == "compile-output":
                    self.compile_output.append(re.compile(arg, re.I | re.M))
                elif key == "report":
                    self.report.append(re.compile(arg, re.I | re.M))
                elif key == "no-run":
                    self.no_run = True
                elif key == "cart":
                    self.cart.append(re.compile(arg, re.I))
                elif key == "skip":
                    self.skip = arg or "skipped"
                elif key == "xfail":
                    self.xfail = arg or "expected failure"
                elif key == "allow-suspect":
                    self.allow_suspect = True
                elif key == "donebank":
                    self.done_bank = int(arg)
                else:
                    raise ValueError("unknown directive @%s" % key)
            except ValueError as e:
                self.errors.append("line %d: %s" % (n, e))

    def variants(self):
        if self.compile_error is not None:
            return [False]
        return {"both": [False, True], "off": [False], "on": [True]}[self.opt]


def discover(args):
    cases = []
    for suite in SUITES:
        for p in sorted((TESTS / suite).glob("*.bas")):
            cases.append(TestCase(suite, p))
    cases += discover_samples()
    sel = []
    for c in cases:
        if args.suite and c.suite not in args.suite:
            continue
        if args.patterns and not any(fnmatch.fnmatch(c.id, p) or p in c.id for p in args.patterns):
            continue
        sel.append(c)
    return sel


def discover_samples():
    cfg = {}
    if SAMPLES_CFG.exists():
        for line in SAMPLES_CFG.read_text().splitlines():
            line = line.split("#", 1)[0].strip()
            if not line:
                continue
            name, *opts = line.split()
            cfg[name] = dict(o.split("=", 1) for o in opts)
    cases = []
    for d in sorted(p for p in SAMPLES.iterdir() if p.is_dir()):
        bas = d / (d.name + ".bas")
        if not bas.exists():
            continue
        c = TestCase("samples", bas)
        c.path = bas
        c.copy_dir = d
        conf = cfg.get(d.name, {})
        c.run_frames = int(conf.get("frames", DEFAULT_SAMPLE_FRAMES))
        c.screenshot = conf.get("screenshot", "on") != "off"
        c.skip = conf.get("skip")
        c.allow_suspect = conf.get("suspect") == "allow"
        c.no_run = conf.get("run", "on") == "off"
        c.desc = conf.get("desc", "sample program")
        mk = d / "Makefile"
        c.opt = "on" if (mk.exists() and re.search(r"COMPILER\}?\s+\$\{?PROJECT\}?\.bas\s+-O", mk.read_text())) else "off"
        if "opt" in conf:
            c.opt = conf["opt"]
        cases.append(c)
    return cases


# ---------------------------------------------------------------------------
# ROM space and capacity
#
# Each build reports what's left: ROM space per area/bank/DMA hole, the runtime's
# reserved area, display objects per zone, stack depth. tests/sizes.txt keeps a
# baseline of those per test, so an unintended increase in what the runtime or
# the generated code takes shows up as a failure. Figures named "... used" are
# better when smaller; all others are better when larger.

MEASURES = [
    (re.compile(r"(\d+) bytes of ROM space left in (?:the )?(.+?)\.?$"), lambda m: (m.group(2), m.group(1))),
    (re.compile(r"(\d+) bytes left in (?:the )?(7800basic reserved area)"), lambda m: (m.group(2), m.group(1))),
    (re.compile(r"(?:(bank #\d+), )?(GFX block #\d+) has (\d+) bytes left"),
     lambda m: (" ".join(filter(None, (m.group(1), m.group(2)))), m.group(3))),
    (re.compile(r"allowing (\d+) display objects per zone"), lambda m: ("display objects per zone", m.group(1))),
    (re.compile(r"stack allowance: *(\d+) nested subroutines"), lambda m: ("stack depth (nested subroutines)", m.group(1))),
    (re.compile(r"\((\w+) module is using *(\d+) *bytes of ram\)"), lambda m: ("%s RAM used" % m.group(1), m.group(2))),
]


def build_measures(text):
    """{figure name: value} from a build's output."""
    out = {}
    for line in text.splitlines():
        line = line.strip()
        for rx, get in MEASURES:
            m = rx.search(line)
            if m:
                name, value = get(m)
                out[name] = int(value)
                break
    return out


def read_table(path):
    """tab-separated "id<TAB>key<TAB>value" lines -> {id: {key: value}}"""
    table = {}
    if path.exists():
        for line in path.read_text().splitlines():
            if line and not line.startswith("#"):
                tid, key, value = line.split("\t")
                table.setdefault(tid, {})[key] = value
    return table


def write_table(path, table, header):
    lines = header[:]
    for tid in sorted(table):
        for key in sorted(table[tid]):
            lines.append("%s\t%s\t%s" % (tid, key, table[tid][key]))
    path.write_text("\n".join(lines) + "\n")


SIZES_HEADER = [
    "# ROM space and capacity left in each test's build, from the build output: test, figure, value.",
    "# run.py fails a test when a figure gets worse than this (less left, or more \"used\").",
    "# Written by \"python3 tests/run.py -u\"; review the changes it prints before committing.",
]


def check_sizes(o, args):
    base = args.sizes.get(o.id)
    if base is None:
        o.size_status = "new"
        return
    for key, value in sorted(o.measures.items()):
        if key not in base or int(base[key]) == value:
            continue
        was = int(base[key])
        worse = value > was if key.endswith(" used") else value < was
        if worse and not args.update:
            o.problems.append("size: %s went from %d to %d (%+d); if that's intended, record it with -u"
                              % (key, was, value, value - was))
        elif not worse:
            o.size_status = "improved"


def check_rom(o, args, rom):
    o.rom_hash = hashlib.sha1(rom.read_bytes()).hexdigest()
    if args.same_roms:
        saved = args.snapshot.get(o.id, {}).get("sha1")
        if saved is None:
            o.problems.append("no saved ROM for this test in %s (run --save-roms first)" % ROM_SNAPSHOT.relative_to(ROOT))
        elif saved != o.rom_hash:
            o.problems.append("ROM differs from the one saved with --save-roms")


# ---------------------------------------------------------------------------
# running one case


class Outcome:
    def __init__(self, case, optimize):
        self.case = case
        self.optimize = optimize
        self.status = None   # PASS FAIL XFAIL XPASS SKIP
        self.problems = []
        self.notes = []
        self.wd = None
        self.measures = None     # build_measures() of a successful compile
        self.size_status = None  # "new" (no baseline) or "improved"
        self.rom_hash = None

    @property
    def id(self):
        return self.case.id + (" [O]" if self.optimize else "")


def lua_str(s):
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'


def run_case(case, optimize, tc, args):
    o = Outcome(case, optimize)
    if case.skip:
        o.status = "SKIP"
        o.notes.append(case.skip)
        return o
    if case.errors:
        o.problems += case.errors
        return finish(o, args)

    wd = OUT / case.suite / (case.name + (".O" if optimize else ""))
    o.wd = wd
    rmtree_inside(wd, OUT)
    if case.copy_dir:
        shutil.copytree(case.copy_dir, wd)
    else:
        wd.mkdir(parents=True)
        for a in ASSETS.iterdir():
            if a.is_file():
                shutil.copy(a, wd)
        extra = case.path.parent / case.name
        if extra.is_dir():
            shutil.copytree(extra, wd, dirs_exist_ok=True)
        shutil.copy(case.path, wd)
    bas = case.path.name

    cr = compile_bas(tc, wd, bas, optimize, sign=args.sign or case.suite == "samples")
    (wd / "compile.log").write_text(cr.text())
    if case.compile_error is not None:
        if cr.crashed:
            o.problems.append("expected a compile error, but the toolchain crashed: %s:\n%s"
                              % (cr.crashed, tail(cr.text())))
        elif cr.ok:
            o.problems.append("compiled, but a compile error was expected (%s)" % case.compile_error.pattern)
        elif not case.compile_error.search(cr.text()):
            o.problems.append("compile failed in %s, but output doesn't match /%s/:\n%s"
                              % (cr.stage, case.compile_error.pattern, tail(cr.text())))
        check_report(case, o, tc, wd / (bas + ".report.txt"))
        return finish(o, args)
    if not cr.ok:
        o.problems.append("compile failed in %s:\n%s" % (cr.stage, tail(cr.text())))
        return finish(o, args)
    check_report(case, o, tc, wd / (bas + ".report.txt"))
    for rx in case.compile_output:
        if not rx.search(cr.text()):
            o.problems.append("compiler output doesn't match /%s/" % rx.pattern)
    m = re.search(r"(\d+) bytes of ROM space left in the main area", cr.text())
    if m:
        o.notes.append("%s bytes free" % m.group(1))
    o.measures = build_measures(cr.text())
    if args.check_sizes:
        check_sizes(o, args)
    check_rom(o, args, cr.rom)
    if case.no_run:
        return finish(o, args)

    run_pixy(case, o, cr, wd, args)
    return finish(o, args)


def check_report(case, o, tc, report):
    # build reports come from the C sources; the shipped .wasm tools may predate them
    if not case.report or tc.kind != "native":
        return
    if not report.exists():
        o.problems.append("no build report %s" % report.name)
        return
    text = report.read_text(errors="replace")
    for rx in case.report:
        if not rx.search(text):
            o.problems.append("build report doesn't match /%s/:\n%s" % (rx.pattern, tail(text, 40)))


def tail(text, n=25):
    lines = [l for l in text.splitlines() if l.strip()]
    return "\n".join("      " + l for l in lines[-n:])


def run_pixy(case, o, cr, wd, args):
    syms = read_symbols(cr.sym)
    reads = []      # flattened (addr, len) list sent to the harness
    owners = []     # (expect, [indices into reads])
    for e in case.expects:
        try:
            r = e.reads(syms)
        except KeyError as k:
            o.problems.append("line %d: unknown symbol %s" % (e.line, k))
            continue
        owners.append((e, list(range(len(reads), len(reads) + len(r)))))
        reads += r
    if o.problems:
        return

    done = None
    if case.run_frames is None:
        done = syms.get("testdone")
        if done is None:
            o.problems.append("no 'testdone' label in the program")
            return
    shot = wd / "actual.png" if case.screenshot else None
    settle = case.settle if case.settle is not None else (2 if case.screenshot else 0)

    spec = ["SPEC = {"]
    spec.append("  done = %s," % (done if done is not None else "nil"))
    spec.append("  done_bank = %s," % (case.done_bank if case.done_bank is not None else "nil"))
    spec.append("  timeout = %d, settle = %d," % (case.timeout, settle))
    spec.append("  run_frames = %s," % (case.run_frames if case.run_frames else "nil"))
    spec.append("  shot = %s," % (lua_str(shot.name) if shot else "nil"))
    spec.append("  reads = {%s}," % ", ".join("{addr=%d, len=%d}" % r for r in reads))
    spec.append("}")
    (wd / "spec.lua").write_text("\n".join(spec) + "\n")

    cmd = [PIXY, "--headless", "--no-remaster", "--shot-scale", "1",
           "--max-frames", str((case.run_frames or case.timeout) + settle + 10),
           "--script", "spec.lua", "--script", str(HARNESS_LUA)]
    if args.lint:
        cmd.append("--lint")
    if case.session:
        lines = ["VOXY-SESSION 1", "platform 7800", "seed 0", "columns swcha swchb buttons"]
        lines += ["%d %02x %02x %x" % s for s in case.session]
        (wd / "input.session").write_text("\n".join(lines) + "\n")
        # a headless --play stops when the session runs out; pixy 0.105 ignores --frames
        # with --play, but honours --test-frames (which also prints state hashes)
        cmd += ["--play", "input.session", "--test-frames", str((case.run_frames or case.timeout) + settle + 5)]
    cmd.append(cr.rom.name)
    try:
        r = subprocess.run(cmd, cwd=wd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=120)
    except subprocess.TimeoutExpired:
        o.problems.append("pixy timed out")
        return
    out = r.stdout.decode("latin-1")
    (wd / "pixy.log").write_text(out)

    mem, ended = {}, False
    for line in out.splitlines():
        if line.startswith("T:MEM "):
            parts = line.split()
            mem[int(parts[1]) - 1] = list(bytes.fromhex(parts[2] if len(parts) > 2 else ""))
        elif line.startswith("T:TIMEOUT"):
            o.problems.append("testdone never reached (%s)" % line[2:])
        elif line.startswith("T:CRASH"):
            o.problems.append("emulated program crashed: %s" % line[8:])
        elif line.startswith("T:END"):
            ended = True
        elif line.startswith("SUSPECT") and not case.allow_suspect:
            o.problems.append("pixy: " + line.strip())
        elif line.startswith("LINT ") and args.lint:
            o.notes.append(line.strip())
        elif line.startswith("dbg: error"):
            o.problems.append("harness: " + line.strip())
        elif line.startswith("Cartridge Warning"):
            o.problems.append("pixy: " + line.strip())
    for line in out.splitlines():
        if line.startswith("Cartridge Loaded:"):
            for rx in case.cart:
                if not rx.search(line):
                    o.problems.append("cart line doesn't match /%s/: %s" % (rx.pattern, line))
    if r.returncode != 0 and not o.problems:
        o.problems.append("pixy exited with code %d:\n%s" % (r.returncode, tail(out)))
    if not ended and not o.problems:
        o.problems.append("harness did not finish:\n%s" % tail(out))
    for e, idxs in owners:
        if not all(i in mem for i in idxs):
            if ended:
                o.problems.append("line %d: no memory dump for @expect %s" % (e.line, e.text))
            continue
        err = e.check(sum((mem[i] for i in idxs), []))
        if err:
            o.problems.append(err)

    if shot and ended:
        if not shot.exists():
            o.problems.append("no screenshot was written")
        elif args.update and not o.problems and o.optimize == o.case.variants()[0]:
            o.case.golden.parent.mkdir(parents=True, exist_ok=True)
            if not o.case.golden.exists() or png_compare(o.case.golden, shot):
                png_write(o.case.golden, *png_read(shot))   # recompressed: pixy's PNGs are ~10x larger
                o.notes.append("golden updated")
        elif not o.case.golden.exists():
            o.problems.append("no golden image %s (inspect %s, then bless with --update)"
                              % (o.case.golden.relative_to(ROOT), shot.relative_to(ROOT)))
        else:
            d = png_compare(o.case.golden, shot, wd / "diff.png")
            if d:
                o.problems.append("screenshot differs from %s: %s (see %s)"
                                  % (o.case.golden.relative_to(ROOT), d, (wd / "diff.png").relative_to(ROOT)))


def finish(o, args):
    failed = bool(o.problems)
    if o.case.xfail:
        o.status = "XPASS" if not failed else "XFAIL"
        if not failed:
            o.problems.append("expected to fail (%s), but passed: remove @xfail?" % o.case.xfail)
    else:
        o.status = "FAIL" if failed else "PASS"
    if o.status in ("PASS", "XFAIL") and o.wd and not args.keep:
        rmtree_inside(o.wd, OUT)
    return o


# ---------------------------------------------------------------------------


def main():
    global COMPILE_STEP_TIMEOUT
    ap = argparse.ArgumentParser(description="7800basic regression tests (pixy-based)")
    ap.add_argument("patterns", nargs="*", help="run tests whose id contains/matches these (e.g. lang/for*)")
    ap.add_argument("-s", "--suite", action="append", choices=SUITES + ["samples"],
                    help="only this suite (repeatable)")
    ap.add_argument("-t", "--toolchain", choices=["native", "wasm"], default="native",
                    help="native: build from the C sources (default); wasm: the shipped *.wasm binaries")
    ap.add_argument("-j", "--jobs", type=int, default=os.cpu_count() or 2)
    ap.add_argument("-u", "--update", action="store_true",
                    help="write/refresh golden screenshots and the ROM size baseline (tests/sizes.txt)")
    ap.add_argument("-k", "--keep", action="store_true", help="keep work dirs of passing tests in tests/out")
    ap.add_argument("-v", "--verbose", action="store_true", help="show notes (ROM space left, lint)")
    ap.add_argument("--lint", action="store_true", help="run pixy with --lint and show findings")
    ap.add_argument("-l", "--list", action="store_true", help="list tests and exit")
    ap.add_argument("--no-build", action="store_true", help="don't rebuild the native toolchain")
    ap.add_argument("--sign", action="store_true", help="run 7800sign in every suite (default: samples only)")
    ap.add_argument("--save-roms", action="store_true",
                    help="save a hash of every ROM built (to compare against later with --same-roms)")
    ap.add_argument("--same-roms", action="store_true",
                    help="fail any test whose ROM differs from the one saved with --save-roms")
    ap.add_argument("--step-timeout", type=int, default=COMPILE_STEP_TIMEOUT,
                    help="seconds before a toolchain step counts as hung (default %(default)s)")
    args = ap.parse_args()
    COMPILE_STEP_TIMEOUT = args.step_timeout
    if args.save_roms and args.same_roms:
        die("--save-roms and --same-roms can't be used together")
    # sizes depend on the compiler as well as the runtime, so they're only checked
    # against the toolchain built from these sources
    args.check_sizes = args.toolchain == "native"
    args.sizes = read_table(SIZES)
    args.snapshot = read_table(ROM_SNAPSHOT)

    cases = discover(args)
    if args.list:
        for c in cases:
            print("%-36s %s%s" % (c.id, c.desc, ("  [xfail: %s]" % c.xfail) if c.xfail else ""))
        return 0
    if not cases:
        die("no tests selected")
    if not shutil.which(PIXY):
        die("pixy not found in PATH (see external/docs/pixy_setup.md)")
    if args.toolchain == "native" and not args.no_build:
        build_native(args.verbose)
    tc = Toolchain(args.toolchain)
    OUT.mkdir(parents=True, exist_ok=True)
    print("7800basic tests: %s toolchain (%s), %d test programs" % (args.toolchain, tc.version(), len(cases)))

    # samples are the slowest jobs: start them first so the pool stays busy at the end
    jobs = sorted(((c, opt) for c in cases for opt in c.variants()), key=lambda j: j[0].suite != "samples")
    # With --update, a case's first variant writes the golden and the others are then
    # compared against it, so run all first variants before the rest.
    batches = [jobs]
    if args.update:
        batches = [[j for j in jobs if j[1] == j[0].variants()[0]],
                   [j for j in jobs if j[1] != j[0].variants()[0]]]
    results = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as ex:
        for batch in batches:
            futs = [ex.submit(run_case, c, opt, tc, args) for c, opt in batch]
            for f in concurrent.futures.as_completed(futs):
                o = f.result()
                results.append(o)
                if o.status in ("FAIL", "XPASS") or args.verbose:
                    line = "%-5s %s" % (o.status, o.id)
                    if o.notes and args.verbose:
                        line += "  (" + "; ".join(o.notes) + ")"
                    print(line)
                    for p in o.problems:
                        print("      " + p.replace("\n", "\n      "))

    counts = {}
    for o in results:
        counts[o.status] = counts.get(o.status, 0) + 1
    order = ["PASS", "FAIL", "XFAIL", "XPASS", "SKIP"]
    print("\n" + ", ".join("%d %s" % (counts[k], k.lower()) for k in order if k in counts))
    report_sizes(results, cases, args)
    api = ROOT / "runtimeapi.py"
    if api.exists():
        r = subprocess.run([sys.executable, str(api), "--check"], stdout=subprocess.PIPE, text=True)
        if r.returncode:
            print("warning: " + r.stdout.strip())
    if args.save_roms:
        snap = args.snapshot
        for o in results:
            if o.rom_hash:
                snap[o.id] = {"sha1": o.rom_hash}
        write_table(ROM_SNAPSHOT, snap, ["# ROM hashes saved by run.py --save-roms"])
        print("saved %d ROM hashes to %s" % (sum(1 for o in results if o.rom_hash), ROM_SNAPSHOT.relative_to(ROOT)))
    bad = sorted(o.id for o in results if o.status in ("FAIL", "XPASS"))
    if bad:
        print("failed: " + " ".join(bad))
        print("work dirs of failures are in %s" % OUT.relative_to(ROOT))
    return 1 if bad else 0


def report_sizes(results, cases, args):
    if not args.check_sizes:
        return
    measured = [o for o in results if o.measures is not None]
    if not args.update:
        new = sorted(o.id for o in measured if o.size_status == "new")
        better = sorted(o.id for o in measured if o.size_status == "improved")
        if new:
            print("%d tests have no size baseline yet (record with -u): %s" % (len(new), " ".join(new[:8]) + (" ..." if len(new) > 8 else "")))
        if better:
            print("%d tests take less space than their baseline (record with -u): %s" % (len(better), " ".join(better[:8]) + (" ..." if len(better) > 8 else "")))
        return
    table = args.sizes
    changes = []
    for o in measured:
        old = table.get(o.id, {})
        now = {k: str(v) for k, v in o.measures.items()}
        for key in sorted(set(old) | set(now)):
            if old.get(key) != now.get(key):
                changes.append("  %-28s %-36s %s -> %s" % (o.id, key, old.get(key, "-"), now.get(key, "-")))
        table[o.id] = now
    # a full run also drops tests that no longer exist
    if not args.patterns and not args.suite:
        ids = {c.id + s for c in cases for s in ("", " [O]")}
        for tid in [t for t in table if t not in ids]:
            changes.append("  %-28s (removed)" % tid)
            del table[tid]
    write_table(SIZES, table, SIZES_HEADER)
    print("size baseline %s: %d figures changed" % (SIZES.relative_to(ROOT), len(changes)))
    for line in changes[:40]:
        print(line)
    if len(changes) > 40:
        print("  ... (%d more; see git diff %s)" % (len(changes) - 40, SIZES.relative_to(ROOT)))


if __name__ == "__main__":
    sys.exit(main())
