 rem @desc a for with no next compiles, with a warning that points at the for
 rem @compile-output WARNING +line 4: for without next
 rem @no-run
 for x = 1 to 10
 a = a + 1
testdone
 goto testdone
