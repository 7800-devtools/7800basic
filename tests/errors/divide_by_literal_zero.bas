 rem @desc dividing by a literal 0 is reported at compile time
 rem @xfail compiler hangs: divd() and the div paths loop forever on a 0 divisor
 rem @compile-error ERROR +line 4
 x = 7
 a = x / 0
