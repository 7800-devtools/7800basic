 rem @desc || after a colon and at line start, with bit tests and comparisons, with and without else
 rem @timeout 120
 rem @expect a = 1 1 1 1 2 1
 g = %10100000 : x = 5
 a = 0 : if g{5} || g{7} then a = 1
 b = 0 : if g{5} || x = 9 then b = 1
 c = 0 : if x = 9 || g{7} then c = 1
 d = 0 : if x = 5 || x = 9 then d = 1 else d = 2
 e = 0 : if x = 9 || x = 8 then e = 1 else e = 2
 f = 0
 if g{6} || g{5} then f = 1
testdone
 goto testdone
