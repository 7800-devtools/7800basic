 rem @desc one-button mode (changecontrol 1buttonjoy): the fire button reads on joyNfire1/joyNfire only
 rem @session 30 ff 3f 0
 rem @session 20 ff 3f 1
 rem @session 10 ff 3f 0
 rem @session 15 ff 3f 2
 rem @session 300 ff 3f 0
 rem @expect cf0 = 0
 rem @expect cf1 = 20
 rem @expect cf = 20
 rem @expect c1f0 = 0
 rem @expect c1f1 = 15
 dim cf0 = var0
 dim cf1 = var1
 dim cf = var2
 dim c1f0 = var3
 dim c1f1 = var4
 dim frames = var9
 changecontrol 0 1buttonjoy
 changecontrol 1 1buttonjoy
 for x = 0 to 9 : cf0[x] = 0 : next
main
 drawscreen
 if joy0fire0 then cf0 = cf0 + 1
 if joy0fire1 then cf1 = cf1 + 1
 if joy0fire then cf = cf + 1
 if joy1fire0 then c1f0 = c1f0 + 1
 if joy1fire1 then c1f1 = c1f1 + 1
 frames = frames + 1
 if frames < 160 then goto main
testdone
 goto testdone
