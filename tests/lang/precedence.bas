 rem @desc operator precedence and parentheses
 rem @expect a = 14
 rem @expect b = 20
 rem @expect c = 1
 rem @expect d = 11
 rem @expect e = 2
 rem @expect f = 26
 rem @expect g = 5
 rem @expect h = 6
 rem @expect i = 12
 rem @expect j = 3
 x = 2 : y = 3 : z = 4
 rem ** * binds tighter than +
 a = x + y * z
 b = (x + y) * z
 rem ** + binds tighter than &
 c = x + y & 7 + 2
 d = x * y + y + z / 2
 e = z - x - (y - 3) * 2 + 0
 f = (x + y) * (z + 1) + 1
 rem ** nested parentheses
 g = ((x + y) * (z - 2)) / 2
 h = (z + x) & (y + 3) | x
 i = x * (y + (z - 1)) + 0
 j = (40 / 4 - 7) * 1
testdone
 goto testdone
