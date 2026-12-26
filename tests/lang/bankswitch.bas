 rem @desc 128k bankswitching: gosub/goto across banks, return otherbank/thisbank, nested bank calls
 rem @cart Mapper: SuperGame
 rem @donebank 0
 rem @expect a = 1
 rem @expect b = 2
 rem @expect c = 3
 rem @expect d = 4
 rem @expect e = 5
 rem @expect f = 2
 rem @expect g = 7
 set romsize 128k
 a = 1
 gosub inbank2 bank2
 goto inbank3 bank3
back3
 rem ** bank 2 calls into bank 4, which returns to bank 2, which returns here
 gosub nested2 bank2
 rem ** a routine used from its own bank and from others
 f = 0
 gosub shared bank5
 g = 0
 gosub local5 bank5
 goto testdone
testdone
 goto testdone

 bank 2
inbank2
 b = 2
 return otherbank
nested2
 gosub inbank4 bank4
 e = d + 1
 return otherbank

 bank 3
inbank3
 c = 3
 goto back3 bank1

 bank 4
inbank4
 d = 4
 return otherbank

 bank 5
shared
 f = f + 1
 return
local5
 gosub shared
 g = f + 5
 return otherbank
