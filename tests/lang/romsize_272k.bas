 rem @desc set romsize 272k: boots, and code in bank 16 runs (bank 1 calls it); plain return, see bank_return_otherbank_from_fixed
 rem @cart Mapper: SuperGame
 rem @donebank 0
 rem @expect a = 1
 rem @expect b = 16
 set romsize 272k
 a = 1
 gosub farcall bank16
testdone
 goto testdone

 bank 16
farcall
 b = 16
 return
