 rem @desc expression array indexes, e.g. a[x+1], on either side of an assignment
 rem @xfail not supported: on the left "a[x+1] = 13" fails with "unknown keyword 'a[x'"; on the right "t = buf[x+4]" silently compiles to "LDX #" / "ADC #4]", i.e. buf[0]+4
 rem @expect a = 0 13 14
 rem @expect t = 49
 rem @expect u = 16
 dim buf = $2200
 for y = 0 to 7 : buf[y] = y * y : next
 x = 3
 t = buf[x+4]
 u = buf[x+1]
 a = 0 : b = 0 : c = 0
 x = 0
 a[x+1] = 13
 a[1+1] = 14
testdone
 goto testdone
