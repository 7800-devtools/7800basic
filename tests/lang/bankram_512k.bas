 rem @desc 512kBANKRAM: both RAM banks, with calls into the highest switched bank (31)
 rem @cart EXRAM: Yes \(32768 bytes, 2x16K banked\)
 rem @expect a = $A1 $B1 $A1
 rem @expect d = $B1 $31 $A1 $31 $A1
 rem @expect i = $B1 $A1
 set romsize 512kBANKRAM
 dim lo = $4000
 loadrambank bank1
 lo = $A1
 loadrambank bank2
 lo = $B1
 loadrambank bank1
 a = lo
 loadrambank bank2
 b = lo
 loadrambank bank1
 c = lo
 rem ** bank 31 sees RAM bank 2, switches to RAM bank 1 and still reads its own ROM
 loadrambank bank2
 gosub high bank31
 rem ** RAM bank 1, chosen in bank 31, is still selected after return otherbank
 h = lo
 rem ** gosub from the fixed bank, with RAM bank 2 selected
 loadrambank bank2
 goto fixed

 bank 31
high
 d = lo
 e = tbl[0]
 loadrambank bank1
 f = lo
 g = tbl[0]
 return otherbank
 rem ** called from the fixed bank: plain return (see bank_return_otherbank_from_fixed)
high2
 i = lo
 loadrambank bank1
 return

 data tbl
 $31
end

 bank 32
fixed
 gosub high2 bank31
 j = lo
 goto testdone
testdone
 goto testdone
