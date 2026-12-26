 rem @desc bitwise variables: var{n} set, clear, test and negated test
 rem @expect a = %10000101
 rem @expect b = %11110111
 rem @expect c = 1
 rem @expect d = 0
 rem @expect e = 1
 rem @expect f = 0
 rem @expect g = %00000100
 rem @expect h = 1
 rem @expect i = 0
 a = 0
 a{0} = 1
 a{2} = 1
 a{7} = 1
 b = $FF
 b{3} = 0
 c = 0 : if a{7} then c = 1
 d = 0 : if a{1} then d = 1
 e = 0 : if !a{1} then e = 1
 f = 0 : if !a{2} then f = 1
 rem ** copy a bit from one variable to another
 g = 0
 g{2} = a{2}
 rem ** bit tests on the result of the copy
 h = 0 : if g{2} then h = 1
 i = 0 : if g{0} then i = 1
testdone
 goto testdone
