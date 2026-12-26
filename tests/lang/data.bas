 rem @desc data tables: indexing, _length constants, program flow across data, sdata/sread
 rem @expect a = 200
 rem @expect b = 22
 rem @expect c = 93
 rem @expect d = 7
 rem @expect $2200 = 1 2 3 4 255
 rem @expect f = 9
 rem @expect g = 3
 rem @expect h = 5
 rem ** execution flows over a data statement placed inline
 data mydata
 200, 43, 33, 93, 255, 54, 22
end
 a = mydata[0]
 b = mydata[6]
 x = 3 : c = mydata[x]
 d = mydata_length
 rem ** sequential data: sread returns the next value each call (uses s and t)
 dim buf = $2200
 sdata seq = s
 1, 2, 3, 4, 255
end
 for x = 0 to 4
 buf[x] = sread(seq)
 next
 rem ** data spanning several lines
 data multi
 1, 2, 3
 4, 5, 6
 7, 8, 9
end
 f = multi_length
 g = multi[2]
 h = multi[4]
testdone
 goto testdone
