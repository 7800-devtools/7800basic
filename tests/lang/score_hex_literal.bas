 rem @desc score literals: $-prefixed BCD and decimal, in assignment, addition and subtraction
 rem @expect score0 = $01 $23 $45
 rem @expect score1 = $00 $01 $10
 score0 = $012345
 rem ** a short literal after a longer token, and $ in an addition and a subtraction
 score1 = 100
 score1 = score1 + $20
 score1 = score1 - $10
testdone
 goto testdone
