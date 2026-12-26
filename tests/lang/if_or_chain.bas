 rem @desc chained || (three or four conditions): each position true, none true, bit tests, swapped compares, after a colon, else
 rem @timeout 120
 rem @expect a = 1 1 1 0 1 1
 rem @expect h = 2 1 1 0
 x = 5 : g = %10100000
 a = 0 : b = 0 : c = 0 : d = 0 : e = 0 : f = 0
 if x = 1 || x = 2 || x = 5 then a = 1
 if x = 5 || x = 2 || x = 3 then b = 1
 if x = 1 || x = 5 || x = 3 then c = 1
 if x = 1 || x = 2 || x = 3 then d = 1
 e = 0 : if g{0} || g{1} || g{7} then e = 1
 f = 0 : if x > 9 || g{6} || x < 2 || x = 5 then f = 1
 if x = 1 || x = 2 || x = 3 then h = 1 else h = 2
 if x = 1 || x = 5 || x = 3 then i = 1 else i = 2
 j = 0 : if x > 7 || x <= 2 || x >= 5 then j = 1
 k = 0 : if x > 7 || x <= 2 || x > 6 then k = 1
testdone
 goto testdone
