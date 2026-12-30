 rem @desc a byte times a decimal inside a longer expression (a user's bounce: it used to hang the compiler)
 rem @expect Ypos = 184
 rem @expect Yvelocity = 240
 dim Ypos = var1
 dim Yvelocity = var2
 Ypos = 200
 Yvelocity = 20
 if Ypos > 184 && !Yvelocity{7} then Ypos = 184 : Yvelocity = 0 - Yvelocity * .8
testdone
 goto testdone
