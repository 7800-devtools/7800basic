 rem @desc drivingboost on both ports without mousexonly: builds, both wheels match, and a wheel at rest stays put
 rem ** (port 1's code used a port 0 label, and the mouse y decoding overwrote the wheel's momentum)
 rem ** pixy samples SWCHA once a frame: each session frame is one gray-code step, port 1 mirrored in bits 3-0
 rem @session 30 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 20 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 ff 3f 0
 rem @session 60 ff 3f 0
 rem ** from 80, 60 steps of 3 with the boost wrap past 0 and end at 131; 8 back end at 216
 rem @expect rec = 131 131 216 216 216 216
 dim rec = var0
 dim frames = var16
 set mousetime 60
 set drivingboost on
 changecontrol 0 driving
 changecontrol 1 driving
 port0resolution = 3
 port1resolution = 3
main
 drawscreen
 frames = frames + 1
 if frames = 20 then mousex0 = 80 : mousey0 = 80 : mousex1 = 80 : mousey1 = 80
 if frames = 100 then rec[0] = mousex0 : rec[1] = mousex1
 if frames = 140 then rec[2] = mousex0 : rec[3] = mousex1
 if frames = 170 then rec[4] = mousex0 : rec[5] = mousex1
 if frames < 175 then goto main
testdone
 goto testdone
