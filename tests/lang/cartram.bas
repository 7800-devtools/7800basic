 rem @desc 128kRAM: 16K of cartridge RAM at $4000-$7FFF
 rem @cart EXRAM: Yes
 rem @donebank 0
 rem @expect a = $11
 rem @expect b = $22
 rem @expect c = $33
 rem @expect $4000 = $11
 rem @expect $7FFF = $33
 set romsize 128kRAM
 dim ramlo = $4000
 dim rammid = $5A5A
 dim ramhi = $7FFF
 ramlo = $11
 rammid = $22
 ramhi = $33
 a = ramlo
 b = rammid
 c = ramhi
testdone
 goto testdone
