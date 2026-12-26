 rem @desc integer division with //: quotient to the variable, remainder in temp1
 rem @expect a = 14
 rem @expect b = 2
 rem @expect c = 33
 rem @expect d = 1
 rem @expect e = 3
 rem @expect g = 1
 rem @expect i = 25
 rem @expect j = 0
 rem @expect k = 85
 rem @expect l = 0
 rem ** 100 // 7 = 14 r 2 (non power of two: div16 routine)
 x = 100
 a = x // 7
 b = temp1
 rem ** 100 // 3 by variable
 y = 3
 c = x // y
 d = temp1
 rem ** power of two divisors are done with shifts (quotients only here)
 x = 13 : e = x // 4
 x = 6 : g = x // 4
 x = 100 : i = x // 4
 j = temp1
 x = 255 : y = 3 : k = x // y
 l = temp1
testdone
 goto testdone
