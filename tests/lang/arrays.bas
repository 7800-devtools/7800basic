 rem @desc array access on variables and dim'd RAM: constant and variable indexes
 rem @expect a = 10 11 12 13
 rem @expect buf = 0 1 4 9 16 25 36 49
 rem @expect r = 12
 rem @expect s = 13
 rem @expect t = 49
 rem @expect u = 16
 rem @expect $2300 = $AA
 rem @expect $23FF = $BB
 dim buf = $2200
 dim page = $2300
 a[0] = 10
 a[1] = 11
 x = 2
 a[x] = 12
 x = 3 : a[x] = 13
 rem ** fill a RAM array in a loop
 for y = 0 to 7
 buf[y] = y * y
 next
 r = a[2]
 x = 3
 s = a[x]
 y = 7 : t = buf[y]
 u = buf[4]
 page[0] = $AA
 x = 255
 page[x] = $BB
testdone
 goto testdone
