 rem @desc 8.8 fixed point with bytes and decimals: + and -, byte math into 8.8, longer expressions
 rem ** byte + byte into 8.8: the fraction is cleared (it used to skip loading b)
 rem @expect var20.var21 = 6.0
 rem ** 8.8 + byte, byte - 8.8
 rem @expect var22.var23 = 4.75
 rem @expect var24.var25 = 1.75
 rem ** a decimal subtracted from 8.8 with no whole part (it used to emit "sbc #")
 rem @expect var26.var27 = 1.75
 rem ** + of a whole number keeps the fraction
 rem @expect var28.var29 = 3.5
 rem ** 1 - fv, 0 - fv
 rem @expect var30.var31 = 0.75
 rem @expect var32.var33 = -1.25
 rem ** byte math into 8.8 (fraction cleared)
 rem @expect var34.var35 = 14.0
 rem @expect var36.var37 = 13.0
 rem @expect var38.var39 = 3.0
 rem ** array elements as byte operands
 rem @expect var40.var41 = 10.5
 rem @expect var42.var43 = 4.5
 rem @expect var44.var45 = 13.5
 rem ** 8.8 - byte keeps the fraction; a longer expression works in whole numbers (10.5 * .8 = 8.4 -> 8)
 rem @expect var46.var47 = 2.75
 rem @expect var48.var49 = 8.0
 rem ** byte targets get the whole part, with the fractions' carry and borrow
 rem @expect c = 4
 rem @expect d = 3
 rem @expect e = 4
 rem @expect f = 8
 rem @expect g = 4
 rem @expect h = 1
 dim fv = var1.var2
 dim fw = var3.var4
 dim r1 = var20.var21
 dim r2 = var22.var23
 dim r3 = var24.var25
 dim r4 = var26.var27
 dim r5 = var28.var29
 dim r6 = var30.var31
 dim r7 = var32.var33
 dim r8 = var34.var35
 dim r9 = var36.var37
 dim r10 = var38.var39
 dim r11 = var40.var41
 dim r12 = var42.var43
 dim r13 = var44.var45
 dim r14 = var46.var47
 dim r15 = var48.var49
 dim arr = $2200
 b = 5 : r1 = 9.5 : r1 = b + 1
 fw = 1.75 : b = 3 : r2 = fw + b
 fw = 1.25 : r3 = b - fw
 r4 = 2.5 : r4 = r4 - .75
 r5 = 2.5 : r5 = r5 + 1
 fv = 0.25 : r6 = 1 - fv
 fv = 1.25 : r7 = 0 - fv
 b = 7 : r8 = 9.5 : r8 = b * 2
 b = 4 : r9 = 9.5 : r9 = b * 3 + 1
 fv = 7.5 : r10 = 9.5 : r10 = fv & 3
 arr[2] = 9 : i = 2
 fv = 1.5 : r11 = fv + arr[i]
 r12 = arr[i] * .5
 r13 = fv * arr[i]
 fv = 5.75 : b = 3 : r14 = fv - b
 r15 = 10.5 : r15 = r15 * .8 + .1
 b = 5 : c = b - .5
 fv = 1.5 : fw = 1.75 : d = fv + fw
 fv = 0.25 : e = b - fv
 f = arr[i] - .5
 b = 3 : g = b + .5 + 1
 h = b - .5 - 1
testdone
 goto testdone
