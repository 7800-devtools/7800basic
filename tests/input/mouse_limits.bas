 rem @desc set controllerlimits: an ST mouse (port 0) and a boosted driving wheel (port 1) stop at their limits
 rem ** pixy samples SWCHA once a frame: each session frame is one gray-code step on every axis.
 rem ** the mouse's X and Y and the wheel (port 1, SWCHA bits 1-0) all step together.
 rem @session 30 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 00 3f 0
 rem @session 1 55 3f 0
 rem @session 1 ff 3f 0
 rem @session 20 ff 3f 0
 rem @session 1 55 3f 0
 rem @session 1 00 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 55 3f 0
 rem @session 1 00 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 ff 3f 0
 rem @session 40 ff 3f 0
 rem ** mouse: 60 steps left/up from 80 stop at x 60 and y 40 (y moves 2 a step); 8 back move 8 and 16.
 rem ** wheel: stops at 16; 8 steps back move it straight away. Without mousexonly the mouse's y
 rem ** decoding runs for the wheel too, and used to overwrite its momentum (mousecodey1).
 rem @expect rec = 60 40 16 68 56 107
 dim rec = var0
 dim frames = var16
 set mousetime 60
 set drivingboost on
 set controllerlimits on
 changecontrol 0 stmouse
 changecontrol 1 driving
 port0resolution = 1
 port1resolution = 3
 port0xmin = 60 : port0ymin = 40 : port1xmin = 16
main
 drawscreen
 frames = frames + 1
 if frames = 20 then mousex0 = 80 : mousey0 = 80 : mousex1 = 80 : mousey1 = 80
 if frames = 100 then rec[0] = mousex0 : rec[1] = mousey0 : rec[2] = mousex1
 if frames = 140 then rec[3] = mousex0 : rec[4] = mousey0 : rec[5] = mousex1
 if frames < 150 then goto main
testdone
 goto testdone
