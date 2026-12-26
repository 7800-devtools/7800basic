 rem @desc set options and their values match regardless of case (romsize 128KbankRam, BANKSET On, optimization INLINERAND)
 rem @cart Bankset: Yes.*EXRAM: Yes \(32768 bytes, 2x16K banked\)
 rem @expect a = $A1 $B1
 set BANKSET On
 set ROMSIZE 128KbankRam
 set optimization INLINERAND
 dim lo = $4000
 loadrambank bank1
 lo = $A1
 loadrambank bank2
 lo = $B1
 loadrambank bank1
 a = lo
 loadrambank bank2
 b = lo
 goto testdone

 bank 8
testdone
 goto testdone
