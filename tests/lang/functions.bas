 rem @desc user functions written in basic: arguments in temp1.., return values
 rem @expect a = 1
 rem @expect b = 255
 rem @expect c = 0
 rem @expect d = 12
 rem @expect e = 60
 rem @expect f = 9
 x = 5 : a = sgn(x)
 x = 200 : b = sgn(x)
 x = 0 : c = sgn(x)
 d = add2(5, 7)
 x = 10 : y = 50 : e = add2(x, y)
 f = add3(2, 3, 4)
 goto testdone

 function sgn
 if temp1 = 0 then return 0
 if temp1 < 128 then return 1 else return 255
end

 function add2
 temp1 = temp1 + temp2
 return temp1
end

 function add3
 temp1 = temp1 + temp2 + temp3
 return temp1
end

testdone
 goto testdone
