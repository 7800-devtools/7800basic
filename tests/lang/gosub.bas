 rem @desc gosub/return (nested), on...goto and on...gosub
 rem @expect a = 3
 rem @expect b = 2
 rem @expect c = 111
 rem @expect d = 20
 rem @expect e = 30
 rem @expect f = 10
 a = 0 : b = 0
 gosub outer
 gosub outer
 gosub inner
 rem ** on...goto picks by index
 c = 0
 for x = 0 to 2
 on x goto t0 t1 t2
back
 next
 rem ** on...gosub returns to the statement after it
 y = 1 : on y gosub s0 s1 s2 : d = d + 0
 y = 2 : on y gosub s0 s1 s2
 y = 0 : on y gosub s0 s1 s2
 goto testdone
t0
 c = c + 1 : goto back
t1
 c = c + 10 : goto back
t2
 c = c + 100 : goto back
s0
 f = 10 : return
s1
 d = 20 : return
s2
 e = 30 : return
outer
 b = b + 1
 gosub inner
 return
inner
 a = a + 1
 return
testdone
 goto testdone
