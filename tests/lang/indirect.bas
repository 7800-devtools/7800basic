 rem @desc indirect arrays ptr[[index]] through a two-byte pointer, using data _lo/_hi labels
 rem @expect a = 0
 rem @expect b = 8
 rem @expect c = 5
 rem @expect d = 70
 rem @expect e = 1
 rem ** the pointer must be two consecutive zero page variables (a-z)
 dim mempointer = y
 dim mempointerhi = z
 mempointer = mydata_lo
 mempointerhi = mydata_hi
 x = 0 : a = mempointer[[x]]
 x = 3 : b = mempointer[[x]]
 x = 2 : c = mempointer[[x]]
 rem ** switch the pointer to another table
 mempointer = other_lo
 mempointerhi = other_hi
 x = 1 : d = mempointer[[x]]
 rem ** in a condition
 e = 0
 x = 0 : if mempointer[[x]] = 60 then e = 1
 goto testdone
 data mydata
 0, 3, 5, 8
end
 data other
 60, 70, 80
end
testdone
 goto testdone
