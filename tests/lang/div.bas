 rem @desc division: power-of-two constants (shifts), other constants and variables (div8)
 rem @expect a = 50
 rem @expect b = 25
 rem @expect c = 12
 rem @expect d = 6
 rem @expect e = 33
 rem @expect f = 14
 rem @expect g = 20
 rem @expect h = 0
 rem @expect i = 255
 rem @expect j = 1
 rem @expect k = 100
 x = 100
 a = x / 2
 b = x / 4
 c = x / 8
 d = x / 16
 e = x / 3
 f = x / 7
 y = 5 : g = x / y
 y = 101 : h = x / y
 x = 255 : i = x / 1
 y = 255 : j = x / y
 rem ** dividing by a variable holding 1
 x = 100 : y = 1 : k = x / y
testdone
 goto testdone
