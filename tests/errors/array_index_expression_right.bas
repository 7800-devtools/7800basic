 rem @desc an expression as an array index (on the right of an assignment) is an error, not wrong code
 rem @compile-error ERROR +line 5: array index in 'buf\[x\.\.\.' is an expression
 dim buf = $2200
 x = 3
 t = buf[x+4]
