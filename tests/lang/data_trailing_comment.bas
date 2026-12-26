 rem @desc a data line may end with a comma and a trailing comment
 rem @expect a = 4
 rem @expect b = 5
 data tbl
 1, 2, 3, : rem first three
 4, 5
end
 a = tbl[3]
 b = tbl_length
testdone
 goto testdone
