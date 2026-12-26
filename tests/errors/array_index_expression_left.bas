 rem @desc an expression as an array index (on the left of an assignment) is an error
 rem @compile-error ERROR +line 4: array index in 'a\[x\.\.\.' is an expression
 x = 0
 a[x+1] = 13
