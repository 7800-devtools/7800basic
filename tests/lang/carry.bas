 rem @desc the CARRY pseudo-variable after addition and subtraction
 rem @expect a = 1
 rem @expect b = 0
 rem @expect c = 1
 rem @expect d = 0
 rem @expect e = 2
 x = 200
 x = x + 100
 a = 0 : if CARRY then a = 1
 x = 100
 x = x + 100
 b = 0 : if CARRY then b = 1
 rem ** subtraction: carry set means no borrow
 x = 100
 x = x - 50
 c = 0 : if CARRY then c = 1
 x = 50
 x = x - 100
 d = 0 : if CARRY then d = 1
 rem ** "every N frames" idiom: +85 nine times overflows twice (340, 339)
 e = 0 : x = 0
 for y = 1 to 9
 x = x + 85
 if CARRY then e = e + 1
 next
testdone
 goto testdone
