 rem @desc an if with no then is a compile error
 rem @xfail 7800basic segfaults instead of reporting an error
 rem @compile-error ERROR +line 4
 a = 0
 if a = 1 b = 2
