 rem @desc for/next with a step held in a variable includes the end value, counting up and down
 rem @expect a = 30
 rem @expect b = 30
 rem @expect c = 4
 rem @expect d = 30
 rem @expect e = 4
 m = 3 : n = 12 : o = 3 : p = 253
 a = 0 : for x = 3 to 12 step o : a = a + x : next
 b = 0 : for x = m to n step o : b = b + x : next
 c = 0 : for x = m to n step o : c = c + 1 : next
 rem ** a negative step (253 = -3) in a variable
 d = 0 : for x = 12 to 3 step p : d = d + x : next
 e = 0 : for x = n to m step p : e = e + 1 : next
testdone
 goto testdone
