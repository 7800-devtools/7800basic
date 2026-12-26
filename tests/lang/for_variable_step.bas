 rem @desc for/next with a positive step held in a variable includes the end value
 rem @xfail next() emits only "bcc" for a variable step, so the loop stops before reaching the end value (3,6,9 instead of 3,6,9,12)
 rem @expect a = 30
 rem @expect b = 30
 rem @expect c = 4
 m = 3 : n = 12 : o = 3
 a = 0 : for x = 3 to 12 step o : a = a + x : next
 b = 0 : for x = m to n step o : b = b + x : next
 c = 0 : for x = m to n step o : c = c + 1 : next
testdone
 goto testdone
