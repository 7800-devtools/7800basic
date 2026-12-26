 rem @desc set romsize 16k: boots, and code in bank 1 runs (bank 1 calls it)
 rem @cart ^Cartridge Loaded: 16384 bytes, Mapper: Linear
 rem @expect a = 1
 rem @expect b = 1
 set romsize 16k
 a = 1
 b = 1
testdone
 goto testdone
