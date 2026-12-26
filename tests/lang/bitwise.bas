 rem @desc bitwise AND, OR, XOR with constants and variables
 rem @expect a = $0F
 rem @expect b = $FF
 rem @expect c = $F0
 rem @expect d = $00
 rem @expect e = $3C
 rem @expect f = $5A
 rem @expect g = $A5
 rem @expect h = 63
 rem @expect i = $81
 x = $3F : y = $CF
 a = x & y & $0F
 b = x | y
 c = x ^ y
 d = x & 0
 e = $FF & %00111100
 f = $50 | $0A
 g = $5A ^ $FF
 z = 64 : h = z - 1 & $7F
 i = $80 | 1 | x & $81
testdone
 goto testdone
