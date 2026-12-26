 rem @desc multiplying by even constants with a prime factor above 13 (34 = 2*17, 254 = 2*127)
 rem @xfail compiler hangs: checkmul() accepts every even constant, but mul() can only factor out 2,3,5,7,9,11,13
 rem @expect a = 238
 rem @expect b = 242
 rem @expect c = 178
 x = 7
 a = x * 34
 b = x * 254
 c = x * 62
testdone
 goto testdone
