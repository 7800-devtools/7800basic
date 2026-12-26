 rem @desc joystick directions on both ports, sampled once per frame
 rem ** session: frames swcha swchb buttons (P0 dirs in bits 7-4, P1 in 3-0; 0 = pressed)
 rem @session 30 ff 3f 0
 rem @session 20 ef 3f 0
 rem @session 10 ff 3f 0
 rem @session 21 df 3f 0
 rem @session 10 ff 3f 0
 rem @session 22 bf 3f 0
 rem @session 10 ff 3f 0
 rem @session 23 7f 3f 0
 rem @session 10 ff 3f 0
 rem @session 24 fe 3f 0
 rem @session 10 ff 3f 0
 rem @session 25 f7 3f 0
 rem @session 10 ff 3f 0
 rem @session 5 af 3f 0
 rem @session 300 ff 3f 0
 rem @expect cup = 25
 rem @expect cdown = 21
 rem @expect cleft = 27
 rem @expect cright = 23
 rem @expect c1up = 24
 rem @expect c1right = 25
 rem @expect c1down = 0
 rem @expect cany = 91
 rem @expect c1any = 49
 dim cup = var0
 dim cdown = var1
 dim cleft = var2
 dim cright = var3
 dim c1up = var4
 dim c1right = var5
 dim c1down = var6
 dim cany = var7
 dim c1any = var8
 dim frames = var9
 for x = 0 to 9 : cup[x] = 0 : next
main
 drawscreen
 if joy0up then cup = cup + 1
 if joy0down then cdown = cdown + 1
 if joy0left then cleft = cleft + 1
 if joy0right then cright = cright + 1
 if joy1up then c1up = c1up + 1
 if joy1right then c1right = c1right + 1
 if joy1down then c1down = c1down + 1
 if joy0any then cany = cany + 1
 if joy1any then c1any = c1any + 1
 frames = frames + 1
 if frames < 250 then goto main
testdone
 goto testdone
