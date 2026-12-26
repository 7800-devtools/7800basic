 rem @desc set romsize 528k: boots, and code in bank 32 runs (bank 1 calls it); plain return, see bank_return_otherbank_from_fixed
 rem @cart Mapper: SuperGame
 rem @donebank 0
 rem @expect a = 1
 rem @expect b = 32
 set romsize 528k
 a = 1
 gosub farcall bank32
testdone
 goto testdone

 bank 32
farcall
 b = 32
 return
