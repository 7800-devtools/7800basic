 rem @desc console switches: reset, select, left/right difficulty (SWCHB bit 6/7 set = A)
 rem @session 30 ff 3f 0
 rem @session 15 ff 3e 0
 rem @session 10 ff 3f 0
 rem @session 16 ff 3d 0
 rem @session 10 ff 3f 0
 rem @session 17 ff 7f 0
 rem @session 10 ff 3f 0
 rem @session 18 ff bf 0
 rem @session 300 ff 3f 0
 rem @expect creset = 15
 rem @expect cselect = 16
 rem @expect cleftA = 17
 rem @expect crightA = 18
 dim creset = var0
 dim cselect = var1
 dim cleftA = var2
 dim crightA = var3
 dim frames = var9
 for x = 0 to 9 : creset[x] = 0 : next
main
 drawscreen
 if switchreset then creset = creset + 1
 if switchselect then cselect = cselect + 1
 if !switchleftb then cleftA = cleftA + 1
 if !switchrightb then crightA = crightA + 1
 frames = frames + 1
 if frames < 230 then goto main
testdone
 goto testdone
