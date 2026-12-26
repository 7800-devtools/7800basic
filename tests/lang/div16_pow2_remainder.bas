 rem @desc the // remainder in temp1 is right for power-of-two divisors
 rem @xfail divd() collects the shifted-out bits with "rol temp1", which bit-reverses the remainder (13//4 gives 2, 6//4 gives 1)
 rem @expect f = 1
 rem @expect h = 2
 rem @expect j = 5
 x = 13 : e = x // 4
 f = temp1
 x = 6 : g = x // 4
 h = temp1
 rem ** 77 // 8 = 9 r 5 (%101 is a palindrome, so check 13 // 8 = 1 r 5 too)
 x = 13 : i = x // 8
 j = temp1
testdone
 goto testdone
