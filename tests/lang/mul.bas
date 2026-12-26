 rem @desc multiplication: constant (inline shift/add) and variable (mul8) operands
 rem @expect a = 14
 rem @expect b = 21
 rem @expect c = 35
 rem @expect d = 49
 rem @expect e = 70
 rem @expect f = 112
 rem @expect g = 91
 rem @expect h = 77
 rem @expect i = 63
 rem @expect j = 182
 rem @expect k = 120
 rem @expect l = 0
 rem @expect m = 64
 rem @expect n = 200
 rem @expect o = 7
 rem @expect q = 51
 x = 7 : y = 15 : w = 0
 a = x * 2
 b = x * 3
 c = x * 5
 d = x * 7
 e = x * 10
 f = x * 16
 g = x * 13
 h = x * 11
 i = x * 9
 j = x * 26
 rem ** variable * variable goes through mul8
 v = 8
 k = y * v
 l = y * w
 rem ** results wrap to 8 bits: 40*8 = 320 -> 64
 z = 40 : m = z * v
 n = 100 * 2
 o = x * 1
 rem ** non-optimizable constant (17*3=51)
 u = 3 : q = u * 17
testdone
 goto testdone
