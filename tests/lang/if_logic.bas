 rem @desc && and ||, negation, else, multi-statement then, label targets, nested if
 rem @expect res = 1 0 0 1 1 0 1 0 1 1
 rem @expect a = 1
 rem @expect b = 2
 rem @expect c = 0
 rem @expect d = 0
 rem @expect e = 7
 rem @expect f = 8
 rem @expect g = 1
 rem @expect h = 0
 rem @expect i = 3
 rem @expect j = 9
 rem @expect $2210 = 1 1 1 1 0
 dim res = $2200
 for k = 0 to 31 : res[k] = 0 : next
 x = 5 : y = 10 : w = 0
 if x = 5 && y = 10 then res[0] = 1
 if x = 5 && y = 11 then res[1] = 1
 if x = 4 && y = 10 then res[2] = 1
 if x = 4 || y = 10 then res[3] = 1
 if x = 5 || y = 11 then res[4] = 1
 if x = 4 || y = 11 then res[5] = 1
 if x < 10 && x > 2 then res[6] = 1
 if x < 10 && x > 6 then res[7] = 1
 if x = 5 && y = 10 && !w then res[8] = 1
 if !w && x > 1 then res[9] = 1
 rem ** every statement after then runs only when the condition is true
 if x = 5 then a = 1 : b = 2
 if x = 6 then c = 1 : d = 2
 rem ** else, with colon chains on both sides
 if x = 5 then e = 7 else e = 9
 if x = 6 then f = 1 : g = 2 else f = 8 : g = 1
 rem ** a bare label after then jumps there
 h = 0
 if x = 5 then skiph
 h = 1
skiph
 rem ** nested if on one line
 i = 0
 if x = 5 then if y = 10 then i = 3
 if x = 5 then if y = 11 then i = 4
 rem ** goto after then
 j = 0
 if y > x then goto setj
 j = 1
 goto donej
setj
 j = 9
donej
 rem ** || with true/false conditions (bit tests, variables)
 v = %10100000
 if v{5} || v{7} then res[16] = 1
 res[17] = 0 : if w || x then res[17] = 1
 res[18] = 0 : if x = 9 || v{5} then res[18] = 1
 rem ** || with else: both conditions false, so the else part runs
 if v{0} || w then res[19] = 2 else res[19] = 1
 res[20] = 0
 if v{0} || w then res[20] = 1
testdone
 goto testdone
