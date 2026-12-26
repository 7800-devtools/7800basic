 rem @desc 256kBANKRAM: both RAM banks, with calls into the highest switched bank (15)
 rem @cart EXRAM: Yes \(32768 bytes, 2x16K banked\)
 rem @expect a = $A1 $B1 $A1
 rem @expect d = $B1 $15 $A1 $15 $A1
 rem @expect i = $B1 $A1
 set romsize 256kBANKRAM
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
 rem ** bank 15 sees RAM bank 2, switches to RAM bank 1 and still reads its own ROM
 loadrambank bank2
 gosub high bank15
 rem ** RAM bank 1, chosen in bank 15, is still selected after return otherbank
 h = lo
 rem ** gosub from the fixed bank, with RAM bank 2 selected
 loadrambank bank2
 goto fixed

 bank 15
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
 $15
end

 bank 16
fixed
 gosub high2 bank15
 j = lo
 goto testdone
testdone
 goto testdone
