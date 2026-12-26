 rem @desc 16-bit multiplication with ** by constants: low byte to the variable, high byte in temp1
 rem @expect a = $90
 rem @expect b = $01
 rem @expect e = $F4
 rem @expect f = $01
 rem @expect g = $BC
 rem @expect h = $04
 rem ** 20 ** 20 = 400 = $0190 (inline shift/add code)
 x = 20
 a = x ** 20
 b = temp1
 rem ** 250 * 2 = 500 = $01F4 (power of two, inline shifts)
 x = 250
 e = x ** 2
 f = temp1
 rem ** 101 * 12 = 1212 = $04BC
 x = 101
 g = x ** 12
 h = temp1
testdone
 goto testdone
