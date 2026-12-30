 rem @desc constant multiplies whose left side can't be re-read: an expression result or an array element
 rem @expect a = 30
 rem @expect b = 15
 rem @expect c = 25
 rem @expect d = 63
 rem @expect e = 26
 rem @expect f = 33
 rem @expect g = 21
 rem @expect h = 35
 rem @expect i = 45
 rem @expect j = 15
 rem @expect k = 39
 rem @expect l = 105
 rem @expect m = 75
 rem @expect n = $DC
 rem @expect o = $05
 rem @expect p = $7C
 rem @expect q = $15
 v = 40 : x = 2 : y = 3
 a = v / 4 * 3
 b = (x + y) * 3
 c = (x + y) * 5
 d = (x + y + 2) * 9
 e = (x * y + 7) * 2
 f = (x + 1) * 11
 rem ** an array element on either side of the *
 arr[0] = 1 : arr[1] = 9 : arr[2] = 7 : w = 2
 g = arr[w] * 3
 h = 5 * arr[w]
 i = arr[1] * 5
 j = 3 * (x + y)
 k = 13 * y
 rem ** two odd factors: the second re-adds the first's result, 16 bits of it with **
 l = arr[w] * 15
 m = (x + y) * 15
 z = 100 : n = z ** 15
 o = temp1
 rem ** 5500 = $157C: 100 * 5 * 11 (three odd factors)
 p = z ** 55
 q = temp1
testdone
 goto testdone
 dim arr = $2200
