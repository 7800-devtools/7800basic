 rem @desc set romsize 256kRAM: boots, and code in bank 15 runs (bank 1 calls it)
 rem @cart EXRAM: Yes
 rem @donebank 0
 rem @expect a = 1
 rem @expect b = 15
 set romsize 256kRAM
 a = 1
 gosub farcall bank15
testdone
 goto testdone

 bank 15
farcall
 b = 15
 return otherbank
