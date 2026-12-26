 rem @desc || with a bit test as the first condition, in an if that follows a colon
 rem @xfail the branch for the bit test gets an empty label ("bne ."), so the program hangs there; fine at the start of a line or with a comparison first
 rem @timeout 120
 rem @expect a = 1
 rem @expect b = 1
 g = %10100000 : x = 5
 a = 0 : if g{5} || g{7} then a = 1
 b = 0 : if g{5} || x = 9 then b = 1
testdone
 goto testdone
