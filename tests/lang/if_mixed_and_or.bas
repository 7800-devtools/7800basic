 rem @desc mixed && and || with precedence, parentheses, ! on groups, comparisons, bit tests, else and label targets: a full truth table
 rem @timeout 300
 rem @expect res+0 = 0 0 0 0 1 1 1 0 1 1 0 0 2 2
 rem @expect res+16 = 0 1 0 0 1 0 0 1 0 0 0 1 2 1
 rem @expect res+32 = 0 0 0 0 1 0 0 1 0 1 0 0 2 1
 rem @expect res+48 = 1 1 0 1 0 0 0 1 1 0 1 0 1 1
 rem @expect res+64 = 1 0 0 0 1 0 0 0 1 1 1 1 1 2
 rem @expect res+80 = 1 1 1 1 1 0 0 1 1 0 1 1 1 1
 rem @expect res+96 = 1 1 1 0 1 0 0 0 0 0 1 1 1 2
 rem @expect res+112 = 1 1 1 1 1 0 1 1 1 0 1 0 1 1
 dim res = $2200
 memset res 0 128
 for x = 0 to 7
 p = x & 1 : q = x / 2 : q = q & 1 : r = x / 4 : r = r & 1 : g = x
 b = x * 16
 i = b + 0 : if p = 1 && q = 1 || r = 1 then res[i] = 1
 i = b + 1 : if p = 1 || q = 1 && r = 1 then res[i] = 1
 i = b + 2 : if (p = 1 || q = 1) && r = 1 then res[i] = 1
 i = b + 3 : if p = 1 && (q = 1 || r = 1) then res[i] = 1
 i = b + 4 : if !(p = 1 && q = 1) || r = 1 then res[i] = 1
 i = b + 5 : if !(p = 1 || q = 1) && r = 0 then res[i] = 1
 i = b + 6 : if p = 1 && q = 1 && r = 1 || p = 0 && q = 0 && r = 0 then res[i] = 1
 i = b + 7 : if p || q && !r then res[i] = 1
 i = b + 8 : if (p > 0 || q < 1) && (r <> 0 || p = q) then res[i] = 1
 i = b + 9 : if !(p || (q && r)) then res[i] = 1
 i = b + 10 : if g{0} && g{1} || g{2} then res[i] = 1
 i = b + 11 : if p >= 1 && q <= 0 || r > 0 && p < 1 then res[i] = 1
 i = b + 12 : if p = 1 && q = 1 || r = 1 then res[i] = 1 else res[i] = 2
 i = b + 13
 if p || q && !r then labelyes
 res[i] = 2
 goto labeldone
labelyes
 res[i] = 1
labeldone
 next
testdone
 goto testdone
