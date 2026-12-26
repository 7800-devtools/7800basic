 rem @desc 128kBANKRAM: two 16K RAM banks at $4000; the selected bank survives bank calls, goto, loadrombank, drawscreen
 rem @cart EXRAM: Yes \(32768 bytes, 2x16K banked\)
 rem ** each bank keeps its own contents, at both ends of the 16K
 rem @expect a = $A1
 rem @expect b = $A1 $A2 $B1 $B2
 rem @expect f = $A1
 rem ** gosub into bank 3 sees the caller's RAM bank; loadrambank there keeps bank 3 mapped
 rem @expect g = $A1 $B1 $33
 rem ** the RAM bank chosen in the subroutine is still selected after return otherbank
 rem @expect j = $B1
 rem ** drawscreen, goto otherbank, loadrombank and plain return leave it alone
 rem @expect k = $B1 $B1 $B1 $55 $B1 $55 $A1 $B1
 rem ** the debugger sees the bank selected at testdone
 rem @expect $4000 = $B1
 rem @expect $7FFF = $B2
 set romsize 128kBANKRAM
 dim lo = $4000
 dim hi = $7FFF
 rem ** bank1 is selected at startup
 lo = $A1
 loadrambank bank1
 a = lo
 hi = $A2
 loadrambank bank2
 lo = $B1
 hi = $B2
 loadrambank bank1
 b = lo
 c = hi
 loadrambank bank2
 d = lo
 e = hi
 rem ** the numeric form
 loadrambank 1
 f = lo
 loadrambank bank1
 gosub readram bank3
 j = lo
 loadrambank bank2
 drawscreen
 drawscreen
 k = lo
 goto part2 bank4
 bank 3
readram
 g = lo
 loadrambank bank2
 h = lo
 rem ** still running in bank 3: this reads bank 3's table
 i = tbl3[0]
 return otherbank

 data tbl3
 $33
end

 bank 4
part2
 l = lo
 gosub sub4
 goto part3

sub4
 m = lo
 return

 bank 5
 data tbl5
 $55
end

 bank 6
 rem ** called from the fixed bank: plain return (see bank_return_otherbank_from_fixed)
sub6
 r = lo
 return

 bank 8
 rem ** loadrombank is only allowed in the last (fixed) bank
part3
 loadrombank bank5
 n = tbl5[0]
 o = lo
 rem ** loadrambank keeps the ROM bank loadrombank selected
 loadrambank bank1
 p = tbl5[0]
 q = lo
 loadrambank bank2
 gosub sub6 bank6
 goto testdone

testdone
 goto testdone
