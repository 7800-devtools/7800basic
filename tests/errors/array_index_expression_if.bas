 rem @desc an expression as an array index in an if condition is an error
 rem @compile-error ERROR +line 5: array index in 'buf\[x\.\.\.' is an expression
 dim buf = $2200
 x = 3
 if buf[x+1] = 9 then a = 1
