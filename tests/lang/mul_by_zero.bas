 rem @desc multiplying by a literal 0 gives 0
 rem @xfail compiler hangs: mul() loops forever on a 0 multiplicand (0 % 13 == 0)
 rem @expect a = 0
 rem @expect b = 0
 x = 7
 a = x * 0
 b = x ** 0
testdone
 goto testdone
