 rem @desc memset and memcpy on dim'd RAM
 rem @expect $2200 = 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7
 rem @expect $2210 = 0
 rem @expect $21FF = $EE
 rem @expect $2300 = 10 20 30 40 50
 rem @expect $2305 = $EE
 rem @expect $2400 = 3 3 3
 rem @expect $2500 = 9
 rem @expect $25FF = 9
 rem @expect $2600 = 0
 dim buf = $2200
 dim buf2 = $2300
 dim buf3 = $2400
 dim buf4 = $2500
 rem ** guard bytes either side, to catch overruns
 dim guard1 = $21FF
 dim guard2 = $2210
 dim guard3 = $2305
 dim guard4 = $2600
 guard1 = $EE : guard2 = 0 : guard3 = $EE : guard4 = 0
 memset buf 7 16
 memcpy buf2 src 5
 rem ** a quoted character is its index in alphachars (default ' abcdefghijklmnopqrstuvwxyz.!?,"$():')
 memset buf3 'c' 3
 rem ** a full 256-byte page
 memset buf4 9 256
 goto testdone
 data src
 10, 20, 30, 40, 50, 60
end
testdone
 goto testdone
