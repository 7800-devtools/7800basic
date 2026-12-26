 rem @desc set romsize 144k: boots, and code in bank 8 runs (bank 1 calls it); plain return, see bank_return_otherbank_from_fixed
 rem @cart Mapper: SuperGame
 rem @donebank 0
 rem @expect a = 1
 rem @expect b = 8
 set romsize 144k
 a = 1
 gosub farcall bank8
testdone
 goto testdone

 bank 8
farcall
 b = 8
 return
