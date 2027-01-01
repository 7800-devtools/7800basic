 rem @desc set controllerlimits: a driving wheel with drivingboost stops at port0xmin/xmax, and turning back moves at once
 rem ** pixy samples SWCHA once a frame: each session frame is one step of the wheel's gray code
 rem @session 30 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 20 ff 3f 0
 rem @session 1 df 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 df 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 ff 3f 0
 rem @session 20 ff 3f 0
 rem @session 1 df 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 df 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 df 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 df 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 df 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 df 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 df 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 df 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 df 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 df 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 ff 3f 0
 rem @session 20 ff 3f 0
 rem @session 1 ef 3f 0
 rem @session 1 cf 3f 0
 rem @session 1 df 3f 0
 rem @session 1 ff 3f 0
 rem @session 30 ff 3f 0
 rem ** 60 steps left from 80 stop at 16; 8 steps back move it straight away (the momentum was
 rem ** dropped at the limit); 40 more stop at 144; 4 steps left move it straight away
 rem @expect rec = 16 107 144 108
 dim rec = var0
 dim frames = var16
 set mousexonly on
 set drivingboost on
 set controllerlimits on
 changecontrol 0 driving
 port0resolution = 3
 port0xmin = 16 : port0xmax = 144
main
 drawscreen
 frames = frames + 1
 if frames = 20 then mousex0 = 80 : mousey0 = 80
 if frames = 100 then rec[0] = mousex0
 if frames = 133 then rec[1] = mousex0
 if frames = 190 then rec[2] = mousex0
 if frames = 215 then rec[3] = mousex0
 if frames < 225 then goto main
testdone
 goto testdone
