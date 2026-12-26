 rem @desc "return otherbank" from a routine called by a bankswitched gosub in the fixed (last) bank
 rem @donebank 0
 rem @timeout 120
 rem @expect a = 1
 rem @expect b = 2
 set romsize 128k
 goto start
testdone
 goto testdone

 bank 2
farcall
 b = 2
 return otherbank

 bank 8
start
 a = 1
 gosub farcall bank2
 goto testdone bank1
