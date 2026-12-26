-- tests/lib/harness.lua: the pixy side of tests/run.py.
--
-- run.py writes spec.lua (the global SPEC) and loads it before this script:
--   done       address of the program's "testdone" label (nil for samples)
--   done_bank  optional bank for the done hook
--   timeout    frames to wait for testdone
--   settle     frames to run after testdone before ending (screenshots)
--   run_frames samples: run this many frames instead of waiting for testdone
--   shot       screenshot file name, or nil
--   reads      {addr, len} memory ranges to dump when testdone is reached
--
-- Everything for run.py is printed as "T:" lines; run.py does the checking.

local S = SPEC
local done_frame = nil

local function out(fmt, ...)
  print("T:" .. string.format(fmt, ...))
end

local function dump()
  for i, r in ipairs(S.reads) do
    local s = dbg.peek_range(r.addr, r.len)
    local hex = {}
    for j = 1, #s do hex[j] = string.format("%02x", s:byte(j)) end
    out("MEM %d %s", i, table.concat(hex))
  end
end

local function finish(f)
  if S.shot then dbg.shot(S.shot) end
  out("END frame=%d", f)
  dbg.quit(0)
end

if S.done then
  local function on_done(pc)
    if done_frame then return end
    done_frame = dbg.frame()
    out("DONE frame=%d line=%d", done_frame, dbg.scanline())
    dump()
  end
  if S.done_bank then dbg.on_exec(S.done, on_done, S.done_bank) else dbg.on_exec(S.done, on_done) end
end

dbg.on_crash(function(kind, pc)
  out("CRASH %s at $%04X frame %d", kind, pc, dbg.frame())
  dbg.quit(4)
end)

dbg.on_frame_end(function(f)
  if S.run_frames then
    if f >= S.run_frames then finish(f) end
  elseif done_frame then
    if f >= done_frame + S.settle then finish(f) end
  elseif f >= S.timeout then
    out("TIMEOUT after %d frames, pc=$%04X", f, dbg.regs().pc)
    dbg.quit(2)
  end
end)
