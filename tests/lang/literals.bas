 rem @desc numeric literals (decimal, $hex, %binary, negative) and plain assignment
 rem @expect a = 13
 rem @expect b = $2A
 rem @expect c = %00110011
 rem @expect d = 255
 rem @expect e = 0
 rem @expect f = -1
 rem @expect g = 13
 rem @expect h = 200
 rem @expect var0 = 77
 rem @expect var99 = 99
 rem @expect z = 26
 rem @expect $2200 = $5A
 rem @expect $27FF = $A5
 a = 13
 b = $2A
 c = %00110011
 d = 255
 e = 0
 f = -1
 g = a
 const MyConst = 200
 h = MyConst
 var0 = 77
 var99 = 99
 z = 26
 dim lowram = $2200
 dim highram = $27FF
 lowram = $5A
 highram = $A5
testdone
 goto testdone
