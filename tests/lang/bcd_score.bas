 rem @desc BCD score variables and the dec statement
 rem @expect score0 = $00 $10 $00
 rem @expect score1 = $01 $00 $05
 rem @expect a = $13
 rem @expect b = $20
 rem @expect c = $00
 rem @expect d = $42
 rem @expect e = $99
 rem @expect f = $07
 score0 = 1000
 rem ** carry ripples across all three bytes: 9999+1 = 10000 wrap... 009995 + 10 = 010005
 score1 = 9995
 score1 = score1 + 10
 a = $12 : dec a = a + 1
 b = $19 : dec b = b + 1
 rem ** BCD wraps at 99
 c = $99 : dec c = c + 1
 d = $50 : dec d = d - 8
 e = $00 : dec e = e - 1
 rem ** converttobcd turns a binary value 0-99 into BCD
 f = converttobcd(7)
 x = 42 : d = converttobcd(x)
testdone
 goto testdone
