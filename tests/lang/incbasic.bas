 rem @desc incbasic splices another basic file in place
 rem @expect a = 1
 rem @expect b = 2
 rem @expect c = 3
 a = 1
 incbasic incbasic_part.bas
 c = b + 1
testdone
 goto testdone
