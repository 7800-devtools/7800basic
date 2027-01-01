 rem @desc set controllerlimits: trakball positions stop at port#xmin/xmax and ymin/ymax instead of wrapping
 rem ** one click per frame, as in trakball.bas (port 0 in SWCHA bits 7-4, port 1 mirrored in 3-0)
 rem @session 30 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 1 dd 3f 0
 rem @session 1 ff 3f 0
 rem @session 20 ff 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 cc 3f 0
 rem @session 1 ee 3f 0
 rem @session 20 ee 3f 0
 rem @session 1 22 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 22 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 22 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 22 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 22 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 22 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 22 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 22 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 22 3f 0
 rem @session 1 aa 3f 0
 rem @session 1 22 3f 0
 rem @session 1 aa 3f 0
 rem @session 40 aa 3f 0
 rem ** port 0 x: 100 + 30 clicks of 4 stops at the max (140); 10 clicks back move at once
 rem ** port 1 x: 250 + 3 per click stops at 255 (the default max), then 10 clicks back
 rem ** y: 30 - 20 clicks of 4 stops at the min (0 by default on port 0, 12 on port 1)
 rem @expect rec = 140 255 100 225 0 12
 dim rec = var0
 dim frames = var16
 set traktime 60
 set controllerlimits on
 changecontrol 0 trakball
 changecontrol 1 trakball
 port0resolution = 4
 port1resolution = 3
 port0xmin = 20 : port0xmax = 140
 port1ymin = 12
main
 drawscreen
 frames = frames + 1
 if frames = 25 then trakballx0 = 100 : trakballx1 = 250 : trakbally0 = 30 : trakbally1 = 30
 if frames = 70 then rec[0] = trakballx0 : rec[1] = trakballx1
 if frames = 100 then rec[2] = trakballx0 : rec[3] = trakballx1
 if frames = 160 then rec[4] = trakbally0 : rec[5] = trakbally1
 if frames < 180 then goto main
testdone
 goto testdone
