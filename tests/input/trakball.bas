 rem @desc trakball: each click moves by the port resolution, in both directions, on both ports
 rem ** pixy samples SWCHA once a frame, so each session frame that changes it is one click.
 rem ** port 0 uses SWCHA bits 7-4, port 1 bits 3-0; the low nibble mirrors the high one.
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
 rem @session 40 ff 3f 0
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
 rem @session 30 ee 3f 0
 rem @session 1 66 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 66 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 66 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 66 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 66 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 66 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 66 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 66 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 66 3f 0
 rem @session 1 ee 3f 0
 rem @session 1 66 3f 0
 rem @session 1 ee 3f 0
 rem @session 30 ee 3f 0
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
 rem @timeout 1500
 rem @expect rx0 = 180 100 100 100
 rem @expect ry0 = 100 100 180 100
 rem @expect rx1 = 160 100 100 100
 rem @expect ry1 = 100 100 160 100
 dim rx0 = var0
 dim ry0 = var4
 dim rx1 = var8
 dim ry1 = var12
 dim frames = var16
 dim slot = var17
 rem ** two trakballs at the default traktime (180 each) take longer than a frame
 set traktime 60
 changecontrol 0 trakball
 changecontrol 1 trakball
 port0resolution = 4
 port1resolution = 3
main
 drawscreen
 frames = frames + 1
 if frames = 25 then trakballx0 = 100 : trakbally0 = 100 : trakballx1 = 100 : trakbally1 = 100
 if frames = 75 || frames = 125 || frames = 175 || frames = 230 then gosub record
 if frames < 240 then goto main
testdone
 goto testdone
record
 rx0[slot] = trakballx0 : ry0[slot] = trakbally0
 rx1[slot] = trakballx1 : ry1[slot] = trakbally1
 slot = slot + 1
 return
