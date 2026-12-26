 rem @desc set romsize 48k: boots, and code in bank 1 runs (bank 1 calls it)
 rem @cart ^Cartridge Loaded: 49152 bytes, Mapper: Linear
 rem @expect a = 1
 rem @expect b = 1
 set romsize 48k
 a = 1
 b = 1
testdone
 goto testdone
