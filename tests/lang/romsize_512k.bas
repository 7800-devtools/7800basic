 rem @desc set romsize 512k: boots, and code in bank 31 runs (bank 1 calls it)
 rem @cart 524288 bytes, Mapper: SuperGame
 rem @donebank 0
 rem @expect a = 1
 rem @expect b = 31
 set romsize 512k
 a = 1
 gosub farcall bank31
testdone
 goto testdone

 bank 31
farcall
 b = 31
 return otherbank
