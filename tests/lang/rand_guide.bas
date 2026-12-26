 rem @desc rand as the guide describes it: never 0, and assigning rand alone reseeds the sequence
 rem @xfail rand returns "rand eor rand16", which can be 0 (4 in 1020 draws), and "rand = N" doesn't reset rand16, so the sequence doesn't repeat
 rem @expect zeros = 0
 rem @expect same = 1
 dim zeros = var20
 dim same = var22
 dim r0 = var23
 dim r1 = var24
 dim r2 = var25
 zeros = 0
 for y = 1 to 4
 for x = 0 to 254
 z = rand
 if z = 0 then zeros = zeros + 1
 next
 next
 rand = 77
 r0 = rand : r1 = rand : r2 = rand
 rand = 77
 same = 0
 z = rand : if z = r0 then z = rand : if z = r1 then z = rand : if z = r2 then same = 1
testdone
 goto testdone
