 rem @desc dividing by a decimal is an error (it used to silently divide by the whole part)
 rem @compile-error ERROR +line 4: decimal values can only be added or subtracted, not used with /
 dim a = var1
 a = a / 2.5
