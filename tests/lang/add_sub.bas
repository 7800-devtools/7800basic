 rem @desc 8-bit addition/subtraction with constants and variables, wraparound, ++/--
 rem @expect a = 12
 rem @expect b = 4
 rem @expect c = 44
 rem @expect d = 0
 rem @expect e = 255
 rem @expect f = 30
 rem @expect g = 1
 rem @expect h = 254
 rem @expect i = 10
 rem @expect j = 6
 rem @expect k = 4
 rem @expect l = 16
 rem @expect m = 0
 rem @expect n = 255
 rem @expect o = 100
 rem @expect p = 156
 x = 7 : y = 5
 a = x + y
 b = 9 - y
 c = x + 37
 d = 255 + 1 - 0
 rem ** wrap around through the top and bottom
 e = 0 : e = e - 1
 d = 255 : d = d + 1
 rem ** chained terms
 f = x + y + 10 + 8
 g = 2 - 1
 h = 0 - 2
 i = x + y - 2
 rem ** increment and decrement shorthand
 j = 5 : j++
 k = 5 : k--
 l = 15 : l = l + 1
 m = 255 : m++
 n = 0 : n--
 rem ** operand order for subtraction
 o = 200 - x - 93
 p = 0 - o
testdone
 goto testdone
