 rem @desc for/next: iteration counts with default, positive, negative and variable steps
 rem @expect a = 10
 rem @expect b = 55
 rem @expect c = 5
 rem @expect d = 25
 rem @expect e = 10
 rem @expect f = 5
 rem @expect g = 30
 rem @expect l = 30
 rem @expect h = 12
 rem @expect i = 1
 rem @expect j = 4
 rem @expect k = 20
 a = 0 : b = 0
 for x = 1 to 10
 a = a + 1
 b = b + x
 next
 rem ** step 2: 1,3,5,7,9
 c = 0 : d = 0
 for x = 1 to 10 step 2
 c = c + 1 : d = d + x
 next
 rem ** counting down
 e = 0
 for x = 10 to 1 step -1 : e = e + 1 : next
 f = 0
 for x = 10 to 2 step -2 : f = f + 1 : next
 rem ** variable bounds: 3,6,9,12 -> sum 30
 m = 3 : n = 12
 g = 0
 for x = m to n step 3 : g = g + x : next
 rem ** variable negative step: 12,9,6,3
 o = -3 : l = 0
 for x = n to m step o : l = l + x : next
 rem ** nested loops
 h = 0
 for x = 1 to 3
 for y = 1 to 4
 h = h + 1
 next
 next
 rem ** a single pass when start equals end
 i = 0
 for x = 7 to 7 : i = i + 1 : next
 rem ** the next without a variable name jumps to the nearest for
 j = 0
 for x = 0 to 3 : j = j + 1 : next x
 rem ** loops reaching the top of the byte range: 236..255
 k = 0
 for x = 236 to 255 : k = k + 1 : next
testdone
 goto testdone
