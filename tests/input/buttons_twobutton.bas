 rem @desc two-button (ProLine) mode: joyNfire0 is the right button, joyNfire1/joyNfire the left
 rem ** buttons column: 1 = P0 right, 4 = P0 left, 2 = P1 right, 8 = P1 left
 rem @session 30 ff 3f 0
 rem @session 20 ff 3f 4
 rem @session 10 ff 3f 0
 rem @session 15 ff 3f 1
 rem @session 10 ff 3f 0
 rem @session 12 ff 3f 5
 rem @session 10 ff 3f 0
 rem @session 13 ff 3f 8
 rem @session 10 ff 3f 0
 rem @session 14 ff 3f 2
 rem @session 300 ff 3f 0
 rem @expect cf0 = 27
 rem @expect cf1 = 32
 rem @expect cf = 32
 rem @expect c1f0 = 14
 rem @expect c1f1 = 13
 rem @expect c1f = 13
 dim cf0 = var0
 dim cf1 = var1
 dim cf = var2
 dim c1f0 = var3
 dim c1f1 = var4
 dim c1f = var5
 dim frames = var9
 for x = 0 to 9 : cf0[x] = 0 : next
main
 drawscreen
 if joy0fire0 then cf0 = cf0 + 1
 if joy0fire1 then cf1 = cf1 + 1
 if joy0fire then cf = cf + 1
 if joy1fire0 then c1f0 = c1f0 + 1
 if joy1fire1 then c1f1 = c1f1 + 1
 if joy1fire then c1f = c1f + 1
 frames = frames + 1
 if frames < 230 then goto main
testdone
 goto testdone
