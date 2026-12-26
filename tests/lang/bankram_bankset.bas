 rem @desc banksets with 128kBANKRAM: both RAM banks from the CPU side, with calls into bank 7
 rem @cart Bankset: Yes.*EXRAM: Yes \(32768 bytes, 2x16K banked\)
 rem @expect a = $A1 $B1 $A1
 rem @expect d = $B1 $07 $A1 $07 $A1
 rem @expect i = $B1 $A1
 set banksets on
 set romsize 128kBANKRAM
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
 rem ** bank 7 sees RAM bank 2, switches to RAM bank 1 and still reads its own ROM
 loadrambank bank2
 gosub high bank7
 rem ** RAM bank 1, chosen in bank 7, is still selected after return otherbank
 h = lo
 rem ** gosub from the fixed bank, with RAM bank 2 selected
 loadrambank bank2
 goto fixed

 bank 7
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
 $07
end

 bank 8
fixed
 gosub high2 bank7
 j = lo
 goto testdone
testdone
 goto testdone
