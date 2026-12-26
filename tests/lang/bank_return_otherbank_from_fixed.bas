 rem @desc "return otherbank" from a routine called by a bankswitched gosub in the fixed (last) bank
 rem @xfail a gosub from an always-present bank pushes no return bank, but "return otherbank" pops one: stack underflow at BS_return (also hits bank 1 code in 144k/272k/528k, where bank 1 is fixed at $4000)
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
