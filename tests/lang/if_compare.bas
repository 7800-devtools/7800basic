 rem @desc every comparison operator, true and false, var/const in both orders, unsigned boundaries
 rem ** res[n] is 1 when case n's condition was true
 rem @expect res = 1 0 0 1 1 0 1 0 1 0 1 0 1 0 0 1 1 0 1 0 1 1 1 1 1 0 1 1 1 0 1 0
 dim res = $2200
 for i = 0 to 31 : res[i] = 0 : next
 x = 5 : y = 10 : z = 255 : w = 0
 if x = 5 then res[0] = 1
 if x = 6 then res[1] = 1
 if x <> 5 then res[2] = 1
 if x <> 6 then res[3] = 1
 if x < 6 then res[4] = 1
 if x < 5 then res[5] = 1
 if x > 4 then res[6] = 1
 if x > 5 then res[7] = 1
 if x <= 5 then res[8] = 1
 if x <= 4 then res[9] = 1
 if x >= 5 then res[10] = 1
 if x >= 6 then res[11] = 1
 if x < y then res[12] = 1
 if y < x then res[13] = 1
 if x > y then res[14] = 1
 if y > x then res[15] = 1
 if x <= y then res[16] = 1
 if y <= x then res[17] = 1
 if y >= x then res[18] = 1
 if x >= y then res[19] = 1
 if z > 127 then res[20] = 1
 if z > w then res[21] = 1
 if w < z then res[22] = 1
 if 5 = x then res[23] = 1
 if 3 < x then res[24] = 1
 if x = y then res[25] = 1
 if z >= 255 then res[26] = 1
 if w <= 0 then res[27] = 1
 if x then res[28] = 1
 if w then res[29] = 1
 if !w then res[30] = 1
 if !x then res[31] = 1
testdone
 goto testdone
