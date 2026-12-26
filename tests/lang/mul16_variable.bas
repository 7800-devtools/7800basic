 rem @desc 16-bit multiplication with ** by a variable (mul16 routine) matches the constant form
 rem @xfail mul16 in std_routines.asm returns the high byte in A and the low byte in temp1, the reverse of the inline ** code and of its own comment
 rem @expect c = $90
 rem @expect d = $01
 rem @expect g = $10
 rem @expect h = $0E
 rem ** 20 ** 20 = 400 = $0190
 x = 20 : y = 20
 c = x ** y
 d = temp1
 rem ** 240 * 15 = 3600 = $0E10
 x = 240 : y = 15
 g = x ** y
 h = temp1
testdone
 goto testdone
