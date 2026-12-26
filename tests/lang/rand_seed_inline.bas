 rem @desc rand: setting rand and rand16 restarts the same sequence (set optimization inlinerand)
 rem @expect same = 1
 set optimization inlinerand
 dim same = var22
 dim r0 = var23
 dim r1 = var24
 dim r2 = var25
 rand = 77 : rand16 = 5
 r0 = rand : r1 = rand : r2 = rand
 for x = 1 to 40 : z = rand : next
 rand = 77 : rand16 = 5
 same = 0
 z = rand : if z = r0 then z = rand : if z = r1 then z = rand : if z = r2 then same = 1
testdone
 goto testdone
