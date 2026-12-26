 rem @desc rand: values vary and cover the byte range; reseeding rand and rand16 repeats the sequence
 rem @expect distinct >= 200
 rem @expect same = 1
 rem @expect zeros < 16
 dim seen = $2300
 dim zeros = var20
 dim distinct = var21
 dim same = var22
 dim r0 = var23
 dim r1 = var24
 dim r2 = var25
 zeros = 0 : distinct = 0
 for x = 0 to 255 : seen[x] = 0 : next
 rem ** draw 1020 values
 for y = 1 to 4
 for x = 0 to 254
 z = rand
 if z = 0 then zeros = zeros + 1
 seen[z] = 1
 next
 next
 for x = 0 to 255
 if seen[x] then distinct = distinct + 1
 next
 rem ** reseed both halves of the 16-bit generator
 rand = 77 : rand16 = 0
 r0 = rand : r1 = rand : r2 = rand
 rand = 77 : rand16 = 0
 same = 0
 z = rand : if z = r0 then z = rand : if z = r1 then z = rand : if z = r2 then same = 1
testdone
 goto testdone
